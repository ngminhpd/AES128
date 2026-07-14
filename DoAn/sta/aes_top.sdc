create_clock -name clk -period 20.000 [get_ports clk]

set_input_delay  1.000 -clock clk [get_ports {plaintext[*] key[*]}]
set_output_delay 1.000 -clock clk [get_ports {ciphertext[*] busy done}]

set_false_path -from [get_ports start]
set_false_path -from [get_ports rst_n]

set_clock_uncertainty 0.200 [get_clocks clk]
