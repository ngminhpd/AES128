# ============================================================
# AES-128 pre-layout timing constraints
# Top module : aes_top
# Clock port : clk
# Reset      : rst_n, asynchronous active-low
# ============================================================

# Default clock period: 20 ns = 50 MHz.
# Có thể thay đổi bằng biến môi trường CLK_PERIOD_NS.
if {[info exists ::env(CLK_PERIOD_NS)]} {
    set CLK_PERIOD $::env(CLK_PERIOD_NS)
} else {
    set CLK_PERIOD 20.000
}

create_clock \
    -name clk \
    -period $CLK_PERIOD \
    -waveform [list 0.000 [expr {$CLK_PERIOD / 2.0}]] \
    [get_ports clk]

# Pre-layout clock assumptions.
set_clock_uncertainty 0.200 [get_clocks clk]
set_clock_transition  0.100 [get_clocks clk]

# Delay từ external launching register tới input của AES.
set_input_delay 2.000 \
    -clock [get_clocks clk] \
    [get_ports {start plaintext[*] key[*]}]

# Delay từ output AES tới external capturing register.
set_output_delay 2.000 \
    -clock [get_clocks clk] \
    [get_ports {ciphertext[*] busy done}]

# Input transition assumptions.
set_input_transition 0.100 \
    [remove_from_collection [all_inputs] [get_ports clk]]

# Output capacitive load assumptions.
set_load 0.050 \
    [get_ports {ciphertext[*] busy done}]

# rst_n là asynchronous reset, không phân tích như data path.
set_false_path -from [get_ports rst_n]

# Không phân tích clock port như một data input.
