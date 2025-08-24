module Sample_clk(
    input wire         reset_n,     
    input wire         sys_clk,       
    input wire  [1:0]  set_baud_rate,  
    output reg         Sample_clk   
);

reg [10:0]  final_value;  
reg [10:0]  count;  

localparam BAUD24      = 2'b00,
           BAUD48      = 2'b01,
           BAUD96      = 2'b10,
           BAUD192     = 2'b11;

always @(set_baud_rate) 
begin
    case (set_baud_rate)
      BAUD24: final_value  = 11'd1302;   // 16 * 2400 BaudRate.
      BAUD48: final_value  = 11'd651;   // 16 * 4800 BaudRate.
      BAUD96: final_value  = 11'd326;    // 16 * 9600 BaudRate.
      BAUD192: final_value = 11'd163;    // 16 * 19200 BaudRate.
      default: final_value = 11'd326;    // default: 16 * 9600 BaudRate.
    endcase
end

always @(negedge reset_n, posedge sys_clk) 
begin
  if(!reset_n) 
  begin
    count  <= 11'd1;
    Sample_clk <= 1'b0;
  end
  else 
  begin
    if(count == final_value)
    begin
      Sample_clk <= ~Sample_clk;
      count    <= 11'd1;
    end
    else 
    begin
      count   <= count + 1'd1;
      Sample_clk <= Sample_clk;
    end
  end
end

endmodule

module baudrate(
    input wire         reset_n,     
    input wire         sys_clk,       
    input wire  [1:0]  set_baud_rate,  
    output reg         clk 
);

reg [14:0]  final_value;  
reg [14:0]  count;  

localparam BAUD24      = 2'b00,
           BAUD48      = 2'b01,
           BAUD96      = 2'b10,
           BAUD192     = 2'b11;

always @(set_baud_rate) 
begin
    case (set_baud_rate)
      BAUD24: final_value  = 15'd20833;   // 2400 BaudRate.
      BAUD48: final_value  = 15'd10416;   // 4800 BaudRate.
      BAUD96: final_value  = 15'd5208;   // 9600 BaudRate.
      BAUD192: final_value = 15'd2604;    // 19200 BaudRate.
      default: final_value = 15'd5208;   // default: 9600 BaudRate.
    endcase
end

always @(negedge reset_n, posedge sys_clk) 
begin
  if(!reset_n) 
  begin
    count  <= 15'd1;
    clk  <= 1'b0;
  end
  else 
  begin
    if(count == final_value)
    begin
      clk <= ~clk;
      count <= 15'd1;
    end
    else 
    begin
      count <= count + 1'd1;
      clk <= clk;
    end
  end
end

endmodule

module UART_gen_clk(
    input wire         reset_n,     
    input wire         sys_clk,       
    input wire  [1:0]  set_baud_rate,  
    output wire        Sample_clk_out,  
    output wire        clk_out
);

    Sample_clk sample (
        .reset_n(reset_n),
        .sys_clk(sys_clk),
        .set_baud_rate(set_baud_rate),
        .Sample_clk(Sample_clk_out)
    );

    baudrate baudrate (
        .reset_n(reset_n),
        .sys_clk(sys_clk),
        .set_baud_rate(set_baud_rate),
        .clk(clk_out)
    );

endmodule