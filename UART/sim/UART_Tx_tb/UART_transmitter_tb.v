`timescale 1ns / 1ps

module UART_transmitter_tb;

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

    integer                 input_file;
    integer                 output_file;
    integer                 scan_file;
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

        input_file = $fopen("C:/Users/user/OneDrive/Documents/EDABK/SOC/UART/UART_Tx/input.txt", "r");
        output_file = $fopen("C:/Users/user/OneDrive/Documents/EDABK/SOC/UART/UART_Tx/output.txt", "w");
        if (input_file == 0) begin
            $display("Error: Cannot open input.txt");
            $finish;
        end
        if (output_file == 0) begin
            $display("Error: Cannot open output.txt");
            $finish;
        end

        #20 reset_n = 1;

        while (!$feof(input_file)) begin
            scan_file = $fscanf(input_file, "%b\n", input_data);
            if (scan_file == 1) begin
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

                repeat(11) begin
                    @(posedge clk);
                    $fwrite(output_file, " Serial_out=%b\n", serial_out);
                end
            end
        end

        #100;
        $fclose(input_file);
        $fclose(output_file);
        $display("Simulation completed.");
        $finish;
    end


endmodule