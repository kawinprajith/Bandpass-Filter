
module fir (
    input clk,
    input signed [15:0] noisy_signal,
    output reg signed [15:0] filtered_signal
);

localparam NTAPS = 129;
localparam COEFF_WIDTH = 18;
localparam ACC_WIDTH = 42;

// Coefficient memory
reg signed [COEFF_WIDTH-1:0] coeff [0:NTAPS-1];

// Input delay line
reg signed [15:0] delayed_signal [0:NTAPS-1];

// Multiplication results
wire signed [33:0] prod [0:NTAPS-1];

// Accumulator
reg signed [ACC_WIDTH-1:0] sum;

integer i;

// Load FIR coefficients
initial begin
    $readmemh("fir_coeffs.mem", coeff);
end

// Generate multiplication results
genvar k;
generate
    for (k = 0; k < NTAPS; k = k + 1) begin : MULTIPLIERS
        assign prod[k] = delayed_signal[k] * coeff[k];
    end
endgenerate

// 129-tap delay line
always @(posedge clk)
begin
    delayed_signal[0] <= noisy_signal;

    for (i = 1; i < NTAPS; i = i + 1)
    begin
        delayed_signal[i] <= delayed_signal[i-1];
    end
end

// Accumulate all multiplication results
always @(*)
begin
    sum = 0;

    for (i = 0; i < NTAPS; i = i + 1)
    begin
        sum = sum +
              {{(ACC_WIDTH-34){prod[i][33]}}, prod[i]};
    end
end

// FIR output register
// Coefficients use Q1.17 scaling.
// Input and output use the same fractional scaling.
always @(posedge clk)
begin
    filtered_signal <= sum[32:17];
end

endmodule
