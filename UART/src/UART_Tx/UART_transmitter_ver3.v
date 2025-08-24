module UART_transmitter_ver3 #(
    parameter word_size = 8,    
    //parameter size_bit_count = $clog2(word_size + 3) - 1            
    parameter size_bit_count = 3 
) (
    output                      Serial_out,
    input   [word_size - 1:0]   Data_Bus,
    input                       Byte_ready, // báo rằng Data_bus có dữ liệu hợp lệ
    input                       Load_XMT_datareg,   //used by host to load data register
    input                       T_byte,     // bắt đầu quá trình truyền 1 data package
    input                       Clock,
    input                       reset_
);
    
    parameter one_hot_count = 3;            // number of one-hot states
    parameter state_count = one_hot_count;  // number of bits in state register
    
    parameter idle = 3'b001, waiting = 3'b010, sending = 3'b100;
    parameter all_ones = (1 << (word_size + 2)) - 1;  
    //VD: 10 bits: parity + 8 data + start

    reg [word_size - 1:0]   XMT_datareg;    // transmit data register 
    reg [word_size + 1:0]   XMT_shftreg;    // transmit shift register: { parity bit, data, start bit}
    reg                     Load_XMT_shftreg;
    reg [state_count - 1:0] state, next_state;
    reg [size_bit_count:0]  bit_count;      // counts the bits that are transmitted (start + 8 data + parity + stop)
    reg                     clear;
    reg                     shift;
    reg                     start;

    assign Serial_out = XMT_shftreg[0];     // LSB của thanh ghi dịch

    // even parity bit them 1 bit vào để số bit 1 trong dữ liệu là chẵn
    //VD: 1010 0101 -> 1 + 0 + 1 + 0 + 0 + 1 + 0 + 1 = 4  (chẵn) -> parity bit = 0
    //VD: 1010 0100 -> 1 + 0 + 1 + 0 + 0 + 1 + 0 + 0 = 3 (lẻ) -> parity bit = 1
    wire parity_bit;
    assign parity_bit = ^XMT_datareg;       

    always @(state, Byte_ready, bit_count, T_byte) begin: Output_and_next_state
        Load_XMT_shftreg = 0;
        clear = 0;
        shift = 0;
        start = 0;
        next_state = state;
        case (state)
            idle: 
                if(Byte_ready == 1) begin
                    Load_XMT_shftreg = 1;
                    next_state = waiting;
                end  
            waiting:
                if(T_byte == 1) begin
                    start = 1;
                    next_state = sending;
                end
            sending: 
                if(bit_count != word_size + 2) // 10 bit: start (1) + data (8) + parity (1) 
                    shift = 1;
                else begin
                    clear = 1;
                    next_state = idle;
                end
            default: 
                next_state = idle;
        endcase
    end

    always @(posedge Clock or negedge reset_) begin: State_Transitions
        if(reset_ == 0) 
            state <= idle;
        else
            state <= next_state;
    end

    always @(posedge Clock or negedge reset_) begin: Register_Transfers
        if(reset_ == 0) begin
            XMT_shftreg <= all_ones;
            bit_count <= 0;
        end
        else begin
            if(Load_XMT_datareg == 1)
                XMT_datareg <= Data_Bus;
            
            if(Load_XMT_shftreg == 1) begin
                XMT_shftreg <= {parity_bit, XMT_datareg, 1'b1}; //load shift reg, insert stop bit, parity bit
            end

            if(start == 1)
                XMT_shftreg[0] <= 0;    //signal start of transimission
            
            if(clear == 1)  
                bit_count <= 0;
            else if(shift == 1) 
                bit_count <= bit_count + 1;

            if(shift == 1)
                XMT_shftreg <= {1'b1, XMT_shftreg[word_size + 1:1]}; // Dịch phải, điền 1
        end
    end
endmodule