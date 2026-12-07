//==============================================================================
// File Name    : error_detection.v
// Block Name   : error_detection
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

module error_detection (
    input               i_rst,
    input               i_sclk,
    input [23:0]        i_vrms_comp_value,
    input               i_vrms_comp_valid,
    input               i_vrms_comp,
    input               i_agc_en,
    output reg [23:0]   o_ei_dec_value,
    output reg          o_ei_dec_valid
);

reg [23:0] gain_ctrl_word;
reg [26:0] accumulator;
reg [2:0]  count;

always @(posedge i_sclk or posedge i_rst) begin
    if (i_rst) begin
        o_ei_dec_value  <= 0;
        o_ei_dec_valid  <= 0;
        gain_ctrl_word  <= 24'h800000;
        accumulator     <= 0;
        count           <= 0;
    end
    else begin
        o_ei_dec_valid <= 0;
        if (i_vrms_comp_valid) begin

            if (!i_agc_en) begin
                if (i_vrms_comp)
                    gain_ctrl_word <= gain_ctrl_word - 1'b1;
                else
                    gain_ctrl_word <= gain_ctrl_word + 1'b1;
            end

            if (count == 7) begin
                o_ei_dec_value <= (accumulator + gain_ctrl_word + i_vrms_comp_value);
                o_ei_dec_valid <= 1;
                accumulator    <= 0;
                count          <= 0;
            end
            else begin
                accumulator <= accumulator + i_vrms_comp_value;
                count       <= count + 1'b1;
            end
        end
    end
end

endmodule


