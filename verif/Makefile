all: rm compile sim wf

compile:
	@iverilog -f ../filelist/*.f -o simv

sim:
	@vvp simv 

wf: 
	@gtkwave *.vcd

rm:
	@rm -rf *.vcd simv ../work/* *.log
