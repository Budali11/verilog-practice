`timescale 1ns/1ns
module tb_comp_multi ();

reg clk;
reg rst_n;
reg [15:0] a_real;
reg [15:0] a_imag;
reg [15:0] b_real;
reg [15:0] b_imag;

wire [15:0] c_real;
wire [15:0] c_imag;

initial begin
  $dumpfile("tb_comp_multi.vcd");
  $dumpvars(0, tb_comp_multi);
  clk <= 1'b0;
  rst_n <= 1'b0;
  #20 rst_n <= 1'b1;
  #1_000_000 $finish;
end

always #10 clk <= ~clk;

always @(posedge clk) begin
  a_real <= $random%256;
  a_imag <= $random%256;
  b_real <= $random%256;
  b_imag <= $random%256;
end

comp_multi u_comp_multi(
  .clk    (clk),
  .rst_n  (rst_n),
  .a_real (a_real),
  .a_imag (a_imag),
  .b_real (b_real),
  .b_imag (b_imag),
  .c_real (c_real),
  .c_imag (c_imag)
);

endmodule
