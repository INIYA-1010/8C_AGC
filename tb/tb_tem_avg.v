//==============================================================================
// File Name    : tb_tem_avg.v
// Block Name   : tb_tem_avg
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

`timescale 1ns / 1ps

module tb_tem_avg;

    reg sclk;
    reg rst_n;
    reg [23:0] i_adc_dout_ch;
    reg i_adc_data_rdy;
    reg i_agc_en;

    wire [23:0] o_vrms_ch;
    wire o_vrms_valid_ch;

    tem_avg uut (
        .sclk(sclk),
        .rst_n(rst_n),
        .i_adc_dout_ch(i_adc_dout_ch),
        .i_adc_data_rdy(i_adc_data_rdy),
        .i_agc_en(i_agc_en),
        .o_vrms_ch(o_vrms_ch),
        .o_vrms_valid_ch(o_vrms_valid_ch)
    );

    // Clock generation: 13.5MHz (~74ns period)
    always #37 sclk = ~sclk;

    initial begin
        sclk = 1;
        rst_n = 1;
        i_adc_dout_ch = 0;
        i_adc_data_rdy = 0;
        i_agc_en = 0;

        #100;
        rst_n = 0;
        $display("[TIME %0t] Reset released. Beginning manual sample input...", $time);


        @(posedge sclk);
        i_adc_dout_ch = 24'd500;
        i_adc_data_rdy = 1'b1;
        @(posedge sclk);
        i_adc_data_rdy = 1'b0;

        @(posedge sclk);
        i_adc_dout_ch = 24'hFFFF18;
        i_adc_data_rdy = 1'b1;
        @(posedge sclk);
        i_adc_data_rdy = 1'b0;

        @(posedge sclk);
        i_adc_dout_ch = 24'd2000;
        i_adc_data_rdy = 1'b1;
        @(posedge sclk);
        i_adc_data_rdy = 1'b0;

        $display("[TIME %0t] Manual samples sent. Feeding remaining samples...", $time);
        repeat (1021) begin
            @(posedge sclk);
            i_adc_dout_ch = 24'd1000;
            i_adc_data_rdy = 1'b1;
            @(posedge sclk);
            i_adc_data_rdy = 1'b0;
        end

        wait(o_vrms_valid_ch);
        #100;
        $display("[TIME %0t] Simulation Complete.", $time);
        $finish;
    end

    always @(posedge sclk) begin
        if (i_adc_data_rdy) begin
            $display("Sample Added | Value: %d | Count: %d | Accum: %d",
                      $signed(i_adc_dout_ch), uut.sam_cnt, uut.accum);
        end

        if (o_vrms_valid_ch) begin
            $display("-------------------------------------------");
            $display(">>> RMS WINDOW COMPLETE <<<");
            $display("Final Vrms Output: %d", o_vrms_ch);
            $display("-------------------------------------------");
        end
    end

    initial
    begin
    	$dumpfile("tem_avg.vcd");
	$dumpvars(0,tb_tem_avg);
    end

endmodule


