// 512 points FFT, data depth=24bit == 8Q16
module fft #(
  parameter N = 512
) ( 
  // the input arguments are 24bits numbers,
  // which means that we should instantiate a fifo 
  // to store the input, and get the outcome when 
  // elements in fifo reaches N
  input  wire                        clk,
  input  wire                        rst_n,
  input  wire                        in_valid,
  input  wire signed [0:23]          x_real,
  input  wire signed [0:23]          x_imag,
  input  wire signed [(N>>1)*24-1:0] W_real_flat,
  input  wire signed [(N>>1)*24-1:0] W_imag_flat,
  output wire signed [N*24-1:0]      y_real,
  output wire signed [N*24-1:0]      y_imag,
  output                             output_valid
);
parameter logN = $clog2(N);

// parameter N = 512;
// log2(N) == 9 total layers,
// each layer contains N/2 btf blocks,
// 
genvar i;
genvar j;
genvar k;

wire signed [0:23] W_real [(N>>1)-1:0];
wire signed [0:23] W_imag [(N>>1)-1:0];
generate
  for (i = 0; i < (N>>1); i = i + 1) begin : W_flat2array
    assign W_real[i] = W_real_flat[(i+1)*24-1:i*24];
    assign W_imag[i] = W_imag_flat[(i+1)*24-1:i*24];
  end
endgenerate

reg signed [0:23] x_fifo_real [N-1:0];
reg signed [0:23] x_fifo_imag [N-1:0];
reg fifo_valid;

// reg signed [0:23] W_real [(N>>1)-1:0];
// reg signed [0:23] W_imag [(N>>1)-1:0];

integer fifo_i;
always @(posedge clk) begin
  if (~rst_n || ~in_valid) begin
    for (fifo_i = 0; fifo_i < N; fifo_i = fifo_i + 1) begin
      x_fifo_real[fifo_i] <= 'b0;
      x_fifo_imag[fifo_i] <= 'b0;
    end
    fifo_valid <= 'b0;
  end
  else begin
    x_fifo_real[N-1] <= x_real;
    x_fifo_imag[N-1] <= x_imag;
    for (fifo_i = N-1; fifo_i >= 0; fifo_i = fifo_i - 1) begin
      x_fifo_real[fifo_i - 1] <= x_fifo_real[fifo_i];
      x_fifo_imag[fifo_i - 1] <= x_fifo_imag[fifo_i];
    end
    fifo_valid <= 1'b1;
  end
end

wire signed [0:23] y_out_real [N-1:0] [logN-1:0];
wire signed [0:23] y_out_imag [N-1:0] [logN-1:0];
wire signed [0:23] x_in_real  [N-1:0] [logN-1:0];
wire signed [0:23] x_in_imag  [N-1:0] [logN-1:0];

wire x_in_valid [logN-1:0];
wire [N-1:0] y_out_valid [logN-1:0];

assign x_in_valid[0] = fifo_valid;
assign output_valid = &{y_out_valid[logN-1]};

generate 
  for (i = 1; i < logN; i = i + 1) begin
    assign x_in_valid[i] = &{y_out_valid[i-1]};
  end
endgenerate

generate
  for (i = 0; i < logN-1; i = i + 1) begin
    for (j = 0; j < N; j = j + 1) begin
      assign x_in_real[j][i+1] = y_out_real[j][i];
      assign x_in_imag[j][i+1] = y_out_imag[j][i];
    end
  end
  for (i = 0; i < N; i = i + 1) begin
    assign x_in_real[i][0] = x_fifo_real[rvs(i)];
    assign x_in_imag[i][0] = x_fifo_imag[rvs(i)];
  end
  for (i = 0; i < logN; i = i + 1) begin : layer
    for (j = 0; j < (N >> (1 + i)); j = j + 1) begin : group
      for (k = 0; k < (1 << i); k = k + 1) begin : btf
        btf u_btf (
          .clk        (clk    ),
          .rst_n      (rst_n  ),
          .in_valid   (x_in_valid[i]),
          .Xp_real    (x_in_real[(j<<(1+i))+k][i]),
          .Xp_imag    (x_in_imag[(j<<(1+i))+k][i]),
          .Xq_real    (x_in_real[(j<<(1+i))+k+(1<<i)][i]),
          .Xq_imag    (x_in_imag[(j<<(1+i))+k+(1<<i)][i]),
          .W_real     (W_real[k*(N>>(1+i))]),
          .W_imag     (W_imag[k*(N>>(1+i))]),
          .Yp_real    (y_out_real[(j<<(1+i))+k][i]),
          .Yp_imag    (y_out_imag[(j<<(1+i))+k][i]),
          .Yq_real    (y_out_real[(j<<(1+i))+k+(1<<i)][i]),
          .Yq_imag    (y_out_imag[(j<<(1+i))+k+(1<<i)][i]),
          .out_valid  (y_out_valid[i][k+(1<<i)*j])
        );
      end
    end
  end

  for (i = 0; i < N; i = i + 1) begin
    assign y_real[(i+1)*24-1:i*24] = y_out_real[i][logN-1];
    assign y_imag[(i+1)*24-1:i*24] = y_out_imag[i][logN-1];
  end
endgenerate

// function integer rvs (
//   input [logN-1:0] addr_in
// );
//   integer i;
//   begin
//     for (i = 0; i < logN; i = i + 1) begin
//       rvs[i] = addr_in[$clog2(N) - i - 1];
//     end
//   end
// endfunction

function [logN-1:0] rvs (
  input [logN-1:0] addr_in
);
  integer i;
  begin
    rvs = 0;
    for (i = 0; i < logN; i = i + 1) begin
      rvs[i] = addr_in[logN - i - 1];
    end
  end
endfunction

endmodule
