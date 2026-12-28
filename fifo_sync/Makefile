SRC_DIR = .
FILES =$(SRC_DIR)/*.sv
SIM_OUT= sim_fifo_sync
RULES_FILE = .rules.verible_lint

all: format lint compile sim

format:
	@echo "Formatting SystemVerilog files with Verible formatter..."
	verible-verilog-format --inplace --verbose $(FILES)
	@echo "Formatting complete."
	@echo ""

lint:
	@echo "Linting SystemVerilog files with Verible linter..."
	verible-verilog-lint --rules_config=$(RULES_FILE) $(FILES)
	@echo "Linting complete."
	@echo ""

compile:
	@echo "Compiling SystemVerilog files..."
	@echo "Simulator: iverilog"
	@echo "Output file: $(SIM_OUT)"
	iverilog -g2012 -o $(SIM_OUT) $(FILES)
	@echo "Compilation complete."
	@echo ""

sim: 
	@echo "Running simulation..."
	@echo "Simulator: iverilog"
	@echo "Output file: $(SIM_OUT)"
	./$(SIM_OUT)
	@echo "Simulation complete."
	@echo ""

clean:
	@echo "Cleaning up..."
	rm -f $(SIM_OUT) *.vcd
	@echo "All clean, sir!"

# Simple help
help:
	@echo "Makefile for SystemVerilog files"
	@echo "Usage:"
	@echo "  make format   - Format the SystemVerilog files"
	@echo "  make lint     - Lint the SystemVerilog files"
	@echo "  make compile  - Compile the SystemVerilog files"
	@echo "  make help     - Show this help message"
	@echo "  make sim      - Run the simulation"
	@echo "  make clean    - Clean up generated files"
	@echo "  make all      - Format, lint, compile, and run the simulation"
