# Runs the baseline and every mutant (m0..m25) once, one mutant per run, same test and seed.
# Usage, in the Questa transcript from this folder (close any open project first):
#     do run_all.do
# Optional: do run_all.do 0 5 10      -> only the baseline and m0, m4, m9
#
# Does not use SVase or the Makefile: Questa elaborates uart_tx.sv itself. Needs the 1-bit
# switches ("parameter bit mN=0;") in mutdef.txt. Results: runs_all/<name>/
#   sim.log, cov.ucdb, cov_report.txt, dut.vcd (DUT outputs only), dut_internal.vcd (rst and the DUT's
#   registers, for the internal-register comparison; not committed, about 13 MB each), mutation_defult.sv
# Then, in a normal terminal:  python summarize_runs.py
#
# To run another testbench (for example an agent job), set TB_DIR (and RUNS_DIR, so the
# campaign results are not overwritten) before calling the script. Forward slashes:
#     set TB_DIR ../../jobs/M9_job2/UVM
#     set RUNS_DIR ../../results/M9_job2
#     do run_all.do 10
# TB_DIR must hold tb_uart_top.sv and every file it includes. Unset both to go back:
#     unset TB_DIR RUNS_DIR

onbreak {resume}
onerror {resume}
set SEED    1234
set RUNTIME "12 us"
if {![info exists TB_DIR]}   { set TB_DIR UVM }
if {![info exists RUNS_DIR]} { set RUNS_DIR runs_all }
if {![file exists $TB_DIR/tb_uart_top.sv]} {
    echo "ERROR: TB_DIR=$TB_DIR has no tb_uart_top.sv"; abort
}
echo "Testbench: $TB_DIR   Results: $RUNS_DIR"

# do-file arguments only go up to $9, so read them one at a time with shift
if {$argc > 0} {
    set ids {}
    while {$argc > 0} { lappend ids $1; shift }
} else {
    set ids {}
    for {set k 0} {$k <= 25} {incr k} { lappend ids $k }
}

set fh [open mutdef.txt r]; set MUTDEF [read $fh]; close $fh
if {![regexp {parameter\s+bit\s+m0\s*=} $MUTDEF]} {
    echo "ERROR: mutdef.txt must declare the switches as 'parameter bit mN=0;'"; abort
}
if {[runStatus] != "nodesign"} { quit -sim }
transcript file transcript
# a fresh library, so a testbench from an earlier run is never reused
if {[file exists work]} { vdel -lib work -all }
vlib work
vlog -sv +incdir+$TB_DIR $TB_DIR/tb_uart_top.sv

proc run_one {name on} {
    global MUTDEF SEED RUNTIME RUNS_DIR TB_DIR
    set out $RUNS_DIR/$name
    file mkdir $out
    # mutation_defult.sv = mutdef.txt with at most one switch set to 1
    set pkg $MUTDEF
    if {$on ne ""} {
        regsub -line "^(\\s*parameter\\s+bit\\s+m${on}\\s*=\\s*)\[0-9\]+" $pkg {\11} pkg
    }
    set fh [open mutation_defult.sv w]; puts -nonewline $fh $pkg; close $fh
    file copy -force mutation_defult.sv $out/mutation_defult.sv
    set fh [open $out/testbench.txt w]; puts $fh $TB_DIR; close $fh

    vlog -sv +cover=bcesf mutation_defult.sv uart_rx.sv uart_tx.sv uart.sv
    vsim tb_uart_top -coverage -onfinish stop -voptargs=+acc -sv_seed $SEED \
        +UVM_TESTNAME=uart_test -l $out/sim.log
    vcd file $out/dut.vcd
    vcd add /tb_uart_top/dut/tx /tb_uart_top/dut/done_tx /tb_uart_top/dut/tx_active /tb_uart_top/dut/rx_data_out
    # the registers inside the DUT (state, counters, data), for the internal comparison; checks
    # may read internal registers (mentor's decision, 2026-12-06)
    vcd files $out/dut_internal.vcd
    vcd add -file $out/dut_internal.vcd /tb_uart_top/dut/rst /tb_uart_top/dut/transmitter/*_reg /tb_uart_top/dut/transmitter/tx_STATE /tb_uart_top/dut/receiver/*_reg /tb_uart_top/dut/receiver/rx_STATE
    run $RUNTIME
    vcd flush
    vcd flush $out/dut_internal.vcd
    coverage save $out/cov.ucdb
    quit -sim
    transcript file transcript
    vcover report -details -code bcesf -output $out/cov_report.txt $out/cov.ucdb
    echo "=== finished $name ==="
}

run_one baseline ""
foreach k $ids { run_one M$k $k }

# leave the design in its baseline state
set fh [open mutation_defult.sv w]; puts -nonewline $fh $MUTDEF; close $fh
echo "All runs done. Results in $RUNS_DIR/. Next: python summarize_runs.py"
