
`timescale 1ns / 1ps

module standalone_pl_top #(
    parameter integer DEBOUNCE_CYCLES = 1000000
)(
    input  wire clk,
    input  wire btn_reset,
    input  wire btn_start,

    output wire led_busy,
    output wire led_done
);

    // ------------------------------------------------
    // 1. Start button synchronization and debouncing
    // ------------------------------------------------

    reg start_meta;
    reg start_sync;
    reg start_stable;
    reg start_stable_d;

    reg [20:0] debounce_count;

    always @(posedge clk) begin
        if (btn_reset) begin
            start_meta      <= 1'b0;
            start_sync      <= 1'b0;
            start_stable    <= 1'b0;
            start_stable_d <= 1'b0;
            debounce_count <= 0;
        end
        else begin
            start_meta <= btn_start;
            start_sync <= start_meta;

            start_stable_d <= start_stable;

            if (start_sync == start_stable) begin
                debounce_count <= 0;
            end
            else if (debounce_count == DEBOUNCE_CYCLES - 1) begin
                start_stable <= start_sync;
                debounce_count <= 0;
            end
            else begin
                debounce_count <= debounce_count + 1'b1;
            end
        end
    end

    wire start_pulse = start_stable & ~start_stable_d;

    // ------------------------------------------------
    // 2. Wrapper FSM
    // ------------------------------------------------

    localparam IDLE       = 3'd0;
    localparam START      = 3'd1;
    localparam LOAD       = 3'd2;
    localparam CLEAR_WAIT = 3'd3;
    localparam COMPUTE    = 3'd4;
    localparam WAIT_DONE  = 3'd5;

    reg [2:0] wrapper_state;

    reg [3:0] load_index;
    reg [3:0] compute_count;

    // ------------------------------------------------
    // 3. Signals connected to existing top module
    // ------------------------------------------------

    reg core_start;
    reg core_load_done;
    reg core_array_done;

    reg core_matrix_sel;
    reg [1:0] core_addr;
    reg signed [15:0] core_data_in;

    wire core_busy;
    wire core_done;

    // ------------------------------------------------
    // 4. Predefined matrix loading
    // ------------------------------------------------

    always @(*) begin

        core_matrix_sel = 1'b0;
        core_addr = 2'd0;
        core_data_in = 16'sd0;

        case (load_index)

            0: begin
                core_matrix_sel = 0;
                core_addr = 0;
                core_data_in = 16'sd1;
            end

            1: begin
                core_matrix_sel = 0;
                core_addr = 1;
                core_data_in = 16'sd2;
            end

            2: begin
                core_matrix_sel = 0;
                core_addr = 2;
                core_data_in = 16'sd3;
            end

            3: begin
                core_matrix_sel = 0;
                core_addr = 3;
                core_data_in = 16'sd4;
            end

            4: begin
                core_matrix_sel = 1;
                core_addr = 0;
                core_data_in = 16'sd5;
            end

            5: begin
                core_matrix_sel = 1;
                core_addr = 1;
                core_data_in = 16'sd6;
            end

            6: begin
                core_matrix_sel = 1;
                core_addr = 2;
                core_data_in = 16'sd7;
            end

            7: begin
                core_matrix_sel = 1;
                core_addr = 3;
                core_data_in = 16'sd8;
            end

            default: begin
                core_matrix_sel = 0;
                core_addr = 0;
                core_data_in = 0;
            end

        endcase
    end

    // ------------------------------------------------
    // 5. Wrapper control signals
    // ------------------------------------------------

    always @(*) begin

        core_start     = 1'b0;
        core_load_done = 1'b0;
        core_array_done = 1'b0;

        case (wrapper_state)

            START: begin
                core_start = 1'b1;
            end

            LOAD: begin
                if (load_index == 7)
                    core_load_done = 1'b1;
            end

            COMPUTE: begin
                if (compute_count == 6)
                    core_array_done = 1'b1;
            end

            default: begin
            end

        endcase
    end

    // ------------------------------------------------
    // 6. Wrapper FSM operation
    // ------------------------------------------------

    always @(posedge clk) begin

        if (btn_reset) begin
            wrapper_state <= IDLE;
            load_index <= 0;
            compute_count <= 0;
        end

        else begin

            case (wrapper_state)

                IDLE: begin
                    if (start_pulse) begin
                        wrapper_state <= START;
                        load_index <= 0;
                    end
                end

                START: begin
                    wrapper_state <= LOAD;
                end

                LOAD: begin
                    if (load_index == 7) begin
                        wrapper_state <= CLEAR_WAIT;
                    end
                    else begin
                        load_index <= load_index + 1'b1;
                    end
                end

                CLEAR_WAIT: begin
                    compute_count <= 0;
                    wrapper_state <= COMPUTE;
                end

                COMPUTE: begin
                    if (compute_count == 6) begin
                        wrapper_state <= WAIT_DONE;
                    end
                    else begin
                        compute_count <= compute_count + 1'b1;
                    end
                end

                WAIT_DONE: begin
                    if (core_done)
                        wrapper_state <= IDLE;
                end

                default: begin
                    wrapper_state <= IDLE;
                end

            endcase
        end
    end

    // ------------------------------------------------
    // 7. Existing integrated systolic array
    // ------------------------------------------------

    (* mark_debug = "true" *) wire signed [32:0] c00;
    (* mark_debug = "true" *) wire signed [32:0] c01;
    (* mark_debug = "true" *) wire signed [32:0] c10;
    (* mark_debug = "true" *) wire signed [32:0] c11;

    top U_CORE (

        .clk(clk),
        .rst(btn_reset),
        .start(core_start),

        .matrix_sel(core_matrix_sel),
        .addr(core_addr),
        .data_in(core_data_in),

        .load_done(core_load_done),
        .array_done(core_array_done),

        .busy(core_busy),
        .done(core_done),

        .c00(c00),
        .c01(c01),
        .c10(c10),
        .c11(c11)
    );

    // ------------------------------------------------
    // 8. Board LED status
    // ------------------------------------------------

    reg done_latched;

    always @(posedge clk) begin
        if (btn_reset)
            done_latched <= 1'b0;
        else if (start_pulse)
            done_latched <= 1'b0;
        else if (core_done)
            done_latched <= 1'b1;
    end

    assign led_busy = core_busy;
    assign led_done = done_latched;

endmodule
