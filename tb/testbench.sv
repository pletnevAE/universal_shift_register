//=====================================================================================
//		Universla Shift Register Testbench Module
//
//		The module is used to test the Universla Shift Register.
//		The test was conducted in ModelSim 10.6d.
//		To verify the correct operation of the Universla Shift Register module, it's necessary to display signal waveforms.
//		The console displays messages about the start of tests and errors;
//		Finally, a success/failure message is displayed, along with the number of errors, if any.
//
//=====================================================================================

`timescale 1 ns / 1 ps

//=====================================================================================
// Interface for universal_shift_register
//=====================================================================================
interface usr_if
#(
	parameter WIDTH = 8
)
(
	input logic clk
);
	logic rst_n;
	logic dir;
	logic en;
	logic load;
	logic s_in_l;
	logic s_in_r;
	logic [WIDTH - 1:0] data_in;
	logic [WIDTH - 1:0] data_out;
	logic s_out_l;
	logic s_out_r;
endinterface

//=====================================================================================
// Testbench Module
//=====================================================================================
module testbench;

//=====================================================================================
// Testbench parameters
//=====================================================================================
parameter CLK_PERIOD = 20;
parameter RESET_CYCLES = 10;
parameter RAND_CYCLES = 100;
parameter WIDTH = 8;

logic clk;

int error_count = 0;
logic [WIDTH - 1:0] ref_reg = '0;
logic rand_dir;
logic rand_en;
logic rand_load;
logic rand_s_in_l;
logic rand_s_in_r;
logic [WIDTH - 1:0] rand_data_in;

//=====================================================================================
// Interface Instantiation
//=====================================================================================
usr_if #(.WIDTH(WIDTH)) io (clk);

//=====================================================================================
// Universal Shift Register Instantiation
//=====================================================================================
universal_shift_register #(.WIDTH(WIDTH)) dut
(
	.clk(clk),
	.rst_n(io.rst_n),
	.dir(io.dir),
	.en(io.en),
	.load(io.load),
	.s_in_l(io.s_in_l),
	.s_in_r(io.s_in_r),
	.data_in(io.data_in),
	.data_out(io.data_out),
	.s_out_l(io.s_out_l),
	.s_out_r(io.s_out_r)
);

//=====================================================================================
// Clock signal generation
//=====================================================================================
initial begin
	clk = 0;
	forever clk = #(CLK_PERIOD/2) ~clk;
end

//=====================================================================================
// Test 1: Parallel Load
//=====================================================================================
task automatic parallel_load ();
	@(posedge clk);
	io.load = 1'b1;
	io.data_in = rand_data_in;
	
	@(posedge clk);
	ref_reg = rand_data_in;
	check_outputs("Parallel load 'hA5");
	
	io.load = 1'b0;
	@(posedge clk);
	check_outputs("Hold mode after load");
endtask

//=====================================================================================
// Test 2: Shift Left
//=====================================================================================
task automatic shift_left ();
	io.en = 1'b1;
	io.dir = 1'b0;
	io.s_in_l = 1'b1;
	
	repeat (WIDTH) begin
		@(posedge clk);
		ref_reg = {ref_reg[WIDTH - 2:0], io.s_in_l};
		check_outputs("Shift Left, s_in_l = 1");
	end
	
	io.s_in_l = 1'b0;
	
	repeat (WIDTH) begin
		@(posedge clk);
		ref_reg = {ref_reg[WIDTH - 2:0], io.s_in_l};
		check_outputs("Shift Left, s_in_l = 0");
	end
	
	io.en = 1'b0;
endtask

//=====================================================================================
// Test 3: Shift Right
//=====================================================================================
task automatic shift_right ();
	rand_data_in = $urandom();
	io.load = 1'b1;
	io.data_in = rand_data_in;
	@(posedge clk);
	ref_reg = rand_data_in;
	check_outputs("Load before shift right");
	
	io.load = 1'b0;
	io.en = 1'b1;
	io.dir = 1'b1;
	io.s_in_r = 1'b1;
	
	repeat (WIDTH) begin
		@(posedge clk);
		ref_reg = {io.s_in_r, ref_reg[WIDTH - 1:1]};
		check_outputs("Shift Right, s_in_l = 1");
	end
	
	io.s_in_r = 1'b0;
	
	repeat (WIDTH) begin
		@(posedge clk);
		ref_reg = {io.s_in_r, ref_reg[WIDTH - 1:1]};
		check_outputs("Shift Right, s_in_l = 0");
	end
	
	io.en = 1'b0;
endtask

//=====================================================================================
// Test 4: Priority Check
//=====================================================================================
task automatic priority_check ();
	rand_data_in = $urandom();
	io.load = 1'b1;
	io.data_in = rand_data_in;
	io.en = 1'b1;
	io.dir = 1'b0;
	io.s_in_l = 1'b1;
	
	@(posedge clk);
	ref_reg = rand_data_in;
	check_outputs("Priority check: load = 1 overrides en = 1");
endtask

//=====================================================================================
// Test 5: Random Stimulus
//=====================================================================================
task automatic random_stimulus ();
	repeat (RAND_CYCLES) begin
		rand_dir = $urandom_range(0, 1);
		rand_en = $urandom_range(0, 1);
		rand_load = $urandom_range(0, 1);
		rand_s_in_l = $urandom_range(0, 1);
		rand_s_in_r = $urandom_range(0, 1);
		rand_data_in = $urandom();
		
		io.dir = rand_dir;
		io.en = rand_en;
		io.load = rand_load;
		io.s_in_l = rand_s_in_l;
		io.s_in_r = rand_s_in_r;
		io.data_in = rand_data_in;
		
		@(posedge clk);
		if (rand_load) begin
			ref_reg = rand_data_in;
		end
		else if (rand_en) begin
			if (!rand_dir) begin
				ref_reg = {ref_reg[WIDTH - 2:0], rand_s_in_l};
			end
			else begin
				ref_reg = {rand_s_in_r, ref_reg[WIDTH - 1:1]};
			end
		end
		
		check_outputs("Random Stimulus Check");
	end
endtask

//=====================================================================================
// Checker task
//=====================================================================================
task automatic check_outputs(string test_step);
	#1;
	if (io.data_out != ref_reg) begin
		$error("%s: data_out - %h, expected - %h", test_step, io.data_out, ref_reg);
		error_count++;
	end
	if (io.s_out_l != ref_reg[WIDTH - 1]) begin
		$error("%s: s_out_l - %b, expected - %b", test_step, io.s_out_l, ref_reg[WIDTH - 1]);
	end
	if (io.s_out_r != ref_reg[0]) begin
		$error("%s: s_out_r - %b, expected - %b", test_step, io.s_out_r, ref_reg[0]);
	end
endtask

//=====================================================================================
// Main stimulus generator
//=====================================================================================
initial begin	
	$display("\n\nSTARTING TESTBENCH FOR universal_shift_register (WIDTH = %0d)", WIDTH);

// Starting value of signals		
	io.rst_n = 1'b0;
	io.dir = 1'b0;
	io.en = 1'b0;
	io.load = 1'b0;
	io.s_in_l = 1'b0;
	io.s_in_r = 1'b0;
	io.data_in = 1'b0;
	ref_reg = '0;
	
	rand_data_in = $urandom();
	
// Removing the reset	
	repeat (RESET_CYCLES) begin
		@(posedge clk);
	end
	io.rst_n = 1'b1;
	
// Test 1: Parallel Load
	$display("[%0t] TEST 1: Parallel Load", $time);
	parallel_load();
	
// Test 2: Shift Left
	$display("[%0t] TEST 2: Shift Left", $time);
	shift_left();
	
// Test 3: Shift Right
	$display("[%0t] TEST 3: Shift Right", $time);
	shift_right();
	
// Test 4: Priority Check
	$display("[%0t] TEST 4: Priority Check", $time);
	priority_check();
	
// Test 5: Random Stimulus
	$display("[%0t] TEST 5: Random Stimulus (CYCLES = %0d)", $time, RAND_CYCLES);
	random_stimulus();
	
	io.dir = 1'b0;
	io.en = 1'b0;
	io.load = 1'b0;
	io.s_in_l = 1'b0;
	io.s_in_r = 1'b0;
	io.data_in = 1'b0;
	@(posedge clk);
	
	if (error_count == 0) begin
		$display("[PASS] UNIVERSAL SHIFT REGISTER MODULE TESTS PASSED!");
	end
	else begin
		$display("[FAIL] TESTS FAILED! %0d errors detected!", error_count);
	end
	$stop;
end

endmodule