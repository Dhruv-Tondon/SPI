module master_main(input clk,rst,start,MISO,
input [7:0] LOAD_data,
output logic CS,MOSI,BUSY,sclk,tick,
output logic [7:0] REC_data);

logic load,en;

master_fsm uut1 (.clk(clk),.rst(rst),
.tick(tick),.start(start),
.en(en),.load(load),.CS(CS));

spi_master_shift_reg uut2(.clk(clk),.rst(rst),
.tick(tick),.load(load),
.MISO(MISO),.LOAD_data(LOAD_data),
.MOSI(MOSI),.en(en),.sclk(sclk),.REC_data(REC_data));

clkgen #(10)uut3(.clk(clk),.sclk(sclk),
.tick(tick),.rst(rst));

assign BUSY=en;

endmodule


module tb_main;

logic clk, rst, start, MISO;
logic [7:0] LOAD_data;
logic [7:0] temp;

wire CS,MOSI,BUSY,sclk,tick;
wire [7:0] REC_data;

master_main dut (
    .clk(clk),.rst(rst),
    .start(start),.MISO(MISO),
    .LOAD_data(LOAD_data),.CS(CS),.MOSI(MOSI),.BUSY(BUSY),
    .sclk(sclk),.tick(tick),.REC_data(REC_data)
);

always #5 clk = ~clk;

int err_cnt = 0;
int pass_cnt = 0;

task automatic run_txn(input logic [7:0] tx_byte, input logic [7:0] exp_rx);
    @(posedge clk);
    LOAD_data = tx_byte;
    start = 1;
    @(posedge clk);
    start = 0;

    wait (BUSY == 1'b1);
    wait (BUSY == 1'b0);
    @(posedge clk);

    if (CS !== 1'b1) begin
        $display("FAIL :( t=%0t: CS did not return high after transfer (CS=%b)", $time, CS);
        err_cnt++;
    end

    if (REC_data !== exp_rx) begin
        $display("FAIL :( t=%0t: TX=%h | REC_data=%h (expected %h)", $time, tx_byte, REC_data, exp_rx);
        err_cnt++;
    end else begin
        $display("PASS :) t=%0t: TX=%h | REC_data=%h matched expected MISO pattern", $time, tx_byte, REC_data);
        pass_cnt++;
    end
endtask

task automatic drive_miso_byte(input logic [7:0] rx_byte);
    logic [7:0] sr;
    sr = rx_byte;
    repeat(8) begin
        {MISO, sr} = {sr[7], sr[6:0], 1'b0};
        #100;
    end
endtask

initial begin
    $dumpfile("spi_master.vcd");
    $dumpvars(0, tb_main);

    {clk,rst,start,MISO} = 4'b0100;;
    LOAD_data = 8'h00;
    temp = 8'h00;

    #20;
    rst = 0;
    #15;

    // 8'hA5 out, 8'h6A in
    temp = 8'h6A;
    fork
        run_txn(8'hA5, temp);
        begin
            wait (BUSY == 1'b1);
            drive_miso_byte(temp);
        end
    join
    #40;

    // 8'h3C out, 8'h1D in
    temp = 8'h1D;
    fork
        run_txn(8'h3C, temp);
        begin
            wait (BUSY == 1'b1);
            drive_miso_byte(temp);
        end
    join
    #40;

    // 8'hFF out, 8'hFF in
    temp = 8'hFF;
    fork
        run_txn(8'hFF, temp);
        begin
            wait (BUSY == 1'b1);
            drive_miso_byte(temp);
        end
    join
    #50;
    $display("\n%0d PASSED, %0d FAILED", pass_cnt, err_cnt);
    $finish;
end

endmodule