# Development Workflow Guide

This document provides a practical, step-by-step workflow for developing the washing machine controller.

## Daily Development Cycle

### 1. Morning Setup
```bash
# Navigate to project directory
cd Fully-Automatic-Washing-Machine-Controller-Verilog-

# Check git status
git status

# Pull latest changes (if working in a team)
git pull
```

### 2. Development Session

#### A. Pick a Module to Work On
Follow this order for best results:
1. Timer module (easiest, foundational)
2. Controller module (core logic)
3. Top-level integration (brings it all together)
4. Testbenches (validates your work)

#### B. Edit-Compile-Test Loop

**Step 1: Edit the Verilog file**
```bash
# Use your preferred editor
vim src/timer/wm_timer.v
# or
code src/timer/wm_timer.v
```

**Step 2: Compile**
```bash
# Quick syntax check
iverilog -o sim/temp_test src/timer/wm_timer.v

# If successful, compile with testbench
iverilog -o sim/timer_test src/timer/wm_timer.v tb/unit/timer_tb.v
```

**Step 3: Simulate**
```bash
# Run simulation
vvp sim/timer_test

# Check output in terminal
# Waveform saved to sim/waves/*.vcd
```

**Step 4: View Waveforms**
```bash
# Open waveform viewer
gtkwave sim/waves/timer_tb.vcd

# Add signals to view:
# - Click on module in hierarchy
# - Select signals and click "Append"
# - Adjust time scale as needed
```

**Step 5: Debug and Iterate**
- If test fails, check waveforms
- Add `$display()` statements for debugging
- Fix issues and repeat from Step 1

### 3. Evening Cleanup
```bash
# Clean temporary files
rm -f sim/*.out sim/temp_*

# Commit your progress
git add src/timer/wm_timer.v tb/unit/timer_tb.v
git commit -m "Implement timer module with countdown functionality"
git push
```

## Detailed Module Development

### Module 1: Timer Development

**Day 1-2: Timer Module**

1. **Understand Requirements**
   - Read GETTING_STARTED.md timer specification
   - Sketch state behavior on paper
   - Define input/output signals

2. **Write Module Shell**
   ```verilog
   module wm_timer (
       input wire clk,
       input wire rst,
       input wire load,
       input wire enable,
       input wire [15:0] value,
       output reg done
   );
       // TODO: Add internal registers
       // TODO: Add always block
   endmodule
   ```

3. **Implement Logic**
   - Add counter register
   - Write always block for sequential logic
   - Handle load, enable, and done conditions

4. **Write Testbench**
   ```verilog
   // tb/unit/timer_tb.v
   // Test cases:
   // 1. Reset behavior
   // 2. Load functionality
   // 3. Countdown with enable
   // 4. Done signal assertion
   // 5. Edge cases (load while counting, etc.)
   ```

5. **Test and Debug**
   ```bash
   # Compile and run
   iverilog -o sim/timer_test src/timer/wm_timer.v tb/unit/timer_tb.v
   vvp sim/timer_test
   
   # Check results
   gtkwave sim/waves/timer_tb.vcd
   ```

6. **Document**
   - Add comments to explain logic
   - Update test plan with results
   - Note any assumptions or limitations

### Module 2: Controller Development

**Day 3-5: Controller Module**

1. **Design FSM**
   - Draw state diagram on paper or using a tool
   - Define all states: IDLE, FILL, WASH, RINSE, SPIN, DONE
   - Define state transitions and conditions
   - Save diagram to `docs/diagrams/fsm.png`

2. **Define State Encoding**
   ```verilog
   localparam IDLE  = 3'b000;
   localparam FILL  = 3'b001;
   localparam WASH  = 3'b010;
   localparam RINSE = 3'b011;
   localparam SPIN  = 3'b100;
   localparam DONE  = 3'b101;
   ```

3. **Write State Register**
   ```verilog
   reg [2:0] current_state, next_state;
   
   always @(posedge clk) begin
       if (rst)
           current_state <= IDLE;
       else
           current_state <= next_state;
   end
   ```

4. **Write Next State Logic**
   ```verilog
   always @(*) begin
       case (current_state)
           IDLE: begin
               if (start && door_closed)
                   next_state = FILL;
               else
                   next_state = IDLE;
           end
           // ... other states
       endcase
   end
   ```

5. **Write Output Logic**
   ```verilog
   always @(*) begin
       // Default values
       water_valve_in = 0;
       water_valve_out = 0;
       motor = 0;
       heater = 0;
       
       case (current_state)
           FILL: water_valve_in = 1;
           WASH: begin motor = 1; heater = 1; end
           // ... other states
       endcase
   end
   ```

6. **Write Testbench**
   - Test each state independently
   - Test all state transitions
   - Test error conditions (door open during cycle, etc.)

7. **Simulate and Debug**
   ```bash
   iverilog -o sim/controller_test src/controller/wm_controller.v tb/unit/controller_tb.v
   vvp sim/controller_test
   gtkwave sim/waves/controller_tb.vcd
   ```

### Module 3: Top-Level Integration

**Day 6-7: System Integration**

1. **Instantiate Submodules**
   ```verilog
   wm_timer timer_inst (
       .clk(clk),
       .rst(rst),
       // ... connections
   );
   
   wm_controller controller_inst (
       .clk(clk),
       .rst(rst),
       .timer_done(timer_done),
       // ... connections
   );
   ```

2. **Connect Signals**
   - Wire timer to controller
   - Add timing parameters
   - Connect external I/O

3. **System Testbench**
   - Run complete wash cycle
   - Verify timing of each phase
   - Test with realistic scenarios

4. **Final Simulation**
   ```bash
   # Full system test
   iverilog -o sim/system_test \
       src/timer/wm_timer.v \
       src/controller/wm_controller.v \
       src/top/wm_top.v \
       tb/system/wm_system_tb.v
   
   vvp sim/system_test
   gtkwave sim/waves/wm_system_tb.vcd
   ```

## Testing Best Practices

### 1. Write Tests First (TDD Approach)
```verilog
// Write testbench skeleton before implementing module
// Define expected behavior
// Implement module to meet tests
```

### 2. Test Coverage Checklist
- [ ] Reset behavior
- [ ] Normal operation
- [ ] Edge cases (boundary conditions)
- [ ] Error conditions
- [ ] State transitions (for FSM)
- [ ] Timing requirements

### 3. Debugging Techniques

**Use Display Statements**
```verilog
always @(posedge clk) begin
    $display("Time=%0t State=%b Counter=%d", $time, state, counter);
end
```

**Monitor Signal Changes**
```verilog
initial begin
    $monitor("Time=%0t clk=%b rst=%b state=%b", $time, clk, rst, state);
end
```

**Create Helpful Waveform Dumps**
```verilog
initial begin
    $dumpfile("sim/waves/detailed_debug.vcd");
    $dumpvars(0, module_tb);  // Dump all signals
    // Or selectively dump:
    // $dumpvars(1, module_tb.uut);  // Only UUT signals
end
```

## Simulation Scripts

### Basic Makefile (Optional)

Create `Makefile` in project root:
```makefile
# Makefile for Verilog simulation

# Directories
SRC_DIR = src
TB_DIR = tb
SIM_DIR = sim

# Source files
TIMER_SRC = $(SRC_DIR)/timer/wm_timer.v
CONTROLLER_SRC = $(SRC_DIR)/controller/wm_controller.v
TOP_SRC = $(SRC_DIR)/top/wm_top.v

# Testbenches
TIMER_TB = $(TB_DIR)/unit/timer_tb.v
CONTROLLER_TB = $(TB_DIR)/unit/controller_tb.v
SYSTEM_TB = $(TB_DIR)/system/wm_system_tb.v

# Targets
.PHONY: all clean timer controller system waves

all: timer controller system

timer:
	iverilog -o $(SIM_DIR)/timer_test $(TIMER_SRC) $(TIMER_TB)
	vvp $(SIM_DIR)/timer_test

controller:
	iverilog -o $(SIM_DIR)/controller_test $(CONTROLLER_SRC) $(CONTROLLER_TB)
	vvp $(SIM_DIR)/controller_test

system:
	iverilog -o $(SIM_DIR)/system_test $(TIMER_SRC) $(CONTROLLER_SRC) $(TOP_SRC) $(SYSTEM_TB)
	vvp $(SIM_DIR)/system_test

waves:
	gtkwave $(SIM_DIR)/waves/*.vcd &

clean:
	rm -f $(SIM_DIR)/*.out $(SIM_DIR)/*.vcd $(SIM_DIR)/*_test

help:
	@echo "Available targets:"
	@echo "  make timer      - Compile and run timer testbench"
	@echo "  make controller - Compile and run controller testbench"
	@echo "  make system     - Compile and run system testbench"
	@echo "  make waves      - Open waveform viewer"
	@echo "  make clean      - Remove simulation files"
	@echo "  make all        - Run all tests"
```

Usage:
```bash
make timer       # Test timer module
make controller  # Test controller module
make system      # Test complete system
make waves       # View waveforms
make clean       # Clean up
```

### Enhanced Run Script

Update `tb/scripts/run_iverilog.sh`:
```bash
#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Directories
SRC_DIR="src"
TB_DIR="tb"
SIM_DIR="sim"

echo -e "${YELLOW}=== Washing Machine Controller Simulation ===${NC}\n"

# Function to run a test
run_test() {
    local test_name=$1
    local src_files=$2
    local tb_file=$3
    
    echo -e "${YELLOW}Running $test_name...${NC}"
    
    # Compile
    iverilog -o ${SIM_DIR}/${test_name}_test $src_files $tb_file 2>&1 | tee ${SIM_DIR}/logs/${test_name}_compile.log
    if [ ${PIPESTATUS[0]} -eq 0 ]; then
        echo -e "${GREEN}✓ Compilation successful${NC}"
        
        # Simulate
        vvp ${SIM_DIR}/${test_name}_test 2>&1 | tee ${SIM_DIR}/logs/${test_name}_sim.log
        if [ ${PIPESTATUS[0]} -eq 0 ]; then
            echo -e "${GREEN}✓ Simulation successful${NC}"
            echo -e "  Waveform: ${SIM_DIR}/waves/${test_name}_tb.vcd\n"
        else
            echo -e "${RED}✗ Simulation failed${NC}\n"
            return 1
        fi
    else
        echo -e "${RED}✗ Compilation failed${NC}\n"
        return 1
    fi
}

# Create log directory if it doesn't exist
mkdir -p ${SIM_DIR}/logs
mkdir -p ${SIM_DIR}/waves

# Run tests
run_test "timer" \
    "${SRC_DIR}/timer/wm_timer.v" \
    "${TB_DIR}/unit/timer_tb.v"

run_test "controller" \
    "${SRC_DIR}/controller/wm_controller.v" \
    "${TB_DIR}/unit/controller_tb.v"

run_test "system" \
    "${SRC_DIR}/timer/wm_timer.v ${SRC_DIR}/controller/wm_controller.v ${SRC_DIR}/top/wm_top.v" \
    "${TB_DIR}/system/wm_system_tb.v"

echo -e "${GREEN}=== All tests complete ===${NC}"
echo -e "\nTo view waveforms, run:"
echo -e "  gtkwave ${SIM_DIR}/waves/timer_tb.vcd"
echo -e "  gtkwave ${SIM_DIR}/waves/controller_tb.vcd"
echo -e "  gtkwave ${SIM_DIR}/waves/system_tb.vcd"
```

## Version Control Best Practices

### Commit Message Format
```
<type>: <subject>

<body>

<footer>
```

Examples:
```
feat: Implement timer module with configurable countdown

- Added 16-bit counter register
- Implemented load, enable, and done signals
- Added synchronous reset functionality

Tested with timer_tb.v - all tests passing
```

```
fix: Correct state transition from WASH to RINSE

Timer done signal was not being checked properly in WASH state.
Fixed by adding timer_done to transition condition.

Closes #123
```

### Branch Strategy
```bash
# Feature development
git checkout -b feature/timer-module
# ... work on timer
git commit -m "feat: Implement timer module"
git push origin feature/timer-module

# Bug fixes
git checkout -b fix/state-transition-bug
# ... fix bug
git commit -m "fix: Correct WASH to RINSE transition"
git push origin fix/state-transition-bug
```

## Troubleshooting Guide

### Common Errors and Solutions

**Error: "syntax error"**
```
Check for:
- Missing semicolons
- Mismatched begin/end blocks
- Incorrect module/endmodule pairing
- Typos in keywords
```

**Error: "implicit definition of wire"**
```
Solution: Declare all wires and regs explicitly
reg [15:0] counter;  // Correct
counter = 16'd0;     // Wrong if not declared
```

**Error: "multiple drivers"**
```
Solution: Don't assign to same signal in multiple always blocks
// Wrong:
always @(*) signal = a;
always @(*) signal = b;

// Correct:
always @(*) signal = (condition) ? a : b;
```

**Issue: Simulation doesn't finish**
```
Solution: Add timeout in testbench
initial begin
    #100000;  // Wait max time
    $display("ERROR: Timeout!");
    $finish;
end
```

**Issue: X or Z values in simulation**
```
Check for:
- Uninitialized signals
- Incomplete case statements
- Missing else in if-else chains
- Combinational loops
```

## Learning Path

### Week 1: Fundamentals
- Day 1-2: Setup environment, review Verilog basics
- Day 3-4: Implement and test timer module
- Day 5-7: Study FSM design patterns

### Week 2: Core Development
- Day 1-3: Implement controller FSM
- Day 4-5: Test controller thoroughly
- Day 6-7: Debug and refine

### Week 3: Integration
- Day 1-2: Create top-level module
- Day 3-4: System testing
- Day 5-7: Documentation and final polish

## Resources for Each Phase

### Timer Module
- Look up: Verilog counters, synchronous design
- Examples: Free-running counters, loadable counters

### Controller Module  
- Look up: FSM design in Verilog, state encoding
- Examples: Traffic light controller, vending machine

### Integration
- Look up: Module instantiation, hierarchical design
- Examples: Multi-module systems

---

**Remember**: Development is iterative. Don't expect perfection on the first try. Write code, test, debug, refine, and repeat!
