#!/bin/bash
# Run tests for CFD solver

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test results
PASSED=0
FAILED=0

# Function to run a test
run_test() {
    local test_name=$1
    local test_dir=$2
    local expected_result=$3
    
    echo -e "${YELLOW}Running test: $test_name${NC}"
    
    cd $test_dir
    
    # Run the test
    if ../../bin/cfd_solver input.yaml > test.log 2>&1; then
        # Check results
        if [ -f "check_results.py" ]; then
            if python check_results.py; then
                echo -e "${GREEN}✓ $test_name passed${NC}"
                ((PASSED++))
            else
                echo -e "${RED}✗ $test_name failed (incorrect results)${NC}"
                ((FAILED++))
                tail -20 test.log
            fi
        else
            echo -e "${GREEN}✓ $test_name completed${NC}"
            ((PASSED++))
        fi
    else
        echo -e "${RED}✗ $test_name failed (solver error)${NC}"
        ((FAILED++))
        tail -20 test.log
    fi
    
    cd - > /dev/null
}

# Main test execution
echo "Starting CFD Solver Test Suite"
echo "=============================="

# Unit tests (if compiled)
if [ -f "unit_tests/test_mesh" ]; then
    echo -e "${YELLOW}Running unit tests...${NC}"
    ./unit_tests/test_mesh
    ./unit_tests/test_solver
    ./unit_tests/test_boundary
fi

# Verification cases
echo -e "\n${YELLOW}Running verification cases...${NC}"

# Lid-driven cavity
run_test "Lid-driven cavity (Re=100)" "verification_cases/lid_driven_cavity" "pass"

# Channel flow
run_test "Channel flow" "verification_cases/channel_flow" "pass"

# Taylor-Green vortex
run_test "Taylor-Green vortex" "verification_cases/taylor_green_vortex" "pass"

# Summary
echo -e "\n=============================="
echo -e "Test Summary:"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
echo "=============================="

# Exit with appropriate code
if [ $FAILED -eq 0 ]; then
    exit 0
else
    exit 1
fi