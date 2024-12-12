module comp_multi (
  input                    clk,
  input                    rst_n,
  input      signed [23:0] a_real, // 8Q16
  input      signed [23:0] a_imag,
  input      signed [23:0] b_real,
  input      signed [23:0] b_imag,
  output     signed [23:0] c_real,
  output     signed [23:0] c_imag,
  output reg               valid
);

reg [47:0] ar_br; // real   part of a multiply real   part of b
reg [47:0] ai_bi; // image  part of a multiply image  part of b
reg [47:0] ar_bi; // real   part of a multiply image  part of b
reg [47:0] ai_br; // image  part of a multiply real   part of b

reg signed [47:0] temp_real;
reg signed [47:0] temp_imag;

assign c_real = temp_real[39:16];
assign c_imag = temp_imag[39:16];

always @(posedge clk) begin
  if (~rst_n) begin
    ar_br <= 48'b0;
    ai_bi <= 48'b0;
    ar_bi <= 48'b0;
    ai_br <= 48'b0;
  end
  else begin
    ar_br <= a_real * b_real;
    ai_bi <= a_imag * b_imag;
    ar_bi <= a_real * b_imag;
    ai_br <= a_imag * b_real;
  end
end

always @(posedge clk) begin
  if (~rst_n) begin
    temp_real <= 'b0;
    temp_imag <= 'b0;
    valid <= 1'b0;
  end
  else begin
    temp_real <= ar_br - ai_bi;
    temp_imag <= ar_bi + ai_br;
    valid <= 1'b1;
  end
end

endmodule
