# ============================================================
# AES-128 timing constraints
# Top module : aes_top
# Clock      : clk
# Reset      : rst_n, asynchronous active-low
# ============================================================

# 20 ns = 50 MHz
set CLK_PERIOD 20.000

create_clock \
    -name clk \
    -period $CLK_PERIOD \
    -waveform {0.000 10.000} \
    [get_ports clk]

# Clock margin used before CTS
set_clock_uncertainty 0.200 [get_clocks clk]
set_clock_transition  0.100 [get_clocks clk]

# Model delay from external launching registers to AES inputs.
set_input_delay 2.000 \
    -clock [get_clocks clk] \
    [get_ports {start plaintext[*] key[*]}]

# Model delay from AES outputs to external capturing registers.
set_output_delay 2.000 \
    -clock [get_clocks clk] \
    [get_ports {ciphertext[*] busy done}]

# Reset is asynchronous and is not timed as a normal data input.
set_false_path -from [get_ports rst_n]

# Do not time clock as a data input.
set_false_path -from [get_ports clk]

# Generic input transition and output capacitance assumptions.
set_input_transition 0.100 \
    [get_ports {start plaintext[*] key[*] rst_n}]

set_load 0.050 \
    [get_ports {ciphertext[*] busy done}]
