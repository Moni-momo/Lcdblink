module lcdblink( 
input clk,
input rst,

output reg rs,
output reg rw,
output reg e,
output reg[7:0]data,
output blon
);
assign blon=1'b1;

reg [7:0] cnt = 0;
reg[31:0] counter=0;
reg done;
reg [7:0]mem[0:6];

initial begin
mem[0]="M";
mem[1]="U";
mem[2]="R";
mem[3]="U";
mem[4]="G";
mem[5]="A";
mem[6]="A";
end

always@(posedge clk or negedge rst)begin
if(!rst)
counter<=0;
else if(counter==32'd75000)begin
counter<=0;
done<=1;
end
else begin
done<=0;
counter<=counter+1;
end
end
reg[3:0]state=0;
reg[3:0]addr=0;

always@(posedge clk or negedge rst)begin
if(!rst)begin
rs <=0;
rw <=0;
e <=0;
data <=0;
state <=0;
addr <=0; 
end
else if(done) begin
          case(state)
   // function set        
                0: begin
                    rs <= 0;
                    rw <= 0;
                    e <= 1;
                    data <= 8'h38;
                   
                    state <= 1;
                end
                1: begin
                    e<= 0;
                    
                    state <= 2;
                end
//display ON
					 2: begin
							rs <= 0;
							rw <=0;
							e <= 1;
							data <= 8'h0c;
							
							state <= 3;
						end
					3: begin
						e <= 0;
						
						state <= 4;
					  end
//clear display					 
					4:begin
					
					    rs <=0;
					    rw <=0;
					    e <=1;
					    data <=8'h01;
					 
					    state <=5;
					 end
					 5:begin
					     e <=0;
					 
					      state <=6;
					   end
//DDRAM address
					 6:begin
					     rs <=0;
					     rw <=0;
					     e <=1;
					     data <=8'h80;
					 
					     state <=7;
					 end
					 7:begin
					 e<=0;
					 state<=8;
					 end
					 8:begin
					 rs<=1;
					 rw<=0;
					 e<=1;
					 data<=mem[addr];
					 state<=9;
					 end
					 9:begin
					 e<=0;
					 if(addr==6)begin
					 addr<=0;
					 state<=10;
					 end
					 else begin
					 addr<=addr+1;
					 state<=8;
					 end
					 end
//blink
//display off
					 10:begin
					 rs<=0;
					 rw<=0;
					 e<=1;
					 data<=8'h08;
					 state<=11;
					 end
					 11:begin
					 e<=0;
					 if(cnt === 250) begin
						cnt <= 0;
						state<=12;
					end
					else cnt <= cnt + 1;
					 end
//display on
               12:begin
					rs<=0;
					 rw<=0;
					 e<=1;
					 data<=8'h0c;
					 state<=13;
					 end
					 13:begin
					 e<=0;
					 if(cnt === 250) begin
						cnt <= 0;
						state<=10;
					end
					else cnt <= cnt + 1;
					 
					 end
					 endcase
					 end
					 end
					 endmodule
					 