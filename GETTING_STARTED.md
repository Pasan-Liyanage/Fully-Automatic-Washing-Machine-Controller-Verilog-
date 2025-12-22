# Getting Started with Washing Machine Controller Project

Welcome! This guide will help you get started with implementing the Fully Automatic Washing Machine Controller in Verilog HDL.

## Table of Contents
1. [Project Overview](#project-overview)
2. [Project Structure](#project-structure)
3. [Prerequisites](#prerequisites)
4. [Development Workflow](#development-workflow)
5. [Implementation Roadmap](#implementation-roadmap)
6. [Testing Strategy](#testing-strategy)
7. [Resources](#resources)

## Project Overview

This project implements a digital controller for a fully automatic washing machine using Verilog HDL. The controller manages the complete wash cycle through a Finite State Machine (FSM) design pattern.

### Key Features to Implement:
- **State Machine Control**: IDLE → FILL → WASH → RINSE → SPIN → DONE
- **Timer Module**: Configurable timing for each operation phase
- **Sensor Interfaces**: Water level, door lock, temperature sensors
- **Actuator Controls**: Water inlet/outlet valves, motor control, heating element
- **Safety Interlocks**: Door lock during operation, overflow protection

## Project Structure

```
.
├── src/                    # Verilog source files (RTL)
│   ├── controller/         # Main FSM controller
│   │   └── wm_controller.v
│   ├── timer/              # Timer module
│   │   └── wm_timer.v
│   └── top/                # Top-level integration
│       └── wm_top.v
├── tb/                     # Testbenches
│   ├── unit/               # Unit tests for individual modules
│   │   ├── controller_tb.v
│   │   └── timer_tb.v
│   ├── system/             # System-level integration tests
│   │   └── wm_system_tb.v
│   └── scripts/            # Simulation scripts
│       └── run_iverilog.sh
├── docs/                   # Documentation
│   ├── diagrams/           # Block and FSM diagrams
│   ├── report/             # Project reports
│   └── testplan/           # Test plans and matrices
├── sim/                    # Simulation outputs
│   ├── waves/              # Waveform files (.vcd)
│   └── logs/               # Simulation logs
└── README.md
```

## Prerequisites

### Required Tools:
1. **Verilog Simulator**: 
   - Icarus Verilog (open-source, recommended for beginners)
   - ModelSim/QuestaSim (industry-standard)
   - Vivado Simulator (for Xilinx FPGA targets)

2. **Waveform Viewer**:
   - GTKWave (works with Icarus Verilog)
   - ModelSim has built-in waveform viewer

3. **Text Editor/IDE**:
   - VS Code with Verilog extensions
   - Vim/Emacs with Verilog modes
   - Any text editor of your choice

### Installation (Ubuntu/Debian):
```bash
# Install Icarus Verilog and GTKWave
sudo apt-get update
sudo apt-get install iverilog gtkwave

# Verify installation
iverilog -v
gtkwave --version
```

### Installation (macOS):
```bash
# Using Homebrew
brew install icarus-verilog gtkwave

# Verify installation
iverilog -v
```

## Development Workflow

### Step-by-Step Development Process:

#### 1. Design Phase
- [ ] Define system specifications (wash cycles, timing requirements)
- [ ] Create FSM state diagram (states, transitions, conditions)
- [ ] Design block diagram (modules, interfaces, signals)
- [ ] Document in `docs/diagrams/`

#### 2. Implementation Phase - Bottom-Up Approach

**A. Timer Module (`src/timer/wm_timer.v`)**
```verilog
// Start with the timer - it's the simplest module
// Features needed:
// - Configurable countdown timer
// - Load, enable, done signals
// - Synchronous reset
```

**B. Controller Module (`src/controller/wm_controller.v`)**
```verilog
// Implement the FSM
// States: IDLE, FILL, WASH, RINSE, SPIN, DONE
// Inputs: start, door_closed, water_level, timer_done
// Outputs: water_valve_in, water_valve_out, motor, heater, done
```

**C. Top Module (`src/top/wm_top.v`)**
```verilog
// Integrate timer and controller
// Add clock and reset logic
// Connect all interfaces
```

#### 3. Testing Phase

**A. Unit Testing**
- Test timer module independently (`tb/unit/timer_tb.v`)
- Test controller module independently (`tb/unit/controller_tb.v`)
- Verify each module meets its specification

**B. System Testing**
- Integrate all modules (`tb/system/wm_system_tb.v`)
- Test complete wash cycles
- Test edge cases and error conditions

#### 4. Verification Phase
- [ ] Review simulation waveforms
- [ ] Verify timing requirements
- [ ] Check state transitions
- [ ] Document test results

## Implementation Roadmap

### Phase 1: Timer Module (Start Here!)

**File**: `src/timer/wm_timer.v`

**Specification**:
```verilog
module wm_timer (
    input wire clk,           // Clock input
    input wire rst,           // Synchronous reset
    input wire load,          // Load timer value
    input wire enable,        // Enable countdown
    input wire [15:0] value,  // Timer value to load
    output reg done           // Timer done flag
);
```

**Test**: `tb/unit/timer_tb.v`

**Expected Behavior**:
- Load a countdown value when `load` is high
- Decrement counter every clock cycle when `enable` is high
- Set `done` flag when counter reaches zero
- Reset to idle state when `rst` is high

### Phase 2: Controller Module

**File**: `src/controller/wm_controller.v`

**Specification**:
```verilog
module wm_controller (
    input wire clk,
    input wire rst,
    input wire start,           // Start button
    input wire door_closed,     // Door sensor
    input wire water_level_low, // Water level sensor
    input wire water_level_high,
    input wire timer_done,      // Timer completion signal
    
    output reg water_valve_in,  // Water inlet valve
    output reg water_valve_out, // Water outlet valve
    output reg motor,           // Motor control
    output reg heater,          // Heater control
    output reg door_lock,       // Door lock
    output reg [2:0] state,     // Current state (for monitoring)
    output reg done             // Cycle complete
);
```

**States**:
```verilog
localparam IDLE  = 3'b000;
localparam FILL  = 3'b001;
localparam WASH  = 3'b010;
localparam RINSE = 3'b011;
localparam SPIN  = 3'b100;
localparam DONE  = 3'b101;
```

**Test**: `tb/unit/controller_tb.v`

### Phase 3: Top-Level Integration

**File**: `src/top/wm_top.v`

Integrate timer and controller modules with proper timing parameters.

**Test**: `tb/system/wm_system_tb.v`

### Phase 4: Documentation

- Create FSM state diagram (`docs/diagrams/fsm.png`)
- Create block diagram (`docs/diagrams/block_diagram.png`)
- Write project report (`docs/report/report.pdf`)
- Update test matrix (`docs/testplan/test_matrix.md`)

## Testing Strategy

### Writing a Testbench

Example testbench structure:
```verilog
`timescale 1ns/1ps

module timer_tb;
    // 1. Declare signals
    reg clk, rst, load, enable;
    reg [15:0] value;
    wire done;
    
    // 2. Instantiate module under test
    wm_timer uut (
        .clk(clk),
        .rst(rst),
        .load(load),
        .enable(enable),
        .value(value),
        .done(done)
    );
    
    // 3. Clock generation
    always #5 clk = ~clk;  // 10ns period = 100MHz
    
    // 4. Test stimulus
    initial begin
        // Initialize
        clk = 0;
        rst = 1;
        load = 0;
        enable = 0;
        value = 0;
        
        // Test sequence
        #10 rst = 0;
        #10 load = 1; value = 16'd5;
        #10 load = 0; enable = 1;
        #100;
        
        $finish;
    end
    
    // 5. Waveform dump
    initial begin
        $dumpfile("sim/waves/timer_tb.vcd");
        $dumpvars(0, timer_tb);
    end
endmodule
```

### Running Simulations

**Script**: `tb/scripts/run_iverilog.sh`

```bash
#!/bin/bash

# Timer unit test
iverilog -o sim/timer_test src/timer/wm_timer.v tb/unit/timer_tb.v
vvp sim/timer_test
gtkwave sim/waves/timer_tb.vcd &

# Controller unit test
iverilog -o sim/controller_test src/controller/wm_controller.v tb/unit/controller_tb.v
vvp sim/controller_test
gtkwave sim/waves/controller_tb.vcd &

# System test
iverilog -o sim/system_test src/timer/wm_timer.v src/controller/wm_controller.v \
         src/top/wm_top.v tb/system/wm_system_tb.v
vvp sim/system_test
gtkwave sim/waves/wm_system_tb.vcd &
```

Make the script executable:
```bash
chmod +x tb/scripts/run_iverilog.sh
```

### Manual Simulation Commands

```bash
# Compile
iverilog -o sim/timer_test src/timer/wm_timer.v tb/unit/timer_tb.v

# Run simulation
vvp sim/timer_test

# View waveforms
gtkwave sim/waves/timer_tb.vcd
```

## Resources

### Verilog Learning Resources:
1. **Books**:
   - "Digital Design and Computer Architecture" by Harris & Harris
   - "Verilog HDL: A Guide to Digital Design and Synthesis" by Samir Palnitkar

2. **Online Tutorials**:
   - [ASIC World - Verilog Tutorial](http://www.asic-world.com/verilog/index.html)
   - [HDLBits - Verilog Practice](https://hdlbits.01xz.net/)
   - [Nandland - Verilog Tutorials](https://www.nandland.com/)

3. **FSM Design**:
   - Study Mealy vs Moore state machines
   - Best practices for FSM coding in Verilog
   - State encoding techniques (binary, one-hot, gray code)

### Washing Machine Controller References:
- Research real washing machine cycle sequences
- Study timing requirements for each phase
- Understand sensor and actuator specifications

## Quick Start Example

Let's implement the timer module first:

1. **Edit** `src/timer/wm_timer.v`:
```verilog
module wm_timer (
    input wire clk,
    input wire rst,
    input wire load,
    input wire enable,
    input wire [15:0] value,
    output reg done
);
    reg [15:0] counter;
    
    always @(posedge clk) begin
        if (rst) begin
            counter <= 16'd0;
            done <= 1'b0;
        end
        else if (load) begin
            counter <= value;
            done <= 1'b0;
        end
        else if (enable && counter > 0) begin
            counter <= counter - 1;
            done <= (counter == 16'd1);
        end
    end
endmodule
```

2. **Create** testbench `tb/unit/timer_tb.v`

3. **Run** simulation:
```bash
iverilog -o sim/timer_test src/timer/wm_timer.v tb/unit/timer_tb.v
vvp sim/timer_test
```

4. **Verify** output and iterate

## Tips for Success

1. **Start Simple**: Begin with the timer module, test thoroughly, then move to controller
2. **Test Incrementally**: Write tests for each module before integrating
3. **Use Waveforms**: Always visualize your signals with GTKWave
4. **Comment Your Code**: Document your design decisions
5. **Follow Coding Standards**: Use consistent naming (lowercase with underscores)
6. **Parameterize**: Make timing values configurable with parameters
7. **Synchronous Design**: Use synchronous resets and single clock domain
8. **Avoid Blocking Assignments**: Use non-blocking (<=) in sequential blocks

## Common Pitfalls to Avoid

- ❌ Mixing blocking and non-blocking assignments
- ❌ Inferred latches (incomplete if-else or case statements)
- ❌ Asynchronous resets (use synchronous for FPGA)
- ❌ Multiple clock domains without proper synchronization
- ❌ Combinational loops
- ❌ Not initializing signals in testbenches

## Next Steps

1. Review this guide thoroughly
2. Set up your development environment
3. Start with the timer module implementation
4. Create and run the timer testbench
5. Move on to the controller module
6. Integrate and test the complete system

## Getting Help

- Review simulation waveforms carefully
- Check for syntax errors with iverilog compiler messages
- Test modules individually before integration
- Use `$display()` statements for debugging
- Document issues and solutions as you progress

---

**Good luck with your Verilog washing machine controller project!** 🚀

Start with the timer module, test it thoroughly, and build up from there. Remember: digital design is iterative - design, code, test, debug, repeat!
