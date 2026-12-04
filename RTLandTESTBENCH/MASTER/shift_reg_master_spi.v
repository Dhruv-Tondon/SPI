module spi_master_shift_reg (input clk,rst,tick,load,MISO,en,sclk,
input [7:0] LOAD_data,
output logic MOSI,
output logic [7:0] REC_data);

logic [7:0] SEND_data;
logic [2:0] bit_idx;
logic [3:0] rx_cnt;
logic half_toggle;

always_ff@(posedge clk or posedge rst) begin

    if(rst)begin
        REC_data<=0;
        SEND_data<=0;
        MOSI<=0;
        bit_idx<=0;
        rx_cnt<=0;
        half_toggle<=0;
    end 
    else begin
    if (load) begin
        REC_data <= 0;
        SEND_data <= LOAD_data;
        MOSI <= LOAD_data[7];
        bit_idx <= 0;
        rx_cnt <= 0;
        half_toggle <= 0;
    end

    else if (tick && en) begin
        if (!half_toggle) begin
            if (rx_cnt < 4'd8) begin
                REC_data <= {REC_data[6:0], MISO};
                rx_cnt <= rx_cnt + 4'd1;
            end
            half_toggle <= 1;
        end
        else begin
            half_toggle <= 0;
            if (bit_idx != 3'd7) begin
                bit_idx <= bit_idx + 3'd1;
                SEND_data <= {SEND_data[6:0], 1'b0};
                MOSI <= SEND_data[6];
            end
        end
    end
end
end

endmodule