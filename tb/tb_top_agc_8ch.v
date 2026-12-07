//==============================================================================
// File Name    : tb_top_agc_8ch.v
// Block Name   : tb_top_agc_8ch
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


`timescale 1ns/1ps

module tb_top_agc;

    reg rst;
    reg clk_in;
    reg adc_hp_data_rdy;
    reg adc_am_data_rdy;
    reg agc_en;
    reg mgc_en;

    // ADC inputs
    reg [23:0] adc_data_ch1,adc_data_ch2,adc_data_ch3,adc_data_ch4;
    reg [23:0] adc_data_ch5,adc_data_ch6,adc_data_ch7,adc_data_ch8;

    // MGC control
    reg [7:0] mgc_ctrl_word_ch1,mgc_ctrl_word_ch2,mgc_ctrl_word_ch3,mgc_ctrl_word_ch4;
    reg [7:0] mgc_ctrl_word_ch5,mgc_ctrl_word_ch6,mgc_ctrl_word_ch7,mgc_ctrl_word_ch8;

    // Reference values
    reg [23:0] ref_value_ch1,ref_value_ch2,ref_value_ch3,ref_value_ch4;
    reg [23:0] ref_value_ch5,ref_value_ch6,ref_value_ch7,ref_value_ch8;

    // Outputs
    wire [7:0] agc_value_ch1,agc_value_ch2,agc_value_ch3,agc_value_ch4;
    wire [7:0] agc_value_ch5,agc_value_ch6,agc_value_ch7,agc_value_ch8;

    top_agc_8ch dut(
        .rst(rst),
        .clk_in(clk_in),

        .adc_data_ch1(adc_data_ch1),
        .adc_data_ch2(adc_data_ch2),
        .adc_data_ch3(adc_data_ch3),
        .adc_data_ch4(adc_data_ch4),
        .adc_data_ch5(adc_data_ch5),
        .adc_data_ch6(adc_data_ch6),
        .adc_data_ch7(adc_data_ch7),
        .adc_data_ch8(adc_data_ch8),

        .adc_hp_data_rdy(adc_hp_data_rdy),
        .adc_am_data_rdy(adc_am_data_rdy),

        .agc_en(agc_en),
        .mgc_en(mgc_en),

        .mgc_ctrl_word_ch1(mgc_ctrl_word_ch1),
        .mgc_ctrl_word_ch2(mgc_ctrl_word_ch2),
        .mgc_ctrl_word_ch3(mgc_ctrl_word_ch3),
        .mgc_ctrl_word_ch4(mgc_ctrl_word_ch4),
        .mgc_ctrl_word_ch5(mgc_ctrl_word_ch5),
        .mgc_ctrl_word_ch6(mgc_ctrl_word_ch6),
        .mgc_ctrl_word_ch7(mgc_ctrl_word_ch7),
        .mgc_ctrl_word_ch8(mgc_ctrl_word_ch8),

        .ref_value_ch1(ref_value_ch1),
        .ref_value_ch2(ref_value_ch2),
        .ref_value_ch3(ref_value_ch3),
        .ref_value_ch4(ref_value_ch4),
        .ref_value_ch5(ref_value_ch5),
        .ref_value_ch6(ref_value_ch6),
        .ref_value_ch7(ref_value_ch7),
        .ref_value_ch8(ref_value_ch8),

        .agc_value_ch1(agc_value_ch1),
        .agc_value_ch2(agc_value_ch2),
        .agc_value_ch3(agc_value_ch3),
        .agc_value_ch4(agc_value_ch4),
        .agc_value_ch5(agc_value_ch5),
        .agc_value_ch6(agc_value_ch6),
        .agc_value_ch7(agc_value_ch7),
        .agc_value_ch8(agc_value_ch8)
    );

    //13.5 MHz clock
    initial clk_in = 0;
    always #37 clk_in = ~clk_in;

    integer i;

    initial begin
        rst=1;
        agc_en=0;
        mgc_en=0;
        adc_hp_data_rdy=0;
        adc_am_data_rdy=0;

        ref_value_ch1=24'h2000; ref_value_ch2=24'h2000;
        ref_value_ch3=24'h2000; ref_value_ch4=24'h2000;
        ref_value_ch5=24'h2000; ref_value_ch6=24'h2000;
        ref_value_ch7=24'h2000; ref_value_ch8=24'h2000;

        mgc_ctrl_word_ch1=8'h10; mgc_ctrl_word_ch2=8'h20;
        mgc_ctrl_word_ch3=8'h30; mgc_ctrl_word_ch4=8'h40;
        mgc_ctrl_word_ch5=8'h50; mgc_ctrl_word_ch6=8'h60;
        mgc_ctrl_word_ch7=8'h70; mgc_ctrl_word_ch8=8'h80;

        adc_data_ch1=24'h1000; adc_data_ch2=24'h1800;
        adc_data_ch3=24'h2200; adc_data_ch4=24'h2800;
        adc_data_ch5=24'h3000; adc_data_ch6=24'h3800;
        adc_data_ch7=24'h4000; adc_data_ch8=24'h4800;

        #100 rst=0;

        // Manual mode
        mgc_en=1;
        #500;

        $display("----- MGC Results -----");
        $display("%h %h %h %h",agc_value_ch1,agc_value_ch2,agc_value_ch3,agc_value_ch4);
        $display("%h %h %h %h",agc_value_ch5,agc_value_ch6,agc_value_ch7,agc_value_ch8);

        // Automatic mode
        mgc_en=0;
        agc_en=1;

        for(i=0;i<9000;i=i+1) begin
            @(posedge clk_in);
            adc_hp_data_rdy<=1;
            adc_am_data_rdy<=1;
            @(posedge clk_in);
            adc_hp_data_rdy<=0;
            adc_am_data_rdy<=0;
        end

        $display("========================================");
$display("AGC FINAL RESULTS");
$display("========================================");

$display("CH1 ADC=%h REF=%h GAIN=%h",
          adc_data_ch1,
          ref_value_ch1,
          agc_value_ch1);

$display("CH2 ADC=%h REF=%h GAIN=%h",
          adc_data_ch2,
          ref_value_ch2,
          agc_value_ch2);

$display("CH3 ADC=%h REF=%h GAIN=%h",
          adc_data_ch3,
          ref_value_ch3,
          agc_value_ch3);

$display("CH4 ADC=%h REF=%h GAIN=%h",
          adc_data_ch4,
          ref_value_ch4,
          agc_value_ch4);

$display("CH5 ADC=%h REF=%h GAIN=%h",
          adc_data_ch5,
          ref_value_ch5,
          agc_value_ch5);

$display("CH6 ADC=%h REF=%h GAIN=%h",
          adc_data_ch6,
          ref_value_ch6,
          agc_value_ch6);

$display("CH7 ADC=%h REF=%h GAIN=%h",
          adc_data_ch7,
          ref_value_ch7,
          agc_value_ch7);

$display("CH8 ADC=%h REF=%h GAIN=%h",
          adc_data_ch8,
          ref_value_ch8,
          agc_value_ch8);


        $display("----- AGC Results -----");
        $display("CH1=%h CH2=%h CH3=%h CH4=%h",
                 agc_value_ch1,agc_value_ch2,agc_value_ch3,agc_value_ch4);
        $display("CH5=%h CH6=%h CH7=%h CH8=%h",
                 agc_value_ch5,agc_value_ch6,agc_value_ch7,agc_value_ch8);

        #1000;
        $finish;
    end

    initial begin
        $dumpfile("top_agc.vcd");
        $dumpvars(0,tb_top_agc);
    end

endmodule

