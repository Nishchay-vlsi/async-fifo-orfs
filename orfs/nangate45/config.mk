export DESIGN_NICKNAME = async_fifo
export DESIGN_NAME = async_fifo
export PLATFORM = nangate45

export VERILOG_FILES = ./designs/src/$(DESIGN_NICKNAME)/async_fifo.v
export SDC_FILE = ./designs/$(PLATFORM)/$(DESIGN_NICKNAME)/constraint.sdc

export CORE_UTILIZATION = 40
export PLACE_DENSITY_LB_ADDON = 0.20
