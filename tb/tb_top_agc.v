//==============================================================================
// File Name    : tb_top_agc.v
// Block Name   : tb_top_agc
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

module tb_top_agc;
    // Clock and Reset
    reg           rst;
    reg           clk_in;

    // ADC Data and Ready Signals
    reg [23:0]    adc_data_ch1;
    reg           adc_hp_data_rdy;
    reg           adc_am_data_rdy;

    // Mode and Control
    reg           agc_en;
    reg           mgc_en;
    reg [7:0]     mgc_ctrl_word_ch1;
    reg [23:0]    ref_value_ch1;

    // Output
    wire [7:0]    agc_value_ch1;

    // Instantiate Top Level AGC
    top_agc uut (
        .rst                (rst                ),
        .clk_in             (clk_in             ),
        .adc_data_ch1       (adc_data_ch1       ),
        .adc_hp_data_rdy    (adc_hp_data_rdy    ),
        .adc_am_data_rdy    (adc_am_data_rdy    ),
        .agc_en             (agc_en             ),
        .mgc_en             (mgc_en             ),
        .mgc_ctrl_word_ch1  (mgc_ctrl_word_ch1  ),
        .ref_value_ch1      (ref_value_ch1      ),
        .agc_value_ch1      (agc_value_ch1      )
    );

    // 13.5 MHz Clock Generation (approx 74ns period) [3]
    always #37 clk_in = ~clk_in;

    integer i;

    initial begin
        // --- Initialization ---
        clk_in = 0;
        rst = 0;
        agc_en = 0;
        mgc_en = 0;
        adc_data_ch1 = 24'h0;
        adc_hp_data_rdy = 0;
        adc_am_data_rdy = 0;
        mgc_ctrl_word_ch1 = 8'h00;
        ref_value_ch1 = 24'h002000; // Set a target reference [4]

        // --- System Reset ---
        #37 rst = 1; // Active High Reset [3]
        #37 rst = 0;
        #37;

        // --- Scenario 1: Manual Gain Mode (MGC) ---
        // Verify that the LUT outputs the value provided by the host [5]
        $display("Testing Manual Gain Mode...");
        mgc_en = 1;
        mgc_ctrl_word_ch1 = 8'hA5;
        #100;
        $display("Manual Mode Result: agc_value_ch1 = %h", agc_value_ch1);

        // --- Scenario 2: Automatic Gain Mode (AG) ---
        // In this mode, we provide weak signals (0x1000) vs Reference (0x2000).
        // The system should detect Vrms < Vref and increment gain [6].
        $display("Testing Automatic Gain Mode (Weak Signal)...");
        mgc_en = 0;
        agc_en = 1;
        adc_data_ch1 = 24'h001000; // Signal below reference

        // We need many data-ready pulses to satisfy Temporal Average (1024)
        // and Decimation (8) blocks [1, 2].
        for (i = 0; i < 9000; i = i + 1) begin
            @(posedge clk_in);
            adc_hp_data_rdy = 1; // Pulse data ready [3]
            @(posedge clk_in);
            adc_hp_data_rdy = 0;
            #10; // Small delay between samples
        end

        $display("AG Mode Result after iterations: agc_value_ch1 = %h", agc_value_ch1);

        #5000;
        $display("Simulation Complete.");
        $finish;
    end

    // Waveform Dump
    initial begin
        $dumpfile("tb_top_agc.vcd");
        $dumpvars(0, tb_top_agc);
    end

endmodule

