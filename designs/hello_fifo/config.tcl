set ::env(DESIGN_NAME) "hello_fifo"
set ::env(VERILOG_FILES) [list $::env(DESIGN_DIR)/src/hello_fifo.v]
set ::env(CLOCK_PORT) "clk"
set ::env(CLOCK_PERIOD) "10"

# --- Fix for small designs ---
set ::env(FP_SIZING) "absolute"
set ::env(DIE_AREA) "0 0 300 300"
set ::env(FP_PDN_AUTO_ADJUST) "0"
