set ::env(DESIGN_NAME) "async_fifo_baseline"
set ::env(VERILOG_FILES) [list \
    $::env(DESIGN_DIR)/src/async_fifo.v \
    $::env(DESIGN_DIR)/src/sync_2ff.v \
    $::env(DESIGN_DIR)/src/reset_sync.v \
    $::env(DESIGN_DIR)/src/ecc_secded.v \
]
set ::env(CLOCK_PORT) "wr_clk"
set ::env(CLOCK_PERIOD) "10"
set ::env(PNR_SDC_FILE)     $::env(DESIGN_DIR)/async_fifo.sdc
set ::env(SIGNOFF_SDC_FILE) $::env(DESIGN_DIR)/async_fifo.sdc
set ::env(FP_SIZING) "absolute"
set ::env(DIE_AREA) "0 0 300 300"
set ::env(FP_PDN_AUTO_ADJUST) "0"
