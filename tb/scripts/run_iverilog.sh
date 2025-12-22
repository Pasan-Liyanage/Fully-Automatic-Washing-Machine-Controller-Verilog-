#!/bin/bash
set -euo pipefail

# Washing Machine Controller - Simulation Script
# This script compiles and runs Verilog simulations using Icarus Verilog

# Colors for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Directories
SRC_DIR="src"
TB_DIR="tb"
SIM_DIR="sim"

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}  Washing Machine Controller Simulation${NC}"
echo -e "${BLUE}================================================${NC}\n"

# Create directories if they don't exist
mkdir -p "${SIM_DIR}/logs"
mkdir -p "${SIM_DIR}/waves"

# Function to run a test
run_test() {
    local test_name=$1
    local src_files=$2
    local tb_file=$3
    
    echo -e "${YELLOW}Running ${test_name}...${NC}"
    
    # Compile
    iverilog -o "${SIM_DIR}/${test_name}_test" $src_files "$tb_file" 2>&1 | tee "${SIM_DIR}/logs/${test_name}_compile.log"
    if [ ${PIPESTATUS[0]} -eq 0 ]; then
        echo -e "${GREEN}  ✓ Compilation successful${NC}"
        
        # Simulate
        vvp "${SIM_DIR}/${test_name}_test" 2>&1 | tee "${SIM_DIR}/logs/${test_name}_sim.log"
        if [ ${PIPESTATUS[0]} -eq 0 ]; then
            echo -e "${GREEN}  ✓ Simulation successful${NC}"
            
            # Check if VCD file was generated
            if [ -f "${SIM_DIR}/waves/${test_name}_tb.vcd" ]; then
                echo -e "${GREEN}  ✓ Waveform generated: ${SIM_DIR}/waves/${test_name}_tb.vcd${NC}"
            fi
            echo ""
            return 0
        else
            echo -e "${RED}  ✗ Simulation failed - check ${SIM_DIR}/logs/${test_name}_sim.log${NC}\n"
            return 1
        fi
    else
        echo -e "${RED}  ✗ Compilation failed - check ${SIM_DIR}/logs/${test_name}_compile.log${NC}\n"
        return 1
    fi
}

# Check if source files exist
check_file() {
    local file=$1
    if [ ! -f "$file" ]; then
        echo -e "${YELLOW}  ⚠ Warning: $file not found or empty${NC}"
        return 1
    fi
    
    # Check if file is empty
    if [ ! -s "$file" ]; then
        echo -e "${YELLOW}  ⚠ Warning: $file is empty${NC}"
        return 1
    fi
    
    return 0
}

# Track test results
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Timer Module Test
echo -e "${BLUE}--- Unit Tests ---${NC}"
if check_file "${SRC_DIR}/timer/wm_timer.v" && check_file "${TB_DIR}/unit/timer_tb.v"; then
    ((TOTAL_TESTS++))
    if run_test "timer" "${SRC_DIR}/timer/wm_timer.v" "${TB_DIR}/unit/timer_tb.v"; then
        ((PASSED_TESTS++))
    else
        ((FAILED_TESTS++))
    fi
else
    echo -e "${YELLOW}Skipping timer test - files not ready${NC}\n"
fi

# Controller Module Test
if check_file "${SRC_DIR}/controller/wm_controller.v" && check_file "${TB_DIR}/unit/controller_tb.v"; then
    ((TOTAL_TESTS++))
    if run_test "controller" "${SRC_DIR}/controller/wm_controller.v" "${TB_DIR}/unit/controller_tb.v"; then
        ((PASSED_TESTS++))
    else
        ((FAILED_TESTS++))
    fi
else
    echo -e "${YELLOW}Skipping controller test - files not ready${NC}\n"
fi

# System Integration Test
echo -e "${BLUE}--- System Tests ---${NC}"
if check_file "${SRC_DIR}/timer/wm_timer.v" && \
   check_file "${SRC_DIR}/controller/wm_controller.v" && \
   check_file "${SRC_DIR}/top/wm_top.v" && \
   check_file "${TB_DIR}/system/wm_system_tb.v"; then
    ((TOTAL_TESTS++))
    SRC_FILES="${SRC_DIR}/timer/wm_timer.v ${SRC_DIR}/controller/wm_controller.v ${SRC_DIR}/top/wm_top.v"
    if run_test "system" "$SRC_FILES" "${TB_DIR}/system/wm_system_tb.v"; then
        ((PASSED_TESTS++))
    else
        ((FAILED_TESTS++))
    fi
else
    echo -e "${YELLOW}Skipping system test - files not ready${NC}\n"
fi

# Print Summary
echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}  Test Summary${NC}"
echo -e "${BLUE}================================================${NC}"
echo -e "Total Tests:  ${TOTAL_TESTS}"
echo -e "${GREEN}Passed:       ${PASSED_TESTS}${NC}"
if [ $FAILED_TESTS -gt 0 ]; then
    echo -e "${RED}Failed:       ${FAILED_TESTS}${NC}"
fi
echo ""

# Show how to view waveforms
if [ $PASSED_TESTS -gt 0 ]; then
    echo -e "${BLUE}To view waveforms:${NC}"
    
    if [ -f "${SIM_DIR}/waves/timer_tb.vcd" ]; then
        echo -e "  gtkwave ${SIM_DIR}/waves/timer_tb.vcd"
    fi
    
    if [ -f "${SIM_DIR}/waves/controller_tb.vcd" ]; then
        echo -e "  gtkwave ${SIM_DIR}/waves/controller_tb.vcd"
    fi
    
    if [ -f "${SIM_DIR}/waves/system_tb.vcd" ]; then
        echo -e "  gtkwave ${SIM_DIR}/waves/system_tb.vcd"
    fi
    
    echo ""
fi

# Exit with appropriate code
if [ $FAILED_TESTS -gt 0 ]; then
    exit 1
else
    exit 0
fi
