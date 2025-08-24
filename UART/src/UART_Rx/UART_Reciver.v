module Reciver#(
    parameter                  word_size = 8,
    parameter                  num_sample_counter = 16
)(
    input                      sample_clk, reset_n, read_not_ready_in, Serial_in,
    output reg [word_size-1:0] RCV_datareg,
    output reg                 Error, stop_error, parity_error, rx_data_available_soon
);

    parameter                  num_state_bit = 2;
    parameter                  idle = 2'b00, start = 2'b01, reciving = 2'b10;

    reg [word_size-1:0]        RCV_shfreg;
    reg [num_state_bit-1:0]    state, next_state;
    reg                        parity_enable_ff, next_parity_enable_ff;

    reg [4:0]                  sample_counter;
    reg [3:0]                  bit_counter;

    reg                        inc_sample_counter, clr_sample_counter;
    reg                        inc_bit_counter, clr_bit_counter;
    reg                        shift, load;

    wire                       parity_check;
    assign                     parity_check = ^RCV_shfreg;

    // Combinational logic
    always @(*) begin
        rx_data_available_soon       = 0;
        Error                    = 0;
        stop_error               = 0;
        parity_error             = 0;
        clr_sample_counter       = 0;
        clr_bit_counter          = 0;
        inc_sample_counter       = 0;
        inc_bit_counter          = 0;
        shift                    = 0;
        load                     = 0;
        next_state               = state;
        next_parity_enable_ff    = parity_enable_ff;

        case(state)
            idle: begin
                if (Serial_in == 0)
                    next_state = start;
            end

            start: begin
                if (Serial_in == 1) begin
                    clr_sample_counter = 1;
                    clr_bit_counter    = 1;
                    next_state         = idle;
                end else if (sample_counter == (num_sample_counter/2 - 1)) begin
                    clr_sample_counter = 1;
                    clr_bit_counter    = 1;
                    next_state         = reciving;
                end else begin
                    inc_sample_counter = 1;
                end
            end

            reciving: begin
                if (sample_counter < num_sample_counter - 1) begin
                    inc_sample_counter = 1;
                end else begin
                    clr_sample_counter = 1;

                    if (bit_counter < word_size) begin
                        shift = 1;
                        inc_bit_counter = 1;
                    end else begin
                        rx_data_available_soon = 1;

                        if (parity_enable_ff) begin
                            clr_bit_counter = 1;
                            if (read_not_ready_in) begin
                                Error = 1;
                            end else if (Serial_in == 0) begin
                                stop_error = 1;
                            end else begin
                                load = 1;
                            end
                            next_parity_enable_ff = 0;
                            next_state = idle;
                        end else begin
                            if (Serial_in != parity_check) begin
                                parity_error = 1;
                                clr_bit_counter = 1;
                                next_parity_enable_ff = 0;
                                next_state = idle;
                            end else begin
                                next_parity_enable_ff = 1;
                                next_state = reciving;
                            end
                        end
                    end
                end
            end

            default: next_state = idle;
        endcase
    end

    // Sequential logic
    always @(posedge sample_clk or negedge reset_n) begin
        if (!reset_n) begin
            state               <= idle;
            sample_counter      <= 0;
            bit_counter         <= 0;
            RCV_shfreg          <= 0;
            RCV_datareg         <= 0;
            parity_enable_ff    <= 0;
            Error               <= 0;
            stop_error          <= 0;
            parity_error        <= 0;
            rx_data_available_soon  <= 0;
        end else begin
            state <= next_state;
            parity_enable_ff <= next_parity_enable_ff;

            if (clr_sample_counter) sample_counter <= 0;
            else if (inc_sample_counter) sample_counter <= sample_counter + 1;

            if (clr_bit_counter) bit_counter <= 0;
            else if (inc_bit_counter) bit_counter <= bit_counter + 1;

            if (shift) RCV_shfreg <= {Serial_in, RCV_shfreg[word_size-1:1]};
            if (load)  RCV_datareg <= RCV_shfreg;
        end
    end
endmodule
