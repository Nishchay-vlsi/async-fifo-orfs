`timescale 1ns/1ps
module tb_async_fifo;
    reg wclk = 0, rclk = 0, wrst_n = 0, rrst_n = 0, winc = 0, rinc = 0;
    reg [7:0] wdata = 0;
    wire [7:0] rdata;
    wire wfull, rempty;
    async_fifo #(.DW(8), .AW(4)) dut (.wclk(wclk), .wrst_n(wrst_n), .winc(winc), .wdata(wdata), .wfull(wfull),
                                      .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc), .rdata(rdata), .rempty(rempty));
    always #5 wclk = ~wclk;      // 100 MHz write clock
    always #7 rclk = ~rclk;      // about 71 MHz read clock

    reg [7:0] expected [0:8191];
    integer wcount = 0, rcount = 0, errors = 0;
    integer wprob = 0, rprob = 0;
    reg saw_full = 0, saw_empty = 0;

    always @(posedge wclk) if (wfull) saw_full <= 1;
    always @(posedge rclk) if (rempty && rrst_n) saw_empty <= 1;

    // writer
    always @(posedge wclk) if (wrst_n) begin
        if (winc && !wfull) begin expected[wcount] = wdata; wcount = wcount + 1; end
        winc <= (($random & 255) < wprob);
        wdata <= $random;
    end
    // reader: check data on every accepted read
    always @(posedge rclk) if (rrst_n) begin
        if (rinc && !rempty) begin
            if (rdata !== expected[rcount]) begin
                errors = errors + 1;
                $display("FAIL: read %0d got %h expected %h", rcount, rdata, expected[rcount]);
            end
            rcount = rcount + 1;
        end
        rinc <= (($random & 255) < rprob);
    end

    initial begin
        wprob = 200; rprob = 60;       // writer fast, reader slow: FIFO should fill up
        #50 wrst_n = 1; rrst_n = 1;
        #5000;
        if (!saw_full) begin errors = errors + 1; $display("FAIL: FIFO never reported full"); end
        else $display("PASS: full flag seen (wcount=%0d rcount=%0d)", wcount, rcount);
        saw_empty = 0;
        wprob = 40; rprob = 220;       // writer slow, reader fast: FIFO should drain
        #8000;
        if (!saw_empty) begin errors = errors + 1; $display("FAIL: FIFO never emptied"); end
        else $display("PASS: empty flag seen (wcount=%0d rcount=%0d)", wcount, rcount);
        wprob = 128; rprob = 128;      // random traffic
        #40000;
        wprob = 0;                      // stop writing, drain everything
        #5000;
        if (rcount !== wcount) begin errors = errors + 1; $display("FAIL: wrote %0d read %0d", wcount, rcount); end
        else $display("PASS: all %0d words read in order", rcount);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
