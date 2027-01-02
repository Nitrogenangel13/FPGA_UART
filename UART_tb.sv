module UART_tb;


parameter int DATA_SIZE = 8, STOP_BITS = 1, PARITY_BIT = 1, PARITY_TYPE = 1;

logic FPGA_clk, send_button, TX;
logic [DATA_SIZE-1:0] switches;

UART #(.DATA_SIZE(DATA_SIZE), .STOP_BITS(STOP_BITS), .PARITY_BIT(PARITY_BIT), .PARITY_TYPE(PARITY_TYPE)) UART1 (.*);


always begin
    #10ns FPGA_clk = 1'b1;
    #10ns FPGA_clk = 1'b0;
end

initial begin
    FPGA_clk = 1'b0;
    send_button = 1'b1;

    #30ns switches = 8'b01010110;
    #200000ns send_button = 1'b0;
    #200000ns send_button = 1'b1;
    
end

endmodule