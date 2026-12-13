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

// Mutation 19: Trigger start-bit detection on rx == 1 instead of rx == 0
// Mutation 20: Skip start-bit low verification at midpoint
// Mutation 21: Sample start bit after full bit period instead of midpoint
// Mutation 22: Omit capturing rx bit into rx_data_next
// Mutation 23: Store received data bits in reversed (MSB-first) order
// Mutation 24: Stop receiving after 7 data bits instead of 8
// Mutation 25: Skip waiting for STOP bit period

generate
    case ({m19, m20, m21, m22, m23, m24, m25})

        // =====================================================
        // m19..m25 = 0000000
        // Normal implementation
        // =====================================================
        7'b0000000: begin : gen_rx_0000000
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 0) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == (clock_divide-1)/2) begin
                            if (rx == 0) begin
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
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            rx_data_next[index_bit_reg] = rx;
                            if (index_bit_reg < 7) begin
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
                        if (clk_div_reg < clock_divide - 1) begin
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
        end

        // =====================================================
        // 1000000: Mutation 19 - Trigger start-bit detection on rx == 1 instead of rx == 0
        // =====================================================
        7'b1000000: begin : gen_rx_1000000
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 1) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == (clock_divide-1)/2) begin
                            if (rx == 0) begin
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
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            rx_data_next[index_bit_reg] = rx;
                            if (index_bit_reg < 7) begin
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
                        if (clk_div_reg < clock_divide - 1) begin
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
        end

        // =====================================================
        // 0100000: Mutation 20 - Skip start-bit low verification at midpoint
        // =====================================================
        7'b0100000: begin : gen_rx_0100000
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 0) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == (clock_divide-1)/2) begin
                            // Mutation 20: omit start-bit low verification at midpoint
                            clk_div_next = 0;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_START;
                        end
                    end

                    rx_DATA: begin
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            rx_data_next[index_bit_reg] = rx;
                            if (index_bit_reg < 7) begin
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
                        if (clk_div_reg < clock_divide - 1) begin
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
        end

        // =====================================================
        // 0010000: Mutation 21 - Sample start bit after full bit period instead of midpoint
        // =====================================================
        7'b0010000: begin : gen_rx_0010000
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 0) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == clock_divide-1) begin
                            if (rx == 0) begin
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
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            rx_data_next[index_bit_reg] = rx;
                            if (index_bit_reg < 7) begin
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
                        if (clk_div_reg < clock_divide - 1) begin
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
        end

        // =====================================================
        // 0001000: Mutation 22 - Omit capturing rx bit into rx_data_next
        // =====================================================
        7'b0001000: begin : gen_rx_0001000
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 0) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == (clock_divide-1)/2) begin
                            if (rx == 0) begin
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
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            // Mutation 22: omit data capture (rx_data_next[index_bit_reg] = rx;)
                            if (index_bit_reg < 7) begin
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
                        if (clk_div_reg < clock_divide - 1) begin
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
        end

        // =====================================================
        // 0000100: Mutation 23 - Store received data bits in reversed (MSB-first) order
        // =====================================================
        7'b0000100: begin : gen_rx_0000100
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 0) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == (clock_divide-1)/2) begin
                            if (rx == 0) begin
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
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            rx_data_next[3'd7 - index_bit_reg] = rx;
                            if (index_bit_reg < 7) begin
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
                        if (clk_div_reg < clock_divide - 1) begin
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
        end

        // =====================================================
        // 0000010: Mutation 24 - Stop receiving after 7 data bits instead of 8
        // =====================================================
        7'b0000010: begin : gen_rx_0000010
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 0) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == (clock_divide-1)/2) begin
                            if (rx == 0) begin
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
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            rx_data_next[index_bit_reg] = rx;
                            if (index_bit_reg < 6) begin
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
                        if (clk_div_reg < clock_divide - 1) begin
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
        end

        // =====================================================
        // 0000001: Mutation 25 - Skip waiting for STOP bit period
        // =====================================================
        7'b0000001: begin : gen_rx_0000001
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 0) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == (clock_divide-1)/2) begin
                            if (rx == 0) begin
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
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            rx_data_next[index_bit_reg] = rx;
                            if (index_bit_reg < 7) begin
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
                        // Mutation 25: skip waiting for STOP bit period
                        clk_div_next = 0;
                        rx_NEXT = rx_DONE;
                    end

                    rx_DONE: begin
                        rx_NEXT = rx_IDLE;
                    end

                    default: rx_NEXT = rx_IDLE;
                endcase
            end
        end

        // =====================================================
        // default: Fallback to normal implementation for multi-switch combinations
        // =====================================================
        default: begin : gen_rx_default
            always @(*) begin
                rx_NEXT = rx_STATE;
                clk_div_next = clk_div_reg;
                rx_data_next = rx_data_reg;
                index_bit_next = index_bit_reg;

                case (rx_STATE)
                    rx_IDLE: begin
                        clk_div_next = 0;
                        index_bit_next = 0;
                        if (rx == 0) begin
                            rx_NEXT = rx_START;
                        end
                        else begin
                            rx_NEXT = rx_IDLE;
                        end
                    end

                    rx_START: begin
                        if (clk_div_reg == (clock_divide-1)/2) begin
                            if (rx == 0) begin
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
                        if (clk_div_reg < clock_divide-1) begin
                            clk_div_next = clk_div_reg + 1'b1;
                            rx_NEXT = rx_DATA;
                        end
                        else begin
                            clk_div_next = 0;
                            rx_data_next[index_bit_reg] = rx;
                            if (index_bit_reg < 7) begin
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
                        if (clk_div_reg < clock_divide - 1) begin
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
        end

    endcase
endgenerate

assign rx_data_out = rx_data_reg;

endmodule
