module uart_tx #(
    parameter CLKS_PER_BIT = 868      // 100 MHz / 115200
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [7:0] data,
    output reg        tx,
    output reg        busy
);
    localparam IDLE = 0, START = 1, DATA = 2, STOP = 3;

    reg [1:0] state;
    reg [9:0] clk_cnt;   // counts clocks in one bit
    reg [2:0] bit_idx;   // counts data bits, 0 to 7
    reg [7:0] shreg;     // copy of data

    always @(posedge clk) begin
        if (rst) begin
            // TODO 1: reset values (what is tx when idle?)
          tx=1;
          busy=0;
          clk_cnt<=0;
          state=IDLE;
        end else begin
            case (state)
              IDLE:  begin
                clk_cnt=0;
                bit_idx<=0;
                busy<=0;
                if( start)
                begin
                  shreg<=data;
                  busy<=1;
                  state=START;       
                  
                end          
                     end
              START: 
                 begin /* TODO 3 */
                 tx<=0;
                   if(clk_cnt==CLKS_PER_BIT-1)begin
                    state<=DATA;
                    clk_cnt<=0;
                   end
                   else clk_cnt<=clk_cnt+1;
                 end
              DATA:  
                 begin /* TODO 4 */
                   tx<=shreg[bit_idx];
                   if(clk_cnt==CLKS_PER_BIT-1 && bit_idx<7)begin
                    
                    bit_idx<=bit_idx+1;
                    clk_cnt<=0;
                   end
                   else if(clk_cnt==CLKS_PER_BIT-1 && bit_idx==7)begin bit_idx<=0;clk_cnt<=0;state<=STOP; end
                   else clk_cnt<=clk_cnt+1;
                   
                 end
              STOP:begin  
                 tx<=1;
              if(clk_cnt==CLKS_PER_BIT - 1) begin
                     state<=IDLE;
                    clk_cnt<=0;
                   end
                   else clk_cnt<=clk_cnt+1;
              end            endcase
        end
    end
endmodule