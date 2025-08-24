`timescale 1ns / 1ps

module UART_transmitter_tb_ver2;

    parameter word_size = 8;
    parameter size_bit_count = 3;
    parameter CLK_PERIOD = 10; 

    reg                     clk;
    reg                     reset_n;
    reg [word_size-1:0]     data_bus;
    reg                     byte_ready;
    reg                     load_xmt_datareg;
    reg                     t_byte;
    wire                    serial_out;

    reg [word_size-1:0]     input_data;

    UART_transmitter_ver3 #(
        .word_size(word_size),
        .size_bit_count(size_bit_count)
    ) uut (
        .Serial_out(serial_out),
        .Data_Bus(data_bus),
        .Byte_ready(byte_ready),
        .Load_XMT_datareg(load_xmt_datareg),
        .T_byte(t_byte),
        .Clock(clk),
        .reset_(reset_n)
    );

    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    initial begin
        reset_n = 0;
        data_bus = 0;
        byte_ready = 0;
        load_xmt_datareg = 0;
        t_byte = 0;

        #20 reset_n = 1;

        // Nhập mẫu test trực tiếp (hoặc từ file nếu cần)
        input_data = 8'b01101000;  // ví dụ

        @(posedge clk);
        data_bus = input_data;
        load_xmt_datareg = 1;
        @(posedge clk);
        load_xmt_datareg = 0;

        @(posedge clk);
        byte_ready = 1;
        @(posedge clk);
        byte_ready = 0;

        @(posedge clk);
        t_byte = 1;
        @(posedge clk);
        t_byte = 0;

        // Chờ đủ chu kỳ truyền 11 bit để quan sát waveform
        repeat(20) @(posedge clk);

        $display("Simulation done.");
        $stop;  // Dừng tại đây để xem waveform
    end

endmodule
