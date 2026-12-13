module uart_rx(clk,rst,rx,rx_data_out);
import mut_def::*;


parameter clk_freq = 50000000; //MHz
parameter baud_rate = 19200; //bits per second
input clk;
input rst;
input rx;
output [7:0] rx_data_out;

localparam clock_divide = (clk_freq/baud_rate);

enum bit [2:0] { rx_IDLE = 3'b000,
                 rx_START = 3'b001,
		 rx_DATA = 3'b010,
		 rx_STOP = 3'b011,
		 rx_DONE = 3'b100 } rx_STATE, rx_NEXT;
					 
logic [11:0] clk_div_reg,clk_div_next;
logic [7:0] rx_data_reg,rx_data_next;
logic [2:0] index_bit_reg,index_bit_next;


generate
    case ({m15, m16, m17, m18})

        // =====================================================
        // m15 m16 m17 m18 = 0000
        // Normal implementation
        // =====================================================
        4'b0000: begin : gen_0000
            always_ff @(posedge clk) begin
                if (rst) begin
                    rx_STATE      <= rx_IDLE;
                    clk_div_reg   <= 0;
                    rx_data_reg   <= 0;
                    index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 0001: Mutation 18 - do not reset index_bit_reg
        // =====================================================
        4'b0001: begin : gen_0001
            always_ff @(posedge clk) begin
                if (rst) begin
                    rx_STATE    <= rx_IDLE;
                    clk_div_reg <= 0;
                    rx_data_reg <= 0;
                    // index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 0010: Mutation 17 - do not reset rx_data_reg
        // =====================================================
        4'b0010: begin : gen_0010
            always_ff @(posedge clk) begin
                if (rst) begin
                    rx_STATE      <= rx_IDLE;
                    clk_div_reg   <= 0;
                    // rx_data_reg <= 0;
                    index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 0011: Mutations 18 + 19
        // =====================================================
        4'b0011: begin : gen_0011
            always_ff @(posedge clk) begin
                if (rst) begin
                    rx_STATE    <= rx_IDLE;
                    clk_div_reg <= 0;
                    // rx_data_reg <= 0;
                    // index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 0100: Mutation 16 - do not reset clk_div_reg
        // =====================================================
        4'b0100: begin : gen_0100
            always_ff @(posedge clk) begin
                if (rst) begin
                    rx_STATE      <= rx_IDLE;
                    // clk_div_reg <= 0;
                    rx_data_reg   <= 0;
                    index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 0101: Mutations 17 + 19
        // =====================================================
        4'b0101: begin : gen_0101
            always_ff @(posedge clk) begin
                if (rst) begin
                    rx_STATE    <= rx_IDLE;
                    // clk_div_reg <= 0;
                    rx_data_reg <= 0;
                    // index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 0110: Mutations 17 + 18
        // =====================================================
        4'b0110: begin : gen_0110
            always_ff @(posedge clk) begin
                if (rst) begin
                    rx_STATE    <= rx_IDLE;
                    // clk_div_reg <= 0;
                    // rx_data_reg <= 0;
                    index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 0111: Mutations 17 + 18 + 19
        // =====================================================
        4'b0111: begin : gen_0111
            always_ff @(posedge clk) begin
                if (rst) begin
                    rx_STATE <= rx_IDLE;
                    // clk_div_reg <= 0;
                    // rx_data_reg <= 0;
                    // index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 1000: Mutation 15 - asynchronous active-low reset
        // =====================================================
        4'b1000: begin : gen_1000
            always_ff @(posedge clk or negedge rst) begin
                if (rst) begin
                    rx_STATE      <= rx_IDLE;
                    clk_div_reg   <= 0;
                    rx_data_reg   <= 0;
                    index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 1001: Mutations 16 + 19
        // =====================================================
        4'b1001: begin : gen_1001
            always_ff @(posedge clk or negedge rst) begin
                if (rst) begin
                    rx_STATE    <= rx_IDLE;
                    clk_div_reg <= 0;
                    rx_data_reg <= 0;
                    // index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 1010: Mutations 16 + 18
        // =====================================================
        4'b1010: begin : gen_1010
            always_ff @(posedge clk or negedge rst) begin
                if (rst) begin
                    rx_STATE      <= rx_IDLE;
                    clk_div_reg   <= 0;
                    // rx_data_reg <= 0;
                    index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 1011: Mutations 16 + 18 + 19
        // =====================================================
        4'b1011: begin : gen_1011
            always_ff @(posedge clk or negedge rst) begin
                if (rst) begin
                    rx_STATE    <= rx_IDLE;
                    clk_div_reg <= 0;
                    // rx_data_reg <= 0;
                    // index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 1100: Mutations 16 + 17
        // =====================================================
        4'b1100: begin : gen_1100
            always_ff @(posedge clk or negedge rst) begin
                if (rst) begin
                    rx_STATE <= rx_IDLE;
                    // clk_div_reg <= 0;
                    rx_data_reg   <= 0;
                    index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 1101: Mutations 16 + 17 + 19
        // =====================================================
        4'b1101: begin : gen_1101
            always_ff @(posedge clk or negedge rst) begin
                if (rst) begin
                    rx_STATE <= rx_IDLE;
                    // clk_div_reg <= 0;
                    rx_data_reg <= 0;
                    // index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 1110: Mutations 16 + 17 + 18
        // =====================================================
        4'b1110: begin : gen_1110
            always_ff @(posedge clk or negedge rst) begin
                if (rst) begin
                    rx_STATE <= rx_IDLE;
                    // clk_div_reg <= 0;
                    // rx_data_reg <= 0;
                    index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

        // =====================================================
        // 1111: Mutations 16 + 17 + 18 + 19
        // =====================================================
        4'b1111: begin : gen_1111
            always_ff @(posedge clk or negedge rst) begin
                if (rst) begin
                    rx_STATE <= rx_IDLE;
                    // clk_div_reg <= 0;
                    // rx_data_reg <= 0;
                    // index_bit_reg <= 0;
                end
                else begin
                    rx_STATE      <= rx_NEXT;
                    clk_div_reg   <= clk_div_next;
                    rx_data_reg   <= rx_data_next;
                    index_bit_reg <= index_bit_next;
                end
            end
        end

    endcase
endgenerate

always @(*) begin
rx_NEXT = rx_STATE;
clk_div_next = clk_div_reg;
rx_data_next = rx_data_reg;
index_bit_next = index_bit_reg;

case(rx_STATE)					 

rx_IDLE: begin
clk_div_next = 0;
index_bit_next = 0;
if(rx == 0) begin
rx_NEXT = rx_START;
end
else begin
rx_NEXT = rx_IDLE;
end
end

rx_START: begin
if(clk_div_reg == (clock_divide-1)/2) begin
if(rx == 0) begin
clk_div_next = 0;
rx_NEXT = rx_DATA;
end
else begin
rx_NEXT = rx_IDLE;
end
end
else begin
clk_div_next = clk_div_reg + 1'b1;
rx_NEXT = rx_START;
end
end

rx_DATA: begin
if(clk_div_reg < clock_divide-1) begin
clk_div_next = clk_div_reg + 1'b1;
rx_NEXT = rx_DATA;
end
else begin
clk_div_next = 0;
rx_data_next[index_bit_reg] = rx;
if(index_bit_reg < 7) begin
index_bit_next = index_bit_reg + 1'b1;
rx_NEXT = rx_DATA;
end
else begin
index_bit_next = 0;
rx_NEXT = rx_STOP;
end
end
end

rx_STOP: begin
if(clk_div_reg < clock_divide - 1) begin
clk_div_next = clk_div_reg + 1'b1;
rx_NEXT = rx_STOP;
end
else begin
clk_div_next = 0;
rx_NEXT = rx_DONE;
end
end

rx_DONE: begin
rx_NEXT = rx_IDLE;
end

default: rx_NEXT = rx_IDLE;
endcase
end

assign rx_data_out = rx_data_reg;

endmodule
