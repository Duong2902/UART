module clk(
    input wire         reset_n,     
    input wire         sys_clk,       
    input wire  [1:0]  set_baud_rate,  
    output reg         clk 
);

reg [15:0]  final_value;  
reg [15:0]  count;  

localparam BAUD24      = 2'b00,
           BAUD48      = 2'b01,
           BAUD96      = 2'b10,
           BAUD192     = 2'b11;

always @(*) 
begin
    case (set_baud_rate)
      BAUD24: final_value  = 16'd41666;   // 2400 BaudRate.
      BAUD48: final_value  = 16'd20833;   // 4800 BaudRate.
      BAUD96: final_value  = 16'd10416;   // 9600 BaudRate.
      BAUD192: final_value = 16'd5208;    // 19200 BaudRate.
      default: final_value = 16'd10416;   // default: 9600 BaudRate.
    endcase
end

always @(negedge reset_n, posedge sys_clk) 
begin
  if(!reset_n) 
  begin
    count  <= 16'd0;
    clk  <= 1'b0;
  end
  else 
  begin
    if(count == final_value)
    begin
      clk <= ~clk;
      count <= 16'd0;
    end
    else 
    begin
      count <= count + 1'd1;
      clk <= clk;
    end
  end
end

endmodule