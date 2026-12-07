//==============================================================================
// File Name    : top_agc_8ch.v
// Block Name   : top_agc_8ch
// Project      : 8C_AGC
// Project Root : /home/nova/Projects/8C_AGC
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
// Created On   : 06-Aug-2026
//==============================================================================
// Revision History
//------------------------------------------------------------------------------
// Version | Date        | Author     | Description
//------------------------------------------------------------------------------
// 1.0     | 06-Aug-2026 | INIYAVAN | Initial implementation
//==============================================================================

module top_agc_8ch (
	input               	rst,
	input               	clk_in,

	// ADC Data Inputs
	input 	[23:0]        	adc_data_ch1,
	input 	[23:0]        	adc_data_ch2,
	input 	[23:0]        	adc_data_ch3,
	input 	[23:0]        	adc_data_ch4,
	input 	[23:0]        	adc_data_ch5,
	input 	[23:0]        	adc_data_ch6,
	input 	[23:0]        	adc_data_ch7,
	input 	[23:0]        	adc_data_ch8,

	// Data Ready
	input               	adc_hp_data_rdy,
	input			adc_am_data_rdy,

	// Mode Control
	input               	agc_en,
	input               	mgc_en,

	// Manual Gain Control
	input 	[7:0]         	mgc_ctrl_word_ch1,
	input 	[7:0]         	mgc_ctrl_word_ch2,
	input 	[7:0]         	mgc_ctrl_word_ch3,
	input 	[7:0]         	mgc_ctrl_word_ch4,
	input 	[7:0]         	mgc_ctrl_word_ch5,
	input 	[7:0]         	mgc_ctrl_word_ch6,
	input 	[7:0]         	mgc_ctrl_word_ch7,
	input 	[7:0]         	mgc_ctrl_word_ch8,

	// Reference Values
	input 	[23:0]        	ref_value_ch1,
	input 	[23:0]        	ref_value_ch2,
	input 	[23:0]        	ref_value_ch3,
	input 	[23:0]        	ref_value_ch4,
	input 	[23:0]        	ref_value_ch5,
	input 	[23:0]        	ref_value_ch6,
	input 	[23:0]        	ref_value_ch7,
	input 	[23:0]        	ref_value_ch8,

	// AGC Outputs
	output 	[7:0]        	agc_value_ch1,
	output 	[7:0]        	agc_value_ch2,
	output 	[7:0]        	agc_value_ch3,
	output 	[7:0]        	agc_value_ch4,
	output 	[7:0]        	agc_value_ch5,
	output 	[7:0]        	agc_value_ch6,
	output 	[7:0]        	agc_value_ch7,
	output 	[7:0]        	agc_value_ch8

	);

	// Internal Signals - Channel 1
	wire 	[23:0] 		o_vrms_ch1;
	wire 	       		o_vrms_valid_ch1;
	wire 	[23:0] 		o_vrms_comp_out_ch1;
	wire 	       		o_vrms_comp_ch1;
	wire 	       		o_vrms_comp_valid_ch1;
	wire 	[23:0] 		o_ei_dec_value_ch1;
	wire 	       		o_ei_dec_valid_ch1;
	wire 	       		o_lut_reg_valid_ch1;

	// Internal Signals - Channel 2
	wire 	[23:0] 		o_vrms_ch2;
	wire 	       		o_vrms_valid_ch2;
	wire 	[23:0] 		o_vrms_comp_out_ch2;
	wire 	       		o_vrms_comp_ch2;
	wire 	       		o_vrms_comp_valid_ch2;
	wire 	[23:0] 		o_ei_dec_value_ch2;
	wire 	       		o_ei_dec_valid_ch2;
	wire 	       		o_lut_reg_valid_ch2;

	// Internal Signals - Channel 3
	wire 	[23:0] 		o_vrms_ch3;
	wire 	       		o_vrms_valid_ch3;
	wire 	[23:0] 		o_vrms_comp_out_ch3;
	wire 	       		o_vrms_comp_ch3;
	wire 	       		o_vrms_comp_valid_ch3;
	wire 	[23:0] 		o_ei_dec_value_ch3;
	wire 	       		o_ei_dec_valid_ch3;
	wire 	       		o_lut_reg_valid_ch3;

	// Internal Signals - Channel 4
	wire 	[23:0] 		o_vrms_ch4;
	wire 	       		o_vrms_valid_ch4;
	wire 	[23:0] 		o_vrms_comp_out_ch4;
	wire 	       		o_vrms_comp_ch4;
	wire 	       		o_vrms_comp_valid_ch4;
	wire 	[23:0] 		o_ei_dec_value_ch4;
	wire 	       		o_ei_dec_valid_ch4;
	wire 	       		o_lut_reg_valid_ch4;

	// Internal Signals - Channel 5
	wire 	[23:0] 		o_vrms_ch5;
	wire 	       		o_vrms_valid_ch5;
	wire 	[23:0] 		o_vrms_comp_out_ch5;
	wire 	       		o_vrms_comp_ch5;
	wire 	       		o_vrms_comp_valid_ch5;
	wire 	[23:0] 		o_ei_dec_value_ch5;
	wire 	       		o_ei_dec_valid_ch5;
	wire 	       		o_lut_reg_valid_ch5;

	// Internal Signals - Channel 6
	wire 	[23:0] 		o_vrms_ch6;
	wire 	       		o_vrms_valid_ch6;
	wire 	[23:0] 		o_vrms_comp_out_ch6;
	wire 	       		o_vrms_comp_ch6;
	wire 	       		o_vrms_comp_valid_ch6;
	wire 	[23:0] 		o_ei_dec_value_ch6;
	wire 	       		o_ei_dec_valid_ch6;
	wire 	       		o_lut_reg_valid_ch6;

	// Internal Signals - Channel 7
	wire 	[23:0] 		o_vrms_ch7;
	wire 	       		o_vrms_valid_ch7;
	wire 	[23:0] 		o_vrms_comp_out_ch7;
	wire 	       		o_vrms_comp_ch7;
	wire 	       		o_vrms_comp_valid_ch7;
	wire 	[23:0] 		o_ei_dec_value_ch7;
	wire 	       		o_ei_dec_valid_ch7;
	wire 	       		o_lut_reg_valid_ch7;

	// Internal Signals - Channel 8
	wire 	[23:0] 		o_vrms_ch8;
	wire 	       		o_vrms_valid_ch8;
	wire 	[23:0] 		o_vrms_comp_out_ch8;
	wire 	       		o_vrms_comp_ch8;
	wire 	       		o_vrms_comp_valid_ch8;
	wire 	[23:0] 		o_ei_dec_value_ch8;
	wire 	       		o_ei_dec_valid_ch8;
	wire 	       		o_lut_reg_valid_ch8;

	wire ready_combined;
	assign ready_combined = adc_hp_data_rdy | adc_am_data_rdy;

	// CHANNEL-1
	temp_avg ch1_temp_avg(
	    .i_rst              (rst),
	    .i_sclk_in          (clk_in),
	    .i_adc_data_ch      (adc_data_ch1),
	    .i_adc_data_rdy     (ready_combined),
	    .i_agc_en           (~agc_en),
	    .o_vrms_ch          (o_vrms_ch1),
	    .o_vrms_valid_ch    (o_vrms_valid_ch1)
	);

	comp ch1_comp(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_ref_value        (ref_value_ch1),
	    .i_vrms_value       (o_vrms_ch1),
	    .i_vrms_valid       (o_vrms_valid_ch1),
	    .i_agc_en           (~agc_en),
	    .o_vrms_comp_out    (o_vrms_comp_out_ch1),
	    .o_vrms_comp_valid  (o_vrms_comp_valid_ch1),
	    .o_vrms_comp        (o_vrms_comp_ch1)
	);

	error_detection ch1_error_detection(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_vrms_comp_value  (o_vrms_comp_out_ch1),
	    .i_vrms_comp_valid  (o_vrms_comp_valid_ch1),
	    .i_vrms_comp        (o_vrms_comp_ch1),
	    .i_agc_en           (~agc_en),
	    .o_ei_dec_value     (o_ei_dec_value_ch1),
	    .o_ei_dec_valid     (o_ei_dec_valid_ch1)
	);

	lut ch1_lut(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_agc_en           (agc_en),
	    .i_mgc_en           (mgc_en),
	    .i_mgc_value        ({16'd0,mgc_ctrl_word_ch1}),
	    .i_dec_avg_value    (o_ei_dec_value_ch1),
	    .i_dec_avg_valid    (o_ei_dec_valid_ch1),
	    .o_lut_reg_value    (agc_value_ch1),
	    .o_lut_reg_valid    (o_lut_reg_valid_ch1)
	);


	// CHANNEL-2
	temp_avg ch2_temp_avg(
	    .i_rst              (rst),
	    .i_sclk_in          (clk_in),
	    .i_adc_data_ch      (adc_data_ch2),
	    .i_adc_data_rdy     (ready_combined),
	    .i_agc_en           (~agc_en),
	    .o_vrms_ch          (o_vrms_ch2),
	    .o_vrms_valid_ch    (o_vrms_valid_ch2)
	);

	comp ch2_comp(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_ref_value        (ref_value_ch2),
	    .i_vrms_value       (o_vrms_ch2),
	    .i_vrms_valid       (o_vrms_valid_ch2),
	    .i_agc_en           (~agc_en),
	    .o_vrms_comp_out    (o_vrms_comp_out_ch2),
	    .o_vrms_comp_valid  (o_vrms_comp_valid_ch2),
	    .o_vrms_comp        (o_vrms_comp_ch2)
	);

	error_detection ch2_error_detection(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_vrms_comp_value  (o_vrms_comp_out_ch2),
	    .i_vrms_comp_valid  (o_vrms_comp_valid_ch2),
	    .i_vrms_comp        (o_vrms_comp_ch2),
	    .i_agc_en           (~agc_en),
	    .o_ei_dec_value     (o_ei_dec_value_ch2),
	    .o_ei_dec_valid     (o_ei_dec_valid_ch2)
	);

	lut ch2_lut(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_agc_en           (agc_en),
	    .i_mgc_en           (mgc_en),
	    .i_mgc_value        ({16'd0,mgc_ctrl_word_ch2}),
	    .i_dec_avg_value    (o_ei_dec_value_ch2),
	    .i_dec_avg_valid    (o_ei_dec_valid_ch2),
	    .o_lut_reg_value    (agc_value_ch2),
	    .o_lut_reg_valid    (o_lut_reg_valid_ch2)
	);


	// CHANNEL-3
	temp_avg ch3_temp_avg(
	    .i_rst              (rst),
	    .i_sclk_in          (clk_in),
	    .i_adc_data_ch      (adc_data_ch3),
	    .i_adc_data_rdy     (ready_combined),
	    .i_agc_en           (~agc_en),
	    .o_vrms_ch          (o_vrms_ch3),
	    .o_vrms_valid_ch    (o_vrms_valid_ch3)
	);

	comp ch3_comp(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_ref_value        (ref_value_ch3),
	    .i_vrms_value       (o_vrms_ch3),
	    .i_vrms_valid       (o_vrms_valid_ch3),
	    .i_agc_en           (~agc_en),
	    .o_vrms_comp_out    (o_vrms_comp_out_ch3),
	    .o_vrms_comp_valid  (o_vrms_comp_valid_ch3),
	    .o_vrms_comp        (o_vrms_comp_ch3)
	);

	error_detection ch3_error_detection(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_vrms_comp_value  (o_vrms_comp_out_ch3),
	    .i_vrms_comp_valid  (o_vrms_comp_valid_ch3),
	    .i_vrms_comp        (o_vrms_comp_ch3),
	    .i_agc_en           (~agc_en),
	    .o_ei_dec_value     (o_ei_dec_value_ch3),
	    .o_ei_dec_valid     (o_ei_dec_valid_ch3)
	);

	lut ch3_lut(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_agc_en           (agc_en),
	    .i_mgc_en           (mgc_en),
	    .i_mgc_value        ({16'd0,mgc_ctrl_word_ch3}),
	    .i_dec_avg_value    (o_ei_dec_value_ch3),
	    .i_dec_avg_valid    (o_ei_dec_valid_ch3),
	    .o_lut_reg_value    (agc_value_ch3),
	    .o_lut_reg_valid    (o_lut_reg_valid_ch3)
	);

	// CHANNEL-4
	temp_avg ch4_temp_avg(
	    .i_rst              (rst),
	    .i_sclk_in          (clk_in),
	    .i_adc_data_ch      (adc_data_ch4),
	    .i_adc_data_rdy     (ready_combined),
	    .i_agc_en           (~agc_en),
	    .o_vrms_ch          (o_vrms_ch4),
	    .o_vrms_valid_ch    (o_vrms_valid_ch4)
	);

	comp ch4_comp(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_ref_value        (ref_value_ch4),
	    .i_vrms_value       (o_vrms_ch4),
	    .i_vrms_valid       (o_vrms_valid_ch4),
	    .i_agc_en           (~agc_en),
	    .o_vrms_comp_out    (o_vrms_comp_out_ch4),
	    .o_vrms_comp_valid  (o_vrms_comp_valid_ch4),
	    .o_vrms_comp        (o_vrms_comp_ch4)
	);

	error_detection ch4_error_detection(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_vrms_comp_value  (o_vrms_comp_out_ch4),
	    .i_vrms_comp_valid  (o_vrms_comp_valid_ch4),
	    .i_vrms_comp        (o_vrms_comp_ch4),
	    .i_agc_en           (~agc_en),
	    .o_ei_dec_value     (o_ei_dec_value_ch4),
	    .o_ei_dec_valid     (o_ei_dec_valid_ch4)
	);

	lut ch4_lut(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_agc_en           (agc_en),
	    .i_mgc_en           (mgc_en),
	    .i_mgc_value        ({16'd0,mgc_ctrl_word_ch4}),
	    .i_dec_avg_value    (o_ei_dec_value_ch4),
	    .i_dec_avg_valid    (o_ei_dec_valid_ch4),
	    .o_lut_reg_value    (agc_value_ch4),
	    .o_lut_reg_valid    (o_lut_reg_valid_ch4)
	);


	// CHANNEL-5
	temp_avg ch5_temp_avg(
	    .i_rst              (rst),
	    .i_sclk_in          (clk_in),
	    .i_adc_data_ch      (adc_data_ch5),
	    .i_adc_data_rdy     (ready_combined),
	    .i_agc_en           (~agc_en),
	    .o_vrms_ch          (o_vrms_ch5),
	    .o_vrms_valid_ch    (o_vrms_valid_ch5)
	);

	comp ch5_comp(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_ref_value        (ref_value_ch5),
	    .i_vrms_value       (o_vrms_ch5),
	    .i_vrms_valid       (o_vrms_valid_ch5),
	    .i_agc_en           (~agc_en),
	    .o_vrms_comp_out    (o_vrms_comp_out_ch5),
	    .o_vrms_comp_valid  (o_vrms_comp_valid_ch5),
	    .o_vrms_comp        (o_vrms_comp_ch5)
	);

	error_detection ch5_error_detection(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_vrms_comp_value  (o_vrms_comp_out_ch5),
	    .i_vrms_comp_valid  (o_vrms_comp_valid_ch5),
	    .i_vrms_comp        (o_vrms_comp_ch5),
	    .i_agc_en           (~agc_en),
	    .o_ei_dec_value     (o_ei_dec_value_ch5),
	    .o_ei_dec_valid     (o_ei_dec_valid_ch5)
	);

	lut ch5_lut(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_agc_en           (agc_en),
	    .i_mgc_en           (mgc_en),
	    .i_mgc_value        ({16'd0,mgc_ctrl_word_ch5}),
	    .i_dec_avg_value    (o_ei_dec_value_ch5),
	    .i_dec_avg_valid    (o_ei_dec_valid_ch5),
	    .o_lut_reg_value    (agc_value_ch5),
	    .o_lut_reg_valid    (o_lut_reg_valid_ch5)
	);


	// CHANNEL-6
	temp_avg ch6_temp_avg(
	    .i_rst              (rst),
	    .i_sclk_in          (clk_in),
	    .i_adc_data_ch      (adc_data_ch6),
	    .i_adc_data_rdy     (ready_combined),
	    .i_agc_en           (~agc_en),
	    .o_vrms_ch          (o_vrms_ch6),
	    .o_vrms_valid_ch    (o_vrms_valid_ch6)
	);

	comp ch6_comp(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_ref_value        (ref_value_ch6),
	    .i_vrms_value       (o_vrms_ch6),
	    .i_vrms_valid       (o_vrms_valid_ch6),
	    .i_agc_en           (~agc_en),
	    .o_vrms_comp_out    (o_vrms_comp_out_ch6),
	    .o_vrms_comp_valid  (o_vrms_comp_valid_ch6),
	    .o_vrms_comp        (o_vrms_comp_ch6)
	);

	error_detection ch6_error_detection(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_vrms_comp_value  (o_vrms_comp_out_ch6),
	    .i_vrms_comp_valid  (o_vrms_comp_valid_ch6),
	    .i_vrms_comp        (o_vrms_comp_ch6),
	    .i_agc_en           (~agc_en),
	    .o_ei_dec_value     (o_ei_dec_value_ch6),
	    .o_ei_dec_valid     (o_ei_dec_valid_ch6)
	);

	lut ch6_lut(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_agc_en           (agc_en),
	    .i_mgc_en           (mgc_en),
	    .i_mgc_value        ({16'd0,mgc_ctrl_word_ch6}),
	    .i_dec_avg_value    (o_ei_dec_value_ch6),
	    .i_dec_avg_valid    (o_ei_dec_valid_ch6),
	    .o_lut_reg_value    (agc_value_ch6),
	    .o_lut_reg_valid    (o_lut_reg_valid_ch6)
	);

	// CHANNEL-7
	temp_avg ch7_temp_avg(
	    .i_rst              (rst),
	    .i_sclk_in          (clk_in),
	    .i_adc_data_ch      (adc_data_ch7),
	    .i_adc_data_rdy     (ready_combined),
	    .i_agc_en           (~agc_en),
	    .o_vrms_ch          (o_vrms_ch7),
	    .o_vrms_valid_ch    (o_vrms_valid_ch7)
	);

	comp ch7_comp(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_ref_value        (ref_value_ch7),
	    .i_vrms_value       (o_vrms_ch7),
	    .i_vrms_valid       (o_vrms_valid_ch7),
	    .i_agc_en           (~agc_en),
	    .o_vrms_comp_out    (o_vrms_comp_out_ch7),
	    .o_vrms_comp_valid  (o_vrms_comp_valid_ch7),
	    .o_vrms_comp        (o_vrms_comp_ch7)
	);

	error_detection ch7_error_detection(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_vrms_comp_value  (o_vrms_comp_out_ch7),
	    .i_vrms_comp_valid  (o_vrms_comp_valid_ch7),
	    .i_vrms_comp        (o_vrms_comp_ch7),
	    .i_agc_en           (~agc_en),
	    .o_ei_dec_value     (o_ei_dec_value_ch7),
	    .o_ei_dec_valid     (o_ei_dec_valid_ch7)
	);

	lut ch7_lut(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_agc_en           (agc_en),
	    .i_mgc_en           (mgc_en),
	    .i_mgc_value        ({16'd0,mgc_ctrl_word_ch7}),
	    .i_dec_avg_value    (o_ei_dec_value_ch7),
	    .i_dec_avg_valid    (o_ei_dec_valid_ch7),
	    .o_lut_reg_value    (agc_value_ch7),
	    .o_lut_reg_valid    (o_lut_reg_valid_ch7)
	);


	// CHANNEL-8
	temp_avg ch8_temp_avg(
	    .i_rst              (rst),
	    .i_sclk_in          (clk_in),
	    .i_adc_data_ch      (adc_data_ch8),
	    .i_adc_data_rdy     (ready_combined),
	    .i_agc_en           (~agc_en),
	    .o_vrms_ch          (o_vrms_ch8),
	    .o_vrms_valid_ch    (o_vrms_valid_ch8)
	);

	comp ch8_comp(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_ref_value        (ref_value_ch8),
	    .i_vrms_value       (o_vrms_ch8),
	    .i_vrms_valid       (o_vrms_valid_ch8),
	    .i_agc_en           (~agc_en),
	    .o_vrms_comp_out    (o_vrms_comp_out_ch8),
	    .o_vrms_comp_valid  (o_vrms_comp_valid_ch8),
	    .o_vrms_comp        (o_vrms_comp_ch8)
	);

	error_detection ch8_error_detection(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_vrms_comp_value  (o_vrms_comp_out_ch8),
	    .i_vrms_comp_valid  (o_vrms_comp_valid_ch8),
	    .i_vrms_comp        (o_vrms_comp_ch8),
	    .i_agc_en           (~agc_en),
	    .o_ei_dec_value     (o_ei_dec_value_ch8),
	    .o_ei_dec_valid     (o_ei_dec_valid_ch8)
	);

	lut ch8_lut(
	    .i_rst              (rst),
	    .i_sclk             (clk_in),
	    .i_agc_en           (agc_en),
	    .i_mgc_en           (mgc_en),
	    .i_mgc_value        ({16'd0,mgc_ctrl_word_ch8}),
	    .i_dec_avg_value    (o_ei_dec_value_ch8),
	    .i_dec_avg_valid    (o_ei_dec_valid_ch8),
	    .o_lut_reg_value    (agc_value_ch8),
	    .o_lut_reg_valid    (o_lut_reg_valid_ch8)
	);


endmodule

