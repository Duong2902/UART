`timescale 1ns/1ps

module tb_Receiver;

    parameter word_size = 8;
    parameter num_sample_counter = 16;
    parameter BIT_PERIOD = num_sample_counter * 20; 

    reg sample_clk = 0, reset_n = 0, read_not_ready_in = 0;
    reg Serial_in;
    wire [word_size-1:0] RCV_datareg;
    wire rx_data_available_soon, stop_error, parity_error, Error;

    Reciver #(
        .word_size(word_size),
        .num_sample_counter(num_sample_counter)
    ) uut (
        .sample_clk(sample_clk),
        .reset_n(reset_n),
        .read_not_ready_in(read_not_ready_in),
        .Serial_in(Serial_in),
        .RCV_datareg(RCV_datareg),
        .rx_data_available_soon(rx_data_available_soon),
        .stop_error(stop_error),
        .parity_error(parity_error),
        .Error(Error)
    );

    always #10 sample_clk = ~sample_clk; 

    task send_uart_frame(input [7:0] data, input stop_bit);
        integer i;
        reg parity_bit;
        begin
            parity_bit = (^data); 

            // Start bit
            Serial_in = 0;
            #(BIT_PERIOD);

            // Data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                Serial_in = data[i];
                #(BIT_PERIOD);
            end

            // Parity bit
            Serial_in = parity_bit;
            #(BIT_PERIOD);

            // Stop bit
            Serial_in = stop_bit;
            #(BIT_PERIOD);

            // Idle
            #(BIT_PERIOD);
        end
    endtask

    initial begin
    $display("Starting UART Receiver Test...");
    Serial_in = 1; // Idle
    reset_n = 0;   

    repeat(20) @(posedge sample_clk);

    reset_n = 1; 

    repeat(5) @(posedge sample_clk);

    //read_not_ready_in =1;
    send_uart_frame(8'b01100101,1);

    // Chờ dữ liệu được nhận
    repeat(50) @(posedge sample_clk);

    if (RCV_datareg == 8'b01100101 && parity_error == 0 && stop_error == 1) begin
        $display(" Test passed: Received data = %h", RCV_datareg);
    end else begin
        $display(" Test failed:");
        $display("   RCV_datareg       = %h", RCV_datareg);
        $display("   parity_error      = %b", parity_error);
        $display("   stop_error        = %b", stop_error);
    end

    $finish;
end
endmodule
