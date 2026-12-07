//==============================================================================
// File Name    : lut.v
// Block Name   : lut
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

module lut (
    input               i_rst,
    input               i_sclk,
    input               i_agc_en,
    input               i_mgc_en,
    input [23:0]        i_mgc_value,
    input [23:0]        i_dec_avg_value,
    input               i_dec_avg_valid,
    output reg [7:0]   o_lut_reg_value,
    output reg          o_lut_reg_valid
);
reg [23:0] control_word_select;

always@(*) begin
    if(i_agc_en)
        control_word_select = i_dec_avg_value;
    else
        if(i_mgc_en)
            control_word_select = i_mgc_value;
    else
        control_word_select = 24'd0;
end

always@(posedge i_sclk or posedge i_rst) begin
    if(i_rst) begin
        o_lut_reg_value <= 0;
        o_lut_reg_valid <= 0;
    end
    else
        if (i_mgc_en || (i_agc_en && i_dec_avg_valid)) begin
            o_lut_reg_valid <= 1'b1;
            o_lut_reg_value <= control_word_select;
        end
    end
endmodule

