module UART_transmitter_tb_check;
integer fgolden, foutput;
integer golden_bit, output_bit, t;
integer error_count = 0;
integer golden_check;
integer i;

initial begin
fgolden = $fopen("C:/Users/user/OneDrive/Documents/EDABK/SOC/UART/UART_Tx/golden_output.txt", "r");
foutput = $fopen("C:/Users/user/OneDrive/Documents/EDABK/SOC/UART/UART_Tx/output.txt", "r");

if (fgolden == 0 || foutput == 0) begin
        $display("ERROR: Cannot open file.");
        $finish;
end


while (!$feof(fgolden) ) begin
    $fscanf(fgolden, "%b\n", golden_bit);

    for(i=10; i>=0; i=i+1) begin
        $fscanf(foutput, "%b\n", output_bit);
        golden_check = (golden_bit>>i)&1;  
        if(golden_check != output_bit) begin
            error_count = error_count+1;
            $display("error at bit %0d: expected %b, got %b", i, golden_check, output_bit);
        end
    end
end

$fclose(foutput);
$fclose(fgolden);
if (error_count == 0) begin
            $display(" No errors detected! Files match.");
        end else begin
            $display(" Total errors: %0d", error_count);
        end
$finish;
end 
endmodule