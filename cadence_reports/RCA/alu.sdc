create_clock -name virt_clk -period 1

set_input_delay 0 -clock virt_clk [all_inputs]
set_output_delay 0 -clock virt_clk [all_outputs]
