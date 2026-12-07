//==============================================================================
// File Name    : model_tb.v
// Block Name   : model_tb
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

/////////////////////////////////////////////////////////
// Clock Parameters
/////////////////////////////////////////////////////////

parameter CLK_PERIOD = 20;

/////////////////////////////////////////////////////////
// DUT Inputs
/////////////////////////////////////////////////////////

reg rst;
reg clk_in;

reg [23:0] adc_data_ch1;
reg adc_hp_data_rdy;
reg agc_en;
reg [7:0] mgc_ctrl_word_ch1;
reg [23:0] ref_value_ch1;
reg adc_am_data_rdy;
reg mgc_en;

/////////////////////////////////////////////////////////
// DUT Outputs
/////////////////////////////////////////////////////////

wire [7:0] agc_value_ch1;

/////////////////////////////////////////////////////////
// DUT
/////////////////////////////////////////////////////////

top_agc DUT
(
    .rst                (rst),
    .clk_in             (clk_in),
    .adc_data_ch1       (adc_data_ch1),
    .adc_hp_data_rdy    (adc_hp_data_rdy),
    .agc_en             (agc_en),
    .mgc_ctrl_word_ch1  (mgc_ctrl_word_ch1),
    .agc_value_ch1      (agc_value_ch1),
    .ref_value_ch1      (ref_value_ch1),
    .adc_am_data_rdy    (adc_am_data_rdy),
    .mgc_en             (mgc_en)
);

/////////////////////////////////////////////////////////
// CLOCK
/////////////////////////////////////////////////////////

always #(CLK_PERIOD/2)
    clk_in = ~clk_in;

/////////////////////////////////////////////////////////
// VCD
/////////////////////////////////////////////////////////

initial
begin
    $dumpfile("agc.vcd");
    $dumpvars(0,tb_top_agc);
end

/////////////////////////////////////////////////////////
// Monitor
/////////////////////////////////////////////////////////

initial
begin
    $monitor("[%0t] ADC=%0d  VRMS=%0d  ERROR=%0d  CTRL=%0d  GAIN=%0d",
             $time,
             adc_data_ch1,
             DUT.o_vrms_ch,
             DUT.o_vrms_comp_out,
             DUT.o_ei_dec_value,
             agc_value_ch1);
end

/////////////////////////////////////////////////////////
// Send One Sample
/////////////////////////////////////////////////////////

task send_sample;

input [23:0] sample;

begin

    @(posedge clk_in);

    adc_data_ch1     <= sample;
    adc_hp_data_rdy  <= 1'b1;

    @(posedge clk_in);

    adc_hp_data_rdy  <= 1'b0;

end

endtask

/////////////////////////////////////////////////////////
// Send N Samples
/////////////////////////////////////////////////////////

task send_samples;

input [23:0] sample;
input integer count;

integer i;

begin

    $display("--------------------------------------");
    $display("Sending %0d Samples Value = %0d",count,sample);
    $display("--------------------------------------");

    for(i=0;i<count;i=i+1)
        send_sample(sample);

end

endtask

/////////////////////////////////////////////////////////
// Wait for VRMS
/////////////////////////////////////////////////////////

task wait_for_vrms;

begin

    wait(DUT.o_vrms_valid_ch==1);

    $display("");
    $display("*******************************************");
    $display("VRMS GENERATED");
    $display("VRMS = %0d",DUT.o_vrms_ch);
    $display("*******************************************");
    $display("");

end

endtask

/////////////////////////////////////////////////////////
// Wait for Error Detection
/////////////////////////////////////////////////////////

task wait_for_error;

begin

    wait(DUT.o_vrms_comp_valid==1);

    $display("");
    $display("Comparator Output");
    $display("------------------------------");
    $display("Reference : %0d",ref_value_ch1);
    $display("VRMS      : %0d",DUT.o_vrms_ch);
    $display("Error     : %0d",DUT.o_vrms_comp_out);
    $display("Direction : %0d",DUT.o_vrms_comp);
    $display("");

end

endtask

/////////////////////////////////////////////////////////
// Wait LUT
/////////////////////////////////////////////////////////

task wait_for_lut;

begin

    wait(DUT.o_lut_reg_valid);

    $display("");
    $display("#####################################");
    $display("LUT UPDATED");
    $display("Gain = %0d",agc_value_ch1);
    $display("#####################################");
    $display("");

end

endtask

/////////////////////////////////////////////////////////
// RESET
/////////////////////////////////////////////////////////

task reset_dut;

begin

    rst=1;

    repeat(5)
        @(posedge clk_in);

    rst=0;

    $display("");
    $display("==============================");
    $display("RESET RELEASED");
    $display("==============================");

end

endtask

/////////////////////////////////////////////////////////
// MAIN
/////////////////////////////////////////////////////////

initial
begin

    clk_in=0;

    rst=0;

    adc_data_ch1=0;

    adc_hp_data_rdy=0;

    adc_am_data_rdy=0;

    agc_en=1;

    mgc_en=0;

    mgc_ctrl_word_ch1=8'h55;

    ref_value_ch1=24'd10000;

    //---------------------------------------------------

    reset_dut();

    //---------------------------------------------------
    // TEST-1
    //---------------------------------------------------

    $display("");
    $display("TEST-1 : Constant Input Below Reference");
    $display("");

    send_samples(24'd5000,1024);

    wait_for_vrms();

    wait_for_error();

    //---------------------------------------------------
    // Need total 8 comparator outputs
    //---------------------------------------------------

    repeat(7)
    begin

        send_samples(24'd5000,1024);

        wait_for_vrms();

        wait_for_error();

    end

    wait_for_lut();

    //---------------------------------------------------
    // TEST-2
    //---------------------------------------------------

    $display("");
    $display("TEST-2 : Constant Input Above Reference");
    $display("");

    repeat(8)
    begin

        send_samples(24'd15000,1024);

        wait_for_vrms();

        wait_for_error();

    end

    wait_for_lut();

    //---------------------------------------------------
    // TEST-3
    //---------------------------------------------------

    $display("");
    $display("TEST-3 : Manual Gain");
    $display("");

    agc_en=0;

    mgc_en=1;

    mgc_ctrl_word_ch1=8'hAA;

    repeat(10)
        @(posedge clk_in);

    $display("Manual Gain Output = %h",agc_value_ch1);

    //---------------------------------------------------

    $display("");
    $display("==============================");
    $display("ALL TESTS COMPLETED");
    $display("==============================");

    #100;

    $finish;

end

endmodule

