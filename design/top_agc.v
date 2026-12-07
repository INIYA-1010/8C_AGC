//==============================================================================
// File Name    : top_agc.v
// Block Name   : top_agc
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

module top_agc(
    input           rst,
    input           clk_in,
    input [23:0]    adc_data_ch1,
    input           adc_hp_data_rdy,
    input           agc_en,
    input [7:0]     mgc_ctrl_word_ch1,
    output [7:0]    agc_value_ch1,
    input [23:0]    ref_value_ch1,
    input           adc_am_data_rdy,
    input           mgc_en
);

wire [23:0] o_vrms_ch;
wire o_vrms_valid_ch;
wire [23:0] i_ref_value;
wire o_vrms_comp_valid;
wire [23:0] o_ei_dec_value;
wire o_ei_dec_valid;
wire o_lut_reg_valid;
wire ready_combined;
wire [23:0]o_vrms_comp_out;
wire [23:0]i_mgc_value;
wire o_vrms_comp;

assign ready_combined = adc_hp_data_rdy | adc_am_data_rdy;

temp_avg dut_temp_avg       (
    .i_rst                  (rst                ),
    .i_sclk_in              (clk_in             ),
    .i_adc_data_ch          (adc_data_ch1       ),
    .i_adc_data_rdy         (adc_hp_data_rdy    ),
    .i_agc_en               (~agc_en            ),
    .o_vrms_ch              (o_vrms_ch          ),
    .o_vrms_valid_ch        (o_vrms_valid_ch    )
);

comp dut_comp               (
    .i_rst                  (rst                ),
    .i_sclk                 (clk_in             ),
    .i_ref_value            (ref_value_ch1      ),
    .i_vrms_value           (o_vrms_ch          ),
    .i_agc_en               (~agc_en            ),
    .i_vrms_valid           (o_vrms_valid_ch    ),
    .o_vrms_comp_out        (o_vrms_comp_out    ),
    .o_vrms_comp            (o_vrms_comp        ),
    .o_vrms_comp_valid      (o_vrms_comp_valid  )
);

error_detection dut_ed      (
    .i_rst                  (rst                ),
    .i_sclk                 (clk_in             ),
    .i_vrms_comp_value      (o_vrms_comp_out    ),
    .i_vrms_comp_valid      (o_vrms_comp_valid  ),
    .i_vrms_comp            (o_vrms_comp        ),
    .i_agc_en               (~agc_en            ),
    .o_ei_dec_value         (o_ei_dec_value     ),
    .o_ei_dec_valid         (o_ei_dec_valid     )
);

lut dut_lut                 (
    .i_rst                  (rst                ),
    .i_sclk                 (clk_in             ),
    .i_agc_en               (agc_en             ),
    .i_mgc_en               (mgc_en             ),
    .i_mgc_value            ({16'd0,mgc_ctrl_word_ch1}	),
    .i_dec_avg_value        (o_ei_dec_value     ),
    .i_dec_avg_valid        (o_ei_dec_valid     ),
    .o_lut_reg_value        (agc_value_ch1      ),
    .o_lut_reg_valid        (o_lut_reg_valid    )
);

endmodule

