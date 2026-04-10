SIM ?= iverilog
VVP ?= vvp
GTKWAVE ?= gtkwave
BUILD_DIR ?= build

TOP_COMP := tb_comp_multi
TOP_BTF  := tb_btf
TOP_FFT  := tb_fft

COMP_SRCS := tb_comp_multi.v comp_multi.v
BTF_SRCS  := tb_btf.v btf.v comp_multi.v
FFT_SRCS  := tb_fft.v fft.v btf.v comp_multi.v

.PHONY: help all comp_multi btf fft run-comp run-btf run-fft wave-comp wave-btf wave-fft clean

help:
	@echo "Targets:"
	@echo "  make comp_multi   - compile tb_comp_multi"
	@echo "  make btf          - compile tb_btf"
	@echo "  make fft          - compile tb_fft"
	@echo "  make run-comp     - compile and run tb_comp_multi"
	@echo "  make run-btf      - compile and run tb_btf"
	@echo "  make run-fft      - compile and run tb_fft"
	@echo "  make wave-comp    - open tb_comp_multi.vcd"
	@echo "  make wave-btf     - open tb_btf.vcd"
	@echo "  make wave-fft     - open tb_fft.vcd with signal_list.gtkw"
	@echo "  make clean        - remove build products and VCD files"

all: fft

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

comp_multi: $(BUILD_DIR)
	$(SIM) -g2012 -o $(BUILD_DIR)/$(TOP_COMP) $(COMP_SRCS)

btf: $(BUILD_DIR)
	$(SIM) -g2012 -o $(BUILD_DIR)/$(TOP_BTF) $(BTF_SRCS)

fft: $(BUILD_DIR)
	$(SIM) -g2012 -o $(BUILD_DIR)/$(TOP_FFT) $(FFT_SRCS)

run-comp: comp_multi
	$(VVP) $(BUILD_DIR)/$(TOP_COMP)

run-btf: btf
	$(VVP) $(BUILD_DIR)/$(TOP_BTF)

run-fft: fft
	$(VVP) $(BUILD_DIR)/$(TOP_FFT)

wave-comp:
	$(GTKWAVE) tb_comp_multi.vcd

wave-btf:
	$(GTKWAVE) tb_btf.vcd

wave-fft:
	$(GTKWAVE) tb_fft.vcd signal_list.gtkw

clean:
	rm -rf $(BUILD_DIR) *.vcd
