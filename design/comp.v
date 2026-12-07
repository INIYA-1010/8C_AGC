//==============================================================================
// File Name    : comp.v
// Block Name   : comp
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

module comp (
	input i_sclk,
	input i_rst,
	input [23:0]i_ref_value,
	input [23:0]i_vrms_value,
	input i_vrms_valid,
	input i_agc_en,

	output reg [23:0]o_vrms_comp_out,
	output reg o_vrms_comp_valid,
	output reg o_vrms_comp
	);

	always @(posedge i_sclk or posedge i_rst)
	begin
		if(i_rst)
		begin
			o_vrms_comp	  <= 1'd0;
			o_vrms_comp_valid <= 1'b0;
			o_vrms_comp_out   <= 24'd0;
		end
		else
		begin
		if (!i_agc_en && i_vrms_valid)
		begin
			o_vrms_comp_valid <= 1'b1;
			o_vrms_comp_out   <= i_ref_value - i_vrms_value;

			if(i_vrms_value > i_ref_value)
				o_vrms_comp <= 1'b1;
			else
				o_vrms_comp <= 1'b0;
		end
		else
		begin
			o_vrms_comp_valid <= 1'b0;
			o_vrms_comp_out   <= 24'd0;
			o_vrms_comp       <= 1'b0;
			end
		end
	end
endmodule

