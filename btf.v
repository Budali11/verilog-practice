module btf (
  input  wire               clk,
  input  wire               rst_n,
  input  wire               in_valid,
  input  wire signed [23:0] Xp_real,
  input  wire signed [23:0] Xp_imag,
  input  wire signed [23:0] Xq_real,
  input  wire signed [23:0] Xq_imag,
  input  wire signed [23:0] W_real,
  input  wire signed [23:0] W_imag,
  output reg  signed [23:0] Yp_real,
  output reg  signed [23:0] Yp_imag,
  output reg  signed [23:0] Yq_real,
  output reg  signed [23:0] Yq_imag,
  output reg                out_valid
);

wire signed [23:0] Xq_mul_W_real;
wire signed [23:0] Xq_mul_W_imag;

reg signed [23:0] Xp_real_;
reg signed [23:0] Xp_imag_;

wire Xq_mul_W_valid;

comp_multi Xq_mul_W (
  .clk    (~clk           ),
  .rst_n  (rst_n          ),
  .a_real (Xq_real        ),
  .a_imag (Xq_imag        ),
  .b_real (W_real         ),
  .b_imag (W_imag         ),
  .c_real (Xq_mul_W_real  ),
  .c_imag (Xq_mul_W_imag  ),
  .valid  (Xq_mul_W_valid )
);

always @(posedge clk) begin
  if (~rst_n || ~in_valid) begin
    Xp_real_ <= 'b0;
    Xp_imag_ <= 'b0;
  end
  else begin
    Xp_real_ <= Xp_real;
    Xp_imag_ <= Xp_imag;
  end
end

always @(posedge clk) begin
  if (~rst_n || ~Xq_mul_W_valid) begin
    Yp_real <= 'b0;
    Yp_imag <= 'b0;
    Yq_real <= 'b0;
    Yq_imag <= 'b0;
    out_valid <= 'b0;
  end
  else begin
    Yp_real <= Xp_real_ + Xq_mul_W_real;
    Yp_imag <= Xp_imag_ + Xq_mul_W_imag;
    Yq_real <= Xp_real_ - Xq_mul_W_real;
    Yq_imag <= Xp_imag_ - Xq_mul_W_imag;
    out_valid <= 1'b1;
  end
end

endmodule
