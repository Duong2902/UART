  `timescale 1ns/1ps

  module UART_gen_clk_tb;
    
    reg reset_n;
    reg sys_clk;
    reg [1:0] set_baud_rate;
    
    wire Sample_clk_out;
    wire clk_out;

    localparam SYS_CLK_PERIOD = 10; 

    UART_gen_clk uut (
      .reset_n(reset_n),
      .sys_clk(sys_clk),
      .set_baud_rate(set_baud_rate),
      .Sample_clk_out(Sample_clk_out),
      .clk_out(clk_out)
    );

    initial sys_clk = 0;
    always #(SYS_CLK_PERIOD/2) sys_clk = ~sys_clk;

    // Test case
    initial begin
      reset_n = 0;
      set_baud_rate = 2'b10; // default: Baud 9600
      
      #50 reset_n = 1;
      
      //#300000 set_baud_rate = 2'b01; // Baud 4800
      //#400000 set_baud_rate = 2'b00;// Baud 2400
      //#800000 set_baud_rate = 2'b11;// Baud 19200

      #1600000 $stop;
    end
    
    initial begin
      $dumpfile("UART_gen_clk_tb.vcd");
      $dumpvars(1, uut.Sample_clk_out, uut.clk_out);
    end
    
  endmodule
