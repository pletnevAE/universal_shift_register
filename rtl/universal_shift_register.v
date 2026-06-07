//=====================================================================================
//			Universal Shift Register Module
//
//			Parameters:
//				WIDTH - input and output data width
//
//			Control Signals:
//				clk - clock signal
//				rst_n – reset (Active-Low)
//				en - shift enable signal
//				dir - shift direction signal
//				load - parallel input data register load signal
//
//			Data:
//				s_in_l - serial input for left shift
//				s_in_r - serial input for right shift
//				data_in - parallel input
//				data_out - parallel output
//				s_out_l - serial output, MSB
//				s_out_r - serial output, LSB
//=====================================================================================

module universal_shift_register
#(
	parameter WIDTH = 8
)
(
	input clk, // Clock
	input rst_n, // Reset
	input dir, // Direction
	input en, // Enable
	input load, // Data load
	input s_in_l, // Serial input, left shift
	input s_in_r, // Serial input, right shift
	input [WIDTH - 1:0] data_in, // Parallel input
	output [WIDTH - 1:0] data_out, // Parallel output
	output s_out_l, // MSB
	output s_out_r // LSB
);

reg [WIDTH - 1:0] shift_reg; // Shift Register

//=====================================================================================
// Shift Data
//=====================================================================================
always @ (posedge clk, negedge rst_n) begin
	if (!rst_n) begin
		shift_reg <= {WIDTH{1'b0}};
	end
	else begin
		if (load) begin
			shift_reg <= data_in;
		end
		else if (en) begin
			if (!dir) begin
				shift_reg <= {shift_reg[WIDTH - 2:0], s_in_l};
			end
			else begin
				shift_reg <= {s_in_r, shift_reg[WIDTH - 1:1]}; 
			end
		end
	end
end

//=====================================================================================
// Output Signals
//=====================================================================================
assign data_out = shift_reg;
assign s_out_l = shift_reg[WIDTH - 1];
assign s_out_r = shift_reg[0];

endmodule