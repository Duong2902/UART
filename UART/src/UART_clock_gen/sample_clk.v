module Sample_clk(
    input wire         reset_n,     
    input wire         sys_clk,       
    input wire  [1:0]  set_baud_rate,  
    output reg         Sample_clk   
);

reg [11:0]  final_value;  
reg [11:0]  count;  

localparam BAUD24      = 2'b00,
           BAUD48      = 2'b01,
           BAUD96      = 2'b10,
           BAUD192     = 2'b11;

always @(*) 
begin
    case (set_baud_rate)
      BAUD24: final_value  = 12'd2604;   // 16 * 2400 BaudRate.
      BAUD48: final_value  = 12'd1302;   // 16 * 4800 BaudRate.
      BAUD96: final_value  = 12'd651;    // 16 * 9600 BaudRate.
      BAUD192: final_value = 12'd325;    // 16 * 19200 BaudRate.
      default: final_value = 12'd651;    // default: 16 * 9600 BaudRate.
    endcase
end

always @(negedge reset_n, posedge sys_clk) 
begin
  if(!reset_n) 
  begin
    count  <= 12'd0;
    Sample_clk <= 1'b0;
  end
  else 
  begin
    if(count == final_value)
    begin
      Sample_clk <= ~Sample_clk;
      count    <= 12'd0;
    end
    else 
    begin
      count   <= count + 1'd1;
      Sample_clk <= Sample_clk;
    end
  end
end

endmodule