# run.do
vlib work
vlog -sv ../rtl/*.v *.sv
vsim -c tb_top
run -all
exit