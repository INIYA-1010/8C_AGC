//==============================================================================
// File Name    : tb_comp.v
// Block Name   : tb_comp
// Project      : AGC
// Project Root : /home/nova/Projects/AGC
// Language     : Verilog HDL
//==============================================================================
//
// Description  :
//
//
// Dependencies :
//   None
//
// Author       : INIYAVAN
// Created On   : 24-Jul-2026
//==============================================================================
// Revision History
//------------------------------------------------------------------------------
// Version | Date        | Author     | Description
//------------------------------------------------------------------------------
// 1.0     | 24-Jul-2026 | INIYAVAN | Initial implementation
//==============================================================================

`timescale 1ns/1ps
module comp_tb;
	reg			sclk		  ;
	reg			rst		  ;
	reg 	[23:0] 		i_ref_value	  ;
	reg 	[23:0] 		i_vrms_value	  ;
	reg 			i_vrms_valid	  ;
	reg 			i_agc_en	  ;

	wire 	[23:0] 		o_vrms_comp_out	  ;
	wire 			o_vrms_comp_valid ;
	wire 			o_vrms_comp	  ;

	integer 		error_cnt	  ;
	integer 		pass_cnt	  ;
	integer 		test_num	  ;

	reg 	[23:0] 		exp_out		  ;
	reg 			exp_comp	  ;
	reg 			cap_valid	  ;
	reg 	[23:0] 		cap_out		  ;
	reg 			cap_comp	  ;

	parameter CLK_PERIOD = 10;

comp dut (
	.sclk			(sclk              ),
	.rst			(rst               ),
	.i_ref_value		(i_ref_value       ),
	.i_vrms_value		(i_vrms_value      ),
	.i_vrms_valid		(i_vrms_valid      ),
	.i_agc_en		(i_agc_en          ),
	.o_vrms_comp_out	(o_vrms_comp_out   ),
	.o_vrms_comp_valid	(o_vrms_comp_valid ),
	.o_vrms_comp		(o_vrms_comp       )
	);

	initial sclk = 0;
	always #(CLK_PERIOD/2) sclk = ~sclk;
	task do_reset;
	begin
		rst 		= 1;
		i_ref_value 	= 0;
		i_vrms_value 	= 0;
		i_vrms_valid 	= 0;
		i_agc_en 	= 0;
		#(CLK_PERIOD*4);
		rst 		= 0;
		#(CLK_PERIOD);
	end
	endtask

	task send_compare(input [23:0] ref_val, input [23:0] vrms_val);
	begin
		i_ref_value 	= ref_val;
		i_vrms_value 	= vrms_val;
		i_vrms_valid 	= 1;
		i_agc_en 	= 0;
		exp_out 	= ref_val - vrms_val;
		if (vrms_val > ref_val)
			exp_comp = 1'b1;
		else if (vrms_val < ref_val)
			exp_comp = 1'b0;
		else
			exp_comp = exp_comp;
		#(CLK_PERIOD);
		cap_valid 	= o_vrms_comp_valid;
		cap_out 	= o_vrms_comp_out;
		cap_comp 	= o_vrms_comp;
		i_vrms_valid 	= 0;
		#(CLK_PERIOD);
	end
	endtask

	task check_compare(input [127:0] test_name);
	begin
		$display("--------------------------------------------------------------");
		$display("TEST %0d : %s", test_num, test_name);
		$display("  inputs   : ref=%0h vrms=%0h", i_ref_value, i_vrms_value);
		$display("  captured : valid=%0b comp_out=%0h comp=%0b", cap_valid, cap_out, cap_comp);
		$display("  expected : valid=1 comp_out=%0h comp=%0b", exp_out, exp_comp);
		if (cap_valid !== 1)
		begin
			error_cnt = error_cnt + 1;
			$display("  RESULT   : FAIL (valid pulse not seen)");
		end
		else if (cap_out !== exp_out)
		begin
			error_cnt = error_cnt + 1;
			$display("  RESULT   : FAIL (comp_out mismatch)");
		end
		else if (cap_comp !== exp_comp)
		begin
			error_cnt = error_cnt + 1;
			$display("  RESULT   : FAIL (comp flag mismatch)");
		end
		else
		begin
			pass_cnt = pass_cnt + 1;
			$display("  RESULT   : PASS");
		end
		test_num = test_num + 1;
	end
	endtask

	initial
	begin
		$dumpfile("comp_tb.vcd");
		$dumpvars(0, comp_tb);
	end

	initial
	begin
		error_cnt = 0;
		pass_cnt = 0;
		test_num = 1;
		exp_comp = 0;
		$display("================================================================");
		$display(" COMPARATOR BLOCK - DESIGN VERIFICATION TESTBENCH");
		$display("================================================================");
		do_reset;
		$display("--------------------------------------------------------------");
		$display("TEST %0d : reset behaviour", test_num);
		if (o_vrms_comp_out !== 0 || o_vrms_comp_valid !== 0 || o_vrms_comp !== 0)
		begin
			error_cnt = error_cnt + 1;
			$display("  RESULT   : FAIL (outputs not cleared)");
		end
		else
		begin
			pass_cnt = pass_cnt + 1;
			$display("  RESULT   : PASS");
		end
		test_num = test_num + 1;
		send_compare(24'h001000, 24'h000800);
		check_compare("vrms less than ref");
		send_compare(24'h000800, 24'h001000);
		check_compare("vrms greater than ref");
		send_compare(24'h000800, 24'h000800);
		check_compare("vrms equal to ref (comp holds previous value by design)");
		send_compare(24'h7FFFFF, 24'h000000);
		check_compare("max ref, zero vrms");
		send_compare(24'h000000, 24'h7FFFFF);
		check_compare("zero ref, max vrms");
		$display("--------------------------------------------------------------");
		$display("TEST %0d : manual mode gating (i_agc_en = 1)", test_num);
		i_agc_en = 1;
		i_ref_value = 24'h001000;
		i_vrms_value = 24'h000500;
		i_vrms_valid = 1;
		#(CLK_PERIOD);
		$display("  captured : valid=%0b comp=%0b (comp flag holds last value by design)", o_vrms_comp_valid, o_vrms_comp);
		if (o_vrms_comp_valid === 1)
		begin
			error_cnt = error_cnt + 1;
			$display("  RESULT   : FAIL (comparator active in manual mode)");
		end
		else
		begin
			pass_cnt = pass_cnt + 1;
			$display("  RESULT   : PASS (comparator gated off)");
		end
		test_num = test_num + 1;
		i_agc_en = 0;
		i_vrms_valid = 0;
		#(CLK_PERIOD);
		$display("================================================================");
		$display(" SUMMARY : %0d PASSED, %0d FAILED", pass_cnt, error_cnt);
		$display("================================================================");
		$finish;
	end
endmodule
