module uart_rx #(
    parameter CLKS_PER_BIT = 868
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output reg  [7:0] data,
    output reg        valid,
    output reg        frame_err// 1 for one clock when a byte is ready
);
    localparam IDLE = 0, START = 1, DATA = 2, STOP = 3;

    reg [1:0] state;
    reg [9:0] clk_cnt;
    reg [2:0] bit_idx;
    reg       rx1, rx2;         // synchronizer

    always @(posedge clk) begin
        rx1 <= rx;
        rx2 <= rx1;             // use rx2 in the FSM

        if (rst) begin
            state   <= IDLE;
            valid   <= 0;
          	frame_err<=0;
            clk_cnt <= 0;
            bit_idx <= 0;
        end else begin
            valid <= 0;
          	frame_err<=0;
            case (state)
                IDLE:  
                  begin
                    /* TODO 1: which value of rx2 starts a byte? */ 
                    clk_cnt<=0;
                    bit_idx<=0;
                    if(!rx2)
                      state<=START;                      
                  end
                START: 
                  begin 
                    /* TODO 2 */
                    if(clk_cnt==(CLKS_PER_BIT-1)/2)begin
                       clk_cnt<=0;
                       if(!rx2)
                         state<=DATA;
                      else state<=IDLE;end
                    else
                      clk_cnt<=clk_cnt+1;
                       
                  end
                DATA:  
                       begin 
                         /* TODO 3 */ 
                         if(clk_cnt==CLKS_PER_BIT-1)
                           begin
                             clk_cnt<=0;
                             data[bit_idx]<=rx2;
                             bit_idx<=bit_idx+1;
                             if (bit_idx==7)
                               state<=STOP;
                           end  
                         else
                           clk_cnt<=clk_cnt+1;
                       end
                STOP:  
                  begin 
                    /* TODO 4 */ 
                    if(clk_cnt==CLKS_PER_BIT-1)
                           begin
                             if(rx2)
                               valid<=1;
                             else
                               frame_err<=1;
                               state<=IDLE;	
                             clk_cnt<=0;
                             bit_idx<=0;
                           end  
                         else
                           clk_cnt<=clk_cnt+1;
                  end
            endcase
        end
    end
endmodule
