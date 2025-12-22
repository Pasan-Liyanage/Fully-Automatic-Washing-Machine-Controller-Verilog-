# Quick Reference Card

Essential commands and code snippets for the Washing Machine Controller project.

## 📋 Quick Commands

### Compilation & Simulation
```bash
# Compile a single module
iverilog -o sim/output_file src/path/module.v tb/path/testbench.v

# Run simulation
vvp sim/output_file

# View waveform
gtkwave sim/waves/waveform.vcd

# Run all tests
./tb/scripts/run_iverilog.sh
```

### Project Navigation
```bash
# View project structure
tree -L 2

# Find all Verilog files
find . -name "*.v"

# Search for a pattern in Verilog files
grep -r "pattern" src/ tb/
```

### Git Commands
```bash
# Check status
git status

# Add and commit
git add src/timer/wm_timer.v
git commit -m "feat: Implement timer module"

# Push changes
git push origin main
```

## 🔧 Code Templates

### Module Template
```verilog
module module_name (
    input wire clk,
    input wire rst,
    input wire signal_in,
    output reg signal_out
);

    // Internal registers
    reg [7:0] internal_reg;
    
    // Sequential logic
    always @(posedge clk) begin
        if (rst) begin
            internal_reg <= 8'd0;
            signal_out <= 1'b0;
        end
        else begin
            // Your logic here
        end
    end

endmodule
```

### Testbench Template
```verilog
`timescale 1ns/1ps

module module_tb;

    // Testbench signals
    reg clk;
    reg rst;
    reg signal_in;
    wire signal_out;
    
    // Instantiate module under test
    module_name uut (
        .clk(clk),
        .rst(rst),
        .signal_in(signal_in),
        .signal_out(signal_out)
    );
    
    // Clock generation (10ns period = 100MHz)
    always #5 clk = ~clk;
    
    // Test stimulus
    initial begin
        // Initialize
        clk = 0;
        rst = 1;
        signal_in = 0;
        
        // Release reset
        #20 rst = 0;
        
        // Test sequence
        #10 signal_in = 1;
        #50 signal_in = 0;
        
        // Finish simulation
        #100 $finish;
    end
    
    // Waveform dump
    initial begin
        $dumpfile("sim/waves/module_tb.vcd");
        $dumpvars(0, module_tb);
    end
    
    // Monitoring (optional)
    initial begin
        $monitor("Time=%0t clk=%b rst=%b in=%b out=%b", 
                 $time, clk, rst, signal_in, signal_out);
    end

endmodule
```

### FSM Template (Two Always Blocks)
```verilog
// State encoding
localparam STATE_A = 2'b00;
localparam STATE_B = 2'b01;
localparam STATE_C = 2'b10;

// State registers
reg [1:0] current_state, next_state;

// State register (sequential)
always @(posedge clk) begin
    if (rst)
        current_state <= STATE_A;
    else
        current_state <= next_state;
end

// Next state logic (combinational)
always @(*) begin
    next_state = current_state; // Default: stay in current state
    
    case (current_state)
        STATE_A: begin
            if (condition)
                next_state = STATE_B;
        end
        
        STATE_B: begin
            if (condition)
                next_state = STATE_C;
        end
        
        STATE_C: begin
            next_state = STATE_A;
        end
        
        default: next_state = STATE_A;
    endcase
end

// Output logic (combinational)
always @(*) begin
    // Default outputs
    output_signal = 1'b0;
    
    case (current_state)
        STATE_A: output_signal = 1'b0;
        STATE_B: output_signal = 1'b1;
        STATE_C: output_signal = 1'b0;
    endcase
end
```

### Counter Template
```verilog
reg [15:0] counter;

always @(posedge clk) begin
    if (rst)
        counter <= 16'd0;
    else if (load)
        counter <= load_value;
    else if (enable && counter > 0)
        counter <= counter - 1;
end
```

## 🎯 Timer Module Specifications

```verilog
module wm_timer (
    input wire clk,           // System clock
    input wire rst,           // Synchronous reset
    input wire load,          // Load new value
    input wire enable,        // Enable countdown
    input wire [15:0] value,  // Value to load
    output reg done           // Done flag (counter = 0)
);
```

**Behavior:**
- Reset: `counter = 0`, `done = 0`
- Load: `counter = value`, `done = 0`
- Enable: Decrement counter, set `done` when counter reaches 0
- Hold: Keep counter value when enable = 0

## 🎛️ Controller Module Specifications

```verilog
module wm_controller (
    input wire clk,
    input wire rst,
    input wire start,
    input wire door_closed,
    input wire water_level_low,
    input wire water_level_high,
    input wire timer_done,
    
    output reg water_valve_in,
    output reg water_valve_out,
    output reg motor,
    output reg heater,
    output reg door_lock,
    output reg [2:0] state,
    output reg done
);
```

**States:**
```verilog
localparam IDLE  = 3'b000;
localparam FILL  = 3'b001;
localparam WASH  = 3'b010;
localparam RINSE = 3'b011;
localparam SPIN  = 3'b100;
localparam DONE  = 3'b101;
```

**State Transitions:**
- IDLE → FILL: `start && door_closed`
- FILL → WASH: `water_level_high`
- WASH → RINSE: `timer_done`
- RINSE → SPIN: `timer_done`
- SPIN → DONE: `timer_done`

**Outputs per State:**
- IDLE: All outputs 0
- FILL: `water_valve_in=1, door_lock=1`
- WASH: `motor=1, heater=1, door_lock=1`
- RINSE: `motor=1, water_valve_in=1, door_lock=1`
- SPIN: `motor=1, water_valve_out=1, door_lock=1`
- DONE: `done=1`

## 📊 Common Test Patterns

### Test Reset
```verilog
initial begin
    rst = 1;
    #20 rst = 0;
    // Continue testing...
end
```

### Test Load and Count
```verilog
initial begin
    clk = 0; rst = 1;
    #20 rst = 0;
    
    // Load value
    load = 1; value = 16'd10;
    #10 load = 0;
    
    // Enable countdown
    enable = 1;
    #200; // Wait for countdown
    
    if (done)
        $display("PASS: Timer completed");
    else
        $display("FAIL: Timer not done");
        
    $finish;
end
```

### Test State Machine
```verilog
initial begin
    clk = 0; rst = 1;
    start = 0; door_closed = 0;
    #20 rst = 0;
    
    // Start wash
    door_closed = 1;
    start = 1;
    #10 start = 0;
    
    // Check state
    #10;
    if (state == FILL)
        $display("PASS: Entered FILL state");
    else
        $display("FAIL: Wrong state");
        
    $finish;
end
```

## 🐛 Debug Helpers

### Display Current Values
```verilog
always @(posedge clk) begin
    $display("Time=%0t State=%b Counter=%d Done=%b", 
             $time, state, counter, done);
end
```

### Monitor Signal Changes
```verilog
initial begin
    $monitor("Time=%0t: state=%b out=%b", $time, state, output_signal);
end
```

### Assert Conditions
```verilog
// Simple assertion
if (condition)
    $display("PASS: Condition met");
else begin
    $display("FAIL: Condition not met");
    $finish;
end

// Assertion with stop
if (!condition) begin
    $display("ERROR at time %0t", $time);
    $stop;
end
```

## 📈 Waveform Analysis

### GTKWave Commands
```bash
# Open waveform
gtkwave sim/waves/timer_tb.vcd

# In GTKWave GUI:
# 1. Select module in SST (Signal Search Tree)
# 2. Select signals
# 3. Click "Append" or press F3
# 4. Adjust time scale: View → Zoom → Zoom Fit
# 5. Add markers: Edit → Insert Marker
```

### What to Look For:
- ✅ Clean clock signal (square wave)
- ✅ Reset pulse at beginning
- ✅ Proper state transitions (no glitches)
- ✅ Outputs change with correct timing
- ⚠️ No X (unknown) or Z (high-impedance) values
- ⚠️ No setup/hold time violations

## 🔍 Common Issues & Solutions

### Issue: Inferred Latch
```verilog
// WRONG - incomplete if statement
always @(*) begin
    if (condition)
        output = 1;
    // Missing else!
end

// CORRECT
always @(*) begin
    if (condition)
        output = 1;
    else
        output = 0;
end

// OR with default value
always @(*) begin
    output = 0; // Default
    if (condition)
        output = 1;
end
```

### Issue: Blocking vs Non-Blocking
```verilog
// WRONG - blocking in sequential
always @(posedge clk) begin
    a = b;
    c = a;  // Uses NEW value of a
end

// CORRECT - non-blocking in sequential
always @(posedge clk) begin
    a <= b;
    c <= a; // Uses OLD value of a
end
```

### Issue: Multiple Drivers
```verilog
// WRONG
always @(*) signal = a;
always @(*) signal = b;

// CORRECT
always @(*) signal = (select) ? a : b;
```

## 📝 Coding Standards

### Naming Conventions
- Modules: `module_name` (lowercase with underscore)
- Signals: `signal_name` (lowercase with underscore)
- Parameters: `PARAM_NAME` (uppercase)
- Active-low signals: `signal_n` (suffix with _n)

### Comments
```verilog
// Single-line comment for brief notes

/* Multi-line comment
   for longer explanations
   or documentation */
   
// Section headers
//=====================================
// Timer Module
//=====================================
```

### Parameter Usage
```verilog
// Define parameters at top of module
parameter CLK_FREQ = 100_000_000;  // 100 MHz
parameter COUNTER_WIDTH = 16;

// Use parameters in code
reg [COUNTER_WIDTH-1:0] counter;
```

## ⚡ Performance Tips

1. **Minimize logic depth** - Avoid long combinational chains
2. **Register outputs** - Pipeline for better timing
3. **Use parameters** - Make designs configurable
4. **Synchronous reset** - Better for FPGA implementation
5. **One clock domain** - Avoid clock domain crossing if possible

## 📚 Quick Links

- [Full Getting Started Guide](GETTING_STARTED.md)
- [Development Workflow](DEVELOPMENT.md)
- [Test Matrix](docs/testplan/test_matrix.md)
- [Icarus Verilog Manual](http://iverilog.icarus.com/documentation.html)

---

**Pro Tip:** Keep this file open in a separate terminal window for quick reference while coding!
