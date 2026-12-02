# Times are in picoseconds for ASAP7
set wper 500
set rper 625
set io_pct 0.2

create_clock -name wclk -period $wper [get_ports wclk]
create_clock -name rclk -period $rper [get_ports rclk]
set_clock_groups -asynchronous -group {wclk} -group {rclk}

set_input_delay  [expr $wper * $io_pct] -clock wclk [get_ports {winc wdata[*]}]
set_output_delay [expr $wper * $io_pct] -clock wclk [get_ports {wfull}]
set_input_delay  [expr $rper * $io_pct] -clock rclk [get_ports {rinc}]
set_output_delay [expr $rper * $io_pct] -clock rclk [get_ports {rdata[*] rempty}]

set_false_path -from [get_ports {wrst_n rrst_n}]
