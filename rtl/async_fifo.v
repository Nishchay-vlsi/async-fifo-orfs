// Asynchronous FIFO with Gray-code pointers and 2-flop synchronizers
module async_fifo #(parameter DW = 8, parameter AW = 4) (
    input               wclk, wrst_n, winc,
    input  [DW-1:0]     wdata,
    output reg          wfull,
    input               rclk, rrst_n, rinc,
    output [DW-1:0]     rdata,
    output reg          rempty
);
    reg [DW-1:0] mem [0:(1<<AW)-1];

    // ---------------- write domain ----------------
    reg  [AW:0] wbin, wgray;
    reg  [AW:0] wq1_rptr, wq2_rptr;          // read pointer synchronized into wclk
    wire [AW:0] wbin_next  = wbin + {{AW{1'b0}}, (winc & ~wfull)};
    wire [AW:0] wgray_next = (wbin_next >> 1) ^ wbin_next;
    wire        wfull_val  = (wgray_next == {~wq2_rptr[AW:AW-1], wq2_rptr[AW-2:0]});

    always @(posedge wclk or negedge wrst_n)
        if (!wrst_n) {wq2_rptr, wq1_rptr} <= 0;
        else         {wq2_rptr, wq1_rptr} <= {wq1_rptr, rgray};

    always @(posedge wclk or negedge wrst_n)
        if (!wrst_n) begin wbin <= 0; wgray <= 0; wfull <= 1'b0; end
        else begin wbin <= wbin_next; wgray <= wgray_next; wfull <= wfull_val; end

    always @(posedge wclk)
        if (winc & ~wfull) mem[wbin[AW-1:0]] <= wdata;

    // ---------------- read domain ----------------
    reg  [AW:0] rbin, rgray;
    reg  [AW:0] rq1_wptr, rq2_wptr;          // write pointer synchronized into rclk
    wire [AW:0] rbin_next  = rbin + {{AW{1'b0}}, (rinc & ~rempty)};
    wire [AW:0] rgray_next = (rbin_next >> 1) ^ rbin_next;
    wire        rempty_val = (rgray_next == rq2_wptr);

    always @(posedge rclk or negedge rrst_n)
        if (!rrst_n) {rq2_wptr, rq1_wptr} <= 0;
        else         {rq2_wptr, rq1_wptr} <= {rq1_wptr, wgray};

    always @(posedge rclk or negedge rrst_n)
        if (!rrst_n) begin rbin <= 0; rgray <= 0; rempty <= 1'b1; end
        else begin rbin <= rbin_next; rgray <= rgray_next; rempty <= rempty_val; end

    assign rdata = mem[rbin[AW-1:0]];
endmodule
