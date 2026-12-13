package mut_def;
// UART TX Mutations (m0 - m14)
parameter bit m0=0;  // TX: Initialize index_bit_reg to 7 on reset (IDLE clears it before use)
parameter bit m1=0;  // TX: Omit clk_div_reg reset
parameter bit m2=0;  // TX: Omit tx_out_reg reset
parameter bit m3=0;  // TX: Omit index_bit_reg reset
parameter bit m4=0;  // TX: Ignore data capture when start is asserted in IDLE
parameter bit m5=0;  // TX: Drive TX low in IDLE / double clock divide count
parameter bit m6=0;  // TX: Drop bit 0 during data capture (tx_data_in[7:1])
parameter bit m7=0;  // TX: Drive START bit high instead of low
parameter bit m8=0;  // TX: Extend START duration to two bit periods
parameter bit m9=0; // TX: Send only data bit 0, then STOP (index counts down from 0; frame too short)
parameter bit m10=0; // TX: Extend STOP duration to three bit periods
parameter bit m11=0; // TX: Shorten each DATA bit period by one clock cycle
parameter bit m12=0; // TX: Drive STOP low instead of UART idle-high level
parameter bit m13=0; // TX: Keep done_tx asserted in every state
parameter bit m14=0; // TX: Accept new data word while START/DATA in progress

// UART RX Mutations (m15 - m25)
parameter bit m15=0; // RX: Asynchronous active-low reset
parameter bit m16=0; // RX: Do not reset clk_div_reg
parameter bit m17=0; // RX: Do not reset rx_data_reg
parameter bit m18=0; // RX: Do not reset index_bit_reg
parameter bit m19=0; // RX: Trigger start-bit detection on rx == 1 instead of rx == 0
parameter bit m20=0; // RX: Skip start-bit low verification at midpoint
parameter bit m21=0; // RX: Sample start bit after full bit period instead of midpoint
parameter bit m22=0; // RX: Omit capturing rx bit into rx_data_next
parameter bit m23=0; // RX: Store received data bits in reversed (MSB-first) order
parameter bit m24=0; // RX: Stop receiving after 7 data bits instead of 8
parameter bit m25=0; // RX: Skip waiting for STOP bit period
endpackage
