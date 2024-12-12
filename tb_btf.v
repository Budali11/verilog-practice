module tb_btf ();

reg               clk;
reg               rst_n;
reg signed [23:0] Xp_real;
reg signed [23:0] Xp_imag;
reg signed [23:0] Xq_real;
reg signed [23:0] Xq_imag;
reg signed [23:0] W_real;
reg signed [23:0] W_imag;

wire signed [23:0] Yp_real;
wire signed [23:0] Yp_imag;
wire signed [23:0] Yq_real;
wire signed [23:0] Yq_imag;

initial begin
  $dumpfile("tb_btf.vcd");
  $dumpvars(0, tb_btf);
  clk <= 1'b0;
  rst_n <= 1'b0;
  #50 rst_n <= 1'b1;
  #1_000_000 $finish;
end

always #10 clk <= ~clk;

always @(posedge clk) begin
  if (~rst_n) begin
    Xp_real <= 'b0;
    Xp_imag <= 'b0;
    Xq_real <= 'b0;
    Xq_imag <= 'b0;
    W_real  <= 'b0;
    W_imag  <= 'b0;
  end
  else begin
    Xp_real <= $random%65536;
    Xp_imag <= $random%65536;
    Xq_real <= $random%65536;
    Xq_imag <= $random%65536;
    W_real  <= $random%65536;
    W_imag  <= $random%65536;
  end
end

btf u_btf (
  .clk     (clk    ),
  .rst_n   (rst_n  ),
  .Xp_real (Xp_real),
  .Xp_imag (Xp_imag),
  .Xq_real (Xq_real),
  .Xq_imag (Xq_imag),
  .W_real  (W_real ),
  .W_imag  (W_imag ),
  .Yp_real (Yp_real),
  .Yp_imag (Yp_imag),
  .Yq_real (Yq_real),
  .Yq_imag (Yq_imag)
);

endmodule
