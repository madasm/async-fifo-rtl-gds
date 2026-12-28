#============================================================
# async_fifo.sdc — timing constraints for async FIFO
#============================================================
set clk_period_wr 10.0
set clk_period_rd 14.0

create_clock -name wr_clk -period $clk_period_wr [get_ports wr_clk]
create_clock -name rd_clk -period $clk_period_rd [get_ports rd_clk]

set_clock_uncertainty 0.25 [get_clocks wr_clk]
set_clock_uncertainty 0.25 [get_clocks rd_clk]
set_clock_transition 0.15 [get_clocks wr_clk]
set_clock_transition 0.15 [get_clocks rd_clk]

# The two clocks are asynchronous. The CDC paths are excluded from timing.
set_clock_groups -asynchronous -group {wr_clk} -group {rd_clk}

# Input delays
set_input_delay 2.0 -clock wr_clk [get_ports {wr_en din afull_thresh afull_thresh_we}]
set_input_delay 2.0 -clock rd_clk [get_ports {rd_en aempty_thresh aempty_thresh_we}]

# Output delays
set_output_delay 2.0 -clock wr_clk [get_ports {full almost_full}]
set_output_delay 2.0 -clock rd_clk [get_ports {dout empty almost_empty ecc_correct ecc_uncorrect}]

# Output load
set_load 0.033442 [all_outputs]
