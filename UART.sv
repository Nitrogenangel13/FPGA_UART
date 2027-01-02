module UART #(parameter DATA_SIZE = 8, STOP_BITS = 1, PARITY_BIT = 0, PARITY_TYPE = 0) //STOP_BITS = no.of stop bits (1 or 2), PARITY_BIT = either 1 = parity or 0 = no parity, PARITY_TYPE = either 0 = EVEN or 1 = ODD 
            (input logic FPGA_clk, send_button,
            input logic [DATA_SIZE-1:0] switches,
            output logic TX);
    
    typedef enum { EVEN, ODD } parity;

    parity parity_bit_enum = parity'(PARITY_TYPE);
  
    logic start_UART_flag = 1'b0;
    logic parity_bit;
    logic BAUD_clk = 1'b0;
    logic prev_button;

    logic [12:0] count = '0;
    //logic [DATA_SIZE-1:0] data;
    logic [DATA_SIZE+STOP_BITS+1+PARITY_BIT:0] packet; //no minus one since the first bit has to be a definite low in order to start uart
                                                     //packet layout: STOP_BITS[1 or 2] + PARITY_BIT[1 or 0] + DATA_SIZE[5 to 8] + START_BIT[1] 
    logic [3:0] bits_sent = '0; 

    always_comb begin 
        
        //set value for packet:
        case (parity_bit_enum)
            EVEN: begin
                parity_bit = ^switches ^ 1'b0;
            end 
            ODD: begin
                parity_bit = ^switches ^ 1'b1;
            end
            default: begin
                parity_bit = ^switches ^ 1'b0;  //default to even parity
            end
        endcase
        
    end

    always_ff @( posedge FPGA_clk ) begin 
        
        //set the baud rate. This is for 9600 baud
        //the BAUD clock switches every (5208/2) clock cycles, where 5208 is the prescalar value 
        if (count >= 13'd2604) begin
            BAUD_clk <= ~BAUD_clk;
            count <= '0;
        end
        else
            count <= count + 1'b1;
    end

    always_ff @( posedge BAUD_clk ) begin 
        
        if(send_button == 1'b1 && prev_button == 1'b0 && !start_UART_flag)
            start_UART_flag <= 1'b1;
        

        if(start_UART_flag == 1'b1) begin
            
            TX <= packet[0];
            packet <= packet >> 1;
            bits_sent <= bits_sent + 4'b1; 

            if (bits_sent == DATA_SIZE + STOP_BITS + PARITY_BIT) begin
                start_UART_flag <= 1'b0;
                
            end
        end
        else if(!start_UART_flag) begin
            TX <= 1'b1;
            bits_sent <= '0; //reset bits sent                       
            //data <= switches;           //copy switch value into data register buffer
            if (PARITY_BIT == 1) begin
                if (STOP_BITS == 1) begin
                    packet <= {1'b1, parity_bit, switches, 1'b0};
                end
                else if (STOP_BITS == 2) begin
                    packet <= {2'b11, parity_bit, switches, 1'b0};
                end
            end
            else if (PARITY_BIT == 0) begin
                if (STOP_BITS == 1) begin
                    packet <= {1'b1, switches, 1'b0};
                end
                else if (STOP_BITS == 2) begin
                    packet <= {2'b11, switches, 1'b0};
                end
            end
        end         

        prev_button <= send_button;

    end


endmodule