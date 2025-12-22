# Test Matrix - Washing Machine Controller

This document outlines the comprehensive test plan for the washing machine controller project.

## Test Hierarchy

```
Test Plan
├── Unit Tests
│   ├── Timer Module Tests
│   └── Controller Module Tests
├── Integration Tests
│   └── Top-level Module Tests
└── System Tests
    └── Complete Wash Cycle Tests
```

## 1. Timer Module Tests

**Test File**: `tb/unit/timer_tb.v`

| Test ID | Test Case | Input Conditions | Expected Output | Priority |
|---------|-----------|------------------|-----------------|----------|
| TM-001 | Reset Test | rst=1, any inputs | counter=0, done=0 | High |
| TM-002 | Load Value | load=1, value=100 | counter=100, done=0 | High |
| TM-003 | Countdown | enable=1, counter=5 | counter decrements to 0 | High |
| TM-004 | Done Signal | counter reaches 0 | done=1 | High |
| TM-005 | Hold at Zero | counter=0, enable=1 | counter=0, done=1 | Medium |
| TM-006 | Load While Counting | counting, then load=1 | new value loaded | Medium |
| TM-007 | Disable While Counting | enable=0 during count | counter holds value | Medium |
| TM-008 | Boundary - Max Value | load 16'hFFFF | counts down from max | Low |
| TM-009 | Boundary - Zero Load | load 16'h0000 | done=1 immediately | Low |
| TM-010 | Multiple Cycles | load→count→load→count | works correctly both times | Medium |

### Timer Test Sequence Example

```verilog
// TM-003: Countdown Test
initial begin
    rst = 1;
    #20 rst = 0;
    
    // Load value 5
    load = 1;
    value = 16'd5;
    #10 load = 0;
    
    // Enable countdown
    enable = 1;
    
    // Wait and verify
    #10 assert(counter == 4);
    #10 assert(counter == 3);
    #10 assert(counter == 2);
    #10 assert(counter == 1);
    #10 assert(counter == 0);
    #10 assert(done == 1);
    
    $display("TM-003: PASS");
end
```

## 2. Controller Module Tests

**Test File**: `tb/unit/controller_tb.v`

### 2.1 State Transition Tests

| Test ID | Test Case | Input Conditions | Expected State Transition | Priority |
|---------|-----------|------------------|---------------------------|----------|
| CT-001 | Initial State | rst=1 | IDLE | High |
| CT-002 | Start Wash | start=1, door_closed=1 | IDLE → FILL | High |
| CT-003 | Water Fill Complete | water_level_high=1 | FILL → WASH | High |
| CT-004 | Wash Complete | timer_done=1 | WASH → RINSE | High |
| CT-005 | Rinse Complete | timer_done=1 | RINSE → SPIN | High |
| CT-006 | Spin Complete | timer_done=1 | SPIN → DONE | High |
| CT-007 | Cycle Complete | state=DONE | done=1 | High |
| CT-008 | Door Open During Idle | start=1, door_closed=0 | Stay in IDLE | High |
| CT-009 | Reset During Cycle | rst=1 during WASH | Return to IDLE | Medium |

### 2.2 Output Control Tests

| Test ID | Test Case | State | Expected Outputs | Priority |
|---------|-----------|-------|------------------|----------|
| CO-001 | Idle State Outputs | IDLE | All outputs = 0 | High |
| CO-002 | Fill Water | FILL | water_valve_in=1 | High |
| CO-003 | Wash Operation | WASH | motor=1, heater=1 | High |
| CO-004 | Rinse Operation | RINSE | motor=1, water_valve_in=1 | High |
| CO-005 | Spin Cycle | SPIN | motor=1, water_valve_out=1 | High |
| CO-006 | Door Lock Active | FILL to SPIN | door_lock=1 | High |
| CO-007 | Door Lock Release | DONE | door_lock=0 | Medium |
| CO-008 | Drain Water | SPIN | water_valve_out=1 | Medium |

### 2.3 Safety and Error Tests

| Test ID | Test Case | Condition | Expected Behavior | Priority |
|---------|-----------|-----------|-------------------|----------|
| CS-001 | Overflow Protection | water_level stays high | Safety mechanism active | High |
| CS-002 | Door Open Safety | Door opens during cycle | Emergency stop | High |
| CS-003 | Motor Interlock | Multiple states | Motor controlled correctly | Medium |
| CS-004 | Valve Conflict | Both valves | Never both active | High |

## 3. Top-Level Integration Tests

**Test File**: `tb/system/wm_system_tb.v`

| Test ID | Test Case | Description | Expected Result | Priority |
|---------|-----------|-------------|-----------------|----------|
| IT-001 | Timer-Controller Link | Controller loads timer | Timer counts correctly | High |
| IT-002 | State-Timer Sync | Each state has timer | Proper timing for each phase | High |
| IT-003 | Signal Propagation | Inputs → Outputs | Correct end-to-end behavior | High |
| IT-004 | Clock Distribution | Single clock domain | All modules synchronized | High |
| IT-005 | Reset Propagation | Global reset | All modules reset | Medium |

## 4. System-Level Tests

**Test File**: `tb/system/wm_system_tb.v`

### 4.1 Complete Wash Cycles

| Test ID | Test Case | Cycle Type | Duration | Expected Behavior | Priority |
|---------|-----------|------------|----------|-------------------|----------|
| ST-001 | Normal Wash | Full cycle | ~All phases | Complete successfully | High |
| ST-002 | Quick Wash | Reduced time | Shorter | All states visited | Medium |
| ST-003 | Heavy Duty | Extended wash | Longer wash phase | Longer timing | Low |

### 4.2 Timing Requirements

| Phase | Minimum Time | Normal Time | Maximum Time | Tolerance |
|-------|-------------|-------------|--------------|-----------|
| FILL | 10 cycles | 50 cycles | 100 cycles | ±5% |
| WASH | 50 cycles | 200 cycles | 500 cycles | ±10% |
| RINSE | 30 cycles | 100 cycles | 200 cycles | ±5% |
| SPIN | 20 cycles | 80 cycles | 150 cycles | ±5% |

### 4.3 Realistic Scenarios

| Test ID | Scenario | Description | Expected Outcome | Priority |
|---------|----------|-------------|------------------|----------|
| SR-001 | Normal Operation | User starts wash, completes | Successful completion | High |
| SR-002 | Pause and Resume | User pauses mid-cycle | Resumes correctly | Medium |
| SR-003 | Power Cycle | Reset during operation | Safe restart | Medium |
| SR-004 | Sensor Glitch | Brief sensor fluctuation | System handles gracefully | Low |
| SR-005 | Back-to-Back Cycles | Multiple washes in sequence | Each cycle independent | Low |

## 5. Coverage Goals

### Statement Coverage
- Target: 100% of all executable statements
- Critical paths must be tested

### Branch Coverage
- Target: 100% of all conditional branches
- All if-else and case branches tested

### FSM Coverage
- Target: 100% state coverage
- Target: 100% transition coverage
- Test all valid transitions
- Test invalid transition handling

### Toggle Coverage
- All inputs toggled 0→1 and 1→0
- All outputs verified to toggle correctly

## 6. Test Execution Plan

### Phase 1: Unit Testing (Week 1-2)
1. Implement timer module
2. Run timer tests (TM-001 to TM-010)
3. Achieve 100% pass rate
4. Implement controller module
5. Run controller tests (CT-001 to CT-009, CO-001 to CO-008)
6. Achieve 100% pass rate

### Phase 2: Integration Testing (Week 2-3)
1. Implement top-level module
2. Run integration tests (IT-001 to IT-005)
3. Debug any integration issues
4. Verify signal connectivity

### Phase 3: System Testing (Week 3-4)
1. Run complete wash cycle tests
2. Verify timing requirements
3. Test realistic scenarios
4. Performance validation

### Phase 4: Regression Testing (Ongoing)
- Re-run all tests after any code change
- Maintain test pass rate at 100%
- Update tests for new features

## 7. Test Automation

### Continuous Testing Script

```bash
#!/bin/bash
# run_all_tests.sh

PASS=0
FAIL=0

run_test() {
    local test_name=$1
    local src_files=$2
    local tb_file=$3
    
    echo "Running $test_name..."
    
    # Compile
    if iverilog -o "sim/$test_name" $src_files "$tb_file"; then
        # Simulate
        if vvp "sim/$test_name"; then
            ((PASS++))
            echo "✓ $test_name PASSED"
        else
            ((FAIL++))
            echo "✗ $test_name FAILED (simulation)"
        fi
    else
        ((FAIL++))
        echo "✗ $test_name FAILED (compilation)"
    fi
}

# Unit tests
run_test "timer_test" "src/timer/wm_timer.v" "tb/unit/timer_tb.v"
run_test "controller_test" "src/controller/wm_controller.v" "tb/unit/controller_tb.v"

# Integration tests - use explicit file paths
SRC_FILES="src/timer/wm_timer.v src/controller/wm_controller.v src/top/wm_top.v"
run_test "system_test" "$SRC_FILES" "tb/system/wm_system_tb.v"

echo ""
echo "========================================="
echo "Test Results: $PASS passed, $FAIL failed"
echo "========================================="

# Exit with failure if any tests failed
exit $FAIL
```

## 8. Test Reporting Template

### Test Run Report

```
Test Run Date: YYYY-MM-DD
Tester: [Name]
Version: [Git commit hash]

Unit Tests:
  Timer Module: [X/10] passed
  Controller Module: [X/17] passed

Integration Tests: [X/5] passed

System Tests: [X/5] passed

Total: [X/37] passed

Issues Found:
1. [Description]
2. [Description]

Notes:
- [Any observations]
```

## 9. Acceptance Criteria

All tests must meet these criteria before sign-off:

- [ ] All unit tests pass (100%)
- [ ] All integration tests pass (100%)
- [ ] All system tests pass (100%)
- [ ] Code coverage > 95%
- [ ] No critical bugs outstanding
- [ ] All timing requirements met
- [ ] Documentation complete
- [ ] Waveforms reviewed and verified

## 10. Test Data Management

### Input Stimuli Files
```
tb/data/
  ├── normal_cycle.txt      # Standard wash cycle inputs
  ├── quick_wash.txt        # Quick wash inputs
  └── stress_test.txt       # Edge case inputs
```

### Expected Output Files
```
tb/expected/
  ├── timer_expected.txt
  ├── controller_expected.txt
  └── system_expected.txt
```

### Comparison Scripts
```verilog
// In testbench
initial begin
    $readmemh("tb/data/inputs.txt", input_array);
    $readmemh("tb/expected/outputs.txt", expected_array);
    // Compare results
end
```

## 11. Debugging Checklist

When a test fails:

- [ ] Check syntax errors in compilation output
- [ ] Review waveform for unexpected signals
- [ ] Verify testbench stimulus is correct
- [ ] Check for timing violations
- [ ] Verify reset behavior
- [ ] Check for X or Z values
- [ ] Review state transitions in FSM
- [ ] Verify timing parameters
- [ ] Check for race conditions
- [ ] Review recent code changes

## 12. Maintenance

This test plan should be updated when:

- New features are added
- New test cases are identified
- Bugs are found and fixed
- Design requirements change

**Version History**:
- v1.0 - Initial test plan created
- v1.1 - Added safety tests
- v1.2 - Added system scenarios

---

**Remember**: Good testing is the foundation of reliable hardware design. Test early, test often, test thoroughly!
