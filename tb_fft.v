`timescale 1ns/1ns
module tb_fft ();

reg                clk;
reg                rst_n;
reg                in_valid;
reg  signed [0:23] x_real;
reg  signed [0:23] x_imag;

wire signed [512*24-1:0] y_real;
wire signed [512*24-1:0] y_imag;

reg signed [0:23] W_real [255:0];
reg signed [0:23] W_imag [255:0];

wire signed [256*24-1:0] W_real_flat;
wire signed [256*24-1:0] W_imag_flat;

genvar i;
generate
  for (i = 0; i < 256; i = i + 1) begin
    assign W_real_flat[(i+1)*24-1:i*24] = W_real[i];
    assign W_imag_flat[(i+1)*24-1:i*24] = W_imag[i];
  end
endgenerate

initial begin
  $dumpfile("tb_fft.vcd");
  $dumpvars(0, tb_fft);
  $readmemh("mem_W_real.txt", W_real);
  $readmemh("mem_W_imag.txt", W_imag);

  clk <= 1'b0;
  rst_n <= 1'b0;
  #35 rst_n <= 1'b1;
  #100_000 $finish;
end

always #10 clk <= ~clk;

always @(negedge clk) begin
  if (~rst_n) begin
    x_real <= 'b0;
    x_imag <= 'b0;
    in_valid <= 'b0;
  end
  else begin
    x_real <= $random%65536;
    x_imag <= $random%65536;
    in_valid <= 'b1;
  end
end

fft #(512) u_fft (
  .clk           (clk          ),
  .rst_n         (rst_n        ),
  .in_valid      (in_valid     ),
  .x_real        (x_real       ),
  .x_imag        (x_imag       ),
  .W_real_flat   (W_real_flat  ),
  .W_imag_flat   (W_imag_flat  ),
  .y_real        (y_real       ),
  .y_imag        (y_imag       ),
  .output_valid  (valid        )
);

endmodule
