# Usage, inside the Questa transcript:   do run.do M9
# Recompiles, simulates and writes runs/<name>/{sim.log, cov.ucdb, cov_report.txt}
# without closing Questa. Run "make build" in Ubuntu first to regenerate uart_tx_elaborated.sv.

if {$argc < 1} { echo "Usage: do run.do <run_name>   e.g. do run.do M9"; abort }
set name $1
set out  runs/$name
file mkdir $out

# stop if Config.txt changed after the last "make build": the design would still hold the old mutant
if {[file mtime Config.txt] > [file mtime uart_tx_elaborated.sv]} {
    echo "ERROR: Config.txt is newer than uart_tx_elaborated.sv. Run 'make build' in Ubuntu first."
    abort
}

# end any previous simulation and detach its log file (otherwise this run's compile output
# is appended to the previous run's sim.log), but keep Questa open
if {[runStatus] != "nodesign"} { quit -sim }
transcript file transcript

if {![file exists work]} { vlib work }
vlog -sv +cover=bcesf uart_tx_elaborated.sv uart_rx.sv uart.sv
vlog -sv +incdir+UVM UVM/tb_uart_top.sv

# -onfinish stop: $finish stops the run instead of closing Questa or asking "finish?"
vsim tb_uart_top -coverage -onfinish stop -sv_seed 1234 +UVM_TESTNAME=uart_test -l $out/sim.log
run 12 us
coverage save $out/cov.ucdb
vcover report -details -code bcesf -output $out/cov_report.txt $out/cov.ucdb
file copy -force Config.txt $out/Config.txt
file copy -force mutation_defult.sv $out/mutation_defult.sv
echo "Done: results in $out"
