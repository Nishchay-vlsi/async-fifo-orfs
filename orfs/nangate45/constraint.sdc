# Two asynchronous clocks
create_clock -name wclk -period 2.0 [get_ports wclk]
create_clock -name rclk -period 2.5 [get_ports rclk]
set_clock_groups -asynchronous -group {wclk} -group {rclk}

# Write-side I/O
set_input_delay  0.4 -clock wclk [get_ports {winc wdata[*]}]
set_output_delay 0.4 -clock wclk [get_ports {wfull}]

# Read-side I/O
set_input_delay  0.5 -clock rclk [get_ports {rinc}]
set_output_delay 0.5 -clock rclk [get_ports {rdata[*] rempty}]

# Asynchronous resets
set_false_path -from [get_ports {wrst_n rrst_n}]
