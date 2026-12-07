//==============================================================================
// File Name    : tem_avg.v
// Block Name   : tem_avg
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
// Created On   : 23-Jul-2026
//==============================================================================
// Revision History
//------------------------------------------------------------------------------
// Version | Date        | Author     | Description
//------------------------------------------------------------------------------
// 1.0     | 23-Jul-2026 | INIYAVAN | Initial implementation
//==============================================================================

module temp_avg (
	input 			i_sclk_in,
	input 			i_rst,
	input 		[23:0]	i_adc_data_ch,
	input 			i_adc_data_rdy,
	input			i_agc_en,

	output reg	[23:0]	o_vrms_ch,
	output reg		o_vrms_valid_ch
);

reg [9:0]  sam_cnt;
reg [33:0] accum;
reg [23:0] com_2;

wire [23:0] v_avg 		= (accum + com_2) >> 10;
wire [23:0] scaled_v_avg	= (v_avg * 11) / 10;
wire        sam_cnt_max		= (sam_cnt == 10'd1023);

	always @(posedge i_sclk_in or posedge i_rst)
	begin
		if(i_rst)
		begin
			com_2		<= 24'd0;

		end
		else if (!i_agc_en && i_adc_data_rdy)
		begin
			if(i_adc_data_ch[23] == 1'b1)
				com_2 	<= (~i_adc_data_ch) + 1'b1;
			else
				com_2 	<= i_adc_data_ch;
		end
	end

	always @(posedge i_sclk_in or posedge i_rst)
	begin
		if (i_rst)
		begin
			accum		<= 34'b0;
			sam_cnt 	<= 10'b0;
			o_vrms_ch 	<= 24'b0;
			o_vrms_valid_ch <= 1'b0 ;
		end
		else if (i_adc_data_rdy)
		begin
			if (sam_cnt_max)
			begin
				 o_vrms_ch	<= scaled_v_avg;
				 o_vrms_valid_ch<= 1'b1;
				 accum		<= 34'd0;
				 sam_cnt	<= 10'd0;
			end
			else
			begin
				accum		<= accum + com_2;
				sam_cnt		<= sam_cnt + 1'b1;
				o_vrms_valid_ch <= 1'b0;
			end
		end
		else
			o_vrms_valid_ch		<= 1'b0;
	end

endmodule

