`timescale 1ns/1ps
module tb;
    reg clk = 0, rst = 1, start = 0, got = 0;
    reg [7:0] din = 0;
    wire line, busy, valid;
    wire [7:0] dout;
    integer i, errors = 0;
  wire frame_err;
integer ferr = 0;

    always #5 clk = ~clk;                 // 100 MHz

  uart_tx #(.CLKS_PER_BIT(868)) t (.clk(clk), .rst(rst), .start(start),
                                     .data(din), .tx(line), .busy(busy));
    uart_rx r (.clk(clk), .rst(rst), .rx(line),
               .data(dout), .valid(valid),.frame_err(frame_err));

    always @(posedge valid) got = 1;      // remember the short pulse

  always @(posedge frame_err) ferr = ferr + 1;  
  initial begin
        repeat (5) @(negedge clk);
        rst = 0;
        repeat (5) @(negedge clk);

        for (i = 0; i < 256; i = i + 1) begin
            din = i;
            got = 0;
            start = 1;
            @(negedge clk);
            start = 0;

            @(negedge busy);              // transmitter is done
            repeat (2000) @(negedge clk); // give the receiver time

            if (!got) begin
                errors = errors + 1;
                $display("byte %h: no valid", din);
            end else if (dout !== din) begin
                errors = errors + 1;
                $display("byte %h: received %h", din, dout);
            end
        end

        $display("errors = %0d of 256", errors);
      $display("tx = %0d, rx = %0d", t.CLKS_PER_BIT, r.CLKS_PER_BIT);
      $display("frame errors = %0d", ferr);   // before $finish
        $finish;
    end
endmodule