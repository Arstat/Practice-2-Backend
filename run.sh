#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# API Base URL
BASE_URL="http://localhost:3000"

# Global token variable
TOKEN=""

# Function to login and get token
login() {
  echo -e "${YELLOW}[LOGIN] Authenticating...${NC}"
  LOGIN_RESPONSE=$(curl -s -X POST ${BASE_URL}/login \
    -H "Content-Type: application/json" \
    -d '{"username": "user1", "password": "password123"}')
  
  TOKEN=$(echo $LOGIN_RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)
  
  if [ -z "$TOKEN" ]; then
    echo -e "${RED}ERROR: Failed to get token${NC}"
    echo -e "${GREEN}Response:${NC} $LOGIN_RESPONSE\n"
    return 1
  fi
  
  echo -e "${GREEN}✓ Login successful${NC}"
  echo -e "Token: ${TOKEN:0:50}...\n"
  return 0
}

# Test 1: Login
test_login() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 1: Login with Valid Credentials${NC}"
  echo -e "${BLUE}========================================${NC}"
  login
}

# Test 2: Check balance
test_balance() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 2: Check Account Balance${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  if [ -z "$TOKEN" ]; then
    login || return 1
  fi
  
  echo -e "${YELLOW}GET ${BASE_URL}/balance${NC}"
  RESPONSE=$(curl -s -X GET ${BASE_URL}/balance \
    -H "Authorization: Bearer $TOKEN")
  echo -e "${GREEN}Response:${NC} $RESPONSE\n"
}

# Test 3: Deposit
test_deposit() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 3: Deposit Money${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  if [ -z "$TOKEN" ]; then
    login || return 1
  fi
  
  echo -e "${CYAN}Enter deposit amount:${NC} "
  read AMOUNT
  
  echo -e "${YELLOW}POST ${BASE_URL}/deposit${NC}"
  RESPONSE=$(curl -s -X POST ${BASE_URL}/deposit \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"amount\": $AMOUNT}")
  echo -e "${GREEN}Response:${NC} $RESPONSE\n"
}

# Test 4: Withdraw
test_withdraw() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 4: Withdraw Money${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  if [ -z "$TOKEN" ]; then
    login || return 1
  fi
  
  echo -e "${CYAN}Enter withdrawal amount:${NC} "
  read AMOUNT
  
  echo -e "${YELLOW}POST ${BASE_URL}/withdraw${NC}"
  RESPONSE=$(curl -s -X POST ${BASE_URL}/withdraw \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "{\"amount\": $AMOUNT}")
  echo -e "${GREEN}Response:${NC} $RESPONSE\n"
}

# Test 5: Insufficient balance
test_insufficient_balance() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 5: Insufficient Balance Test${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  if [ -z "$TOKEN" ]; then
    login || return 1
  fi
  
  echo -e "${YELLOW}POST ${BASE_URL}/withdraw (attempting \$999999)${NC}"
  RESPONSE=$(curl -s -X POST ${BASE_URL}/withdraw \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{"amount": 999999}')
  echo -e "${GREEN}Response:${NC} $RESPONSE\n"
}

# Test 6: Invalid token
test_invalid_token() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 6: Invalid Token Test${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  echo -e "${YELLOW}GET ${BASE_URL}/balance (with invalid token)${NC}"
  RESPONSE=$(curl -s -X GET ${BASE_URL}/balance \
    -H "Authorization: Bearer invalid_token_123456")
  echo -e "${GREEN}Response:${NC} $RESPONSE\n"
}

# Test 7: Missing token
test_missing_token() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 7: Missing Token Test${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  echo -e "${YELLOW}GET ${BASE_URL}/balance (without token)${NC}"
  RESPONSE=$(curl -s -X GET ${BASE_URL}/balance)
  echo -e "${GREEN}Response:${NC} $RESPONSE\n"
}

# Test 8: Invalid credentials
test_invalid_credentials() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 8: Invalid Credentials Test${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  echo -e "${YELLOW}POST ${BASE_URL}/login (with wrong password)${NC}"
  RESPONSE=$(curl -s -X POST ${BASE_URL}/login \
    -H "Content-Type: application/json" \
    -d '{"username": "user1", "password": "wrongpassword"}')
  echo -e "${GREEN}Response:${NC} $RESPONSE\n"
}

# Test 9: Full workflow
test_full_workflow() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 9: Full Banking Workflow${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  login || return 1
  sleep 1
  
  echo -e "\n${YELLOW}Step 1: Check initial balance${NC}"
  RESPONSE=$(curl -s -X GET ${BASE_URL}/balance \
    -H "Authorization: Bearer $TOKEN")
  echo -e "${GREEN}Response:${NC} $RESPONSE"
  sleep 1
  
  echo -e "\n${YELLOW}Step 2: Deposit \$250${NC}"
  RESPONSE=$(curl -s -X POST ${BASE_URL}/deposit \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{"amount": 250}')
  echo -e "${GREEN}Response:${NC} $RESPONSE"
  sleep 1
  
  echo -e "\n${YELLOW}Step 3: Check balance after deposit${NC}"
  RESPONSE=$(curl -s -X GET ${BASE_URL}/balance \
    -H "Authorization: Bearer $TOKEN")
  echo -e "${GREEN}Response:${NC} $RESPONSE"
  sleep 1
  
  echo -e "\n${YELLOW}Step 4: Withdraw \$150${NC}"
  RESPONSE=$(curl -s -X POST ${BASE_URL}/withdraw \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{"amount": 150}')
  echo -e "${GREEN}Response:${NC} $RESPONSE"
  sleep 1
  
  echo -e "\n${YELLOW}Step 5: Check final balance${NC}"
  RESPONSE=$(curl -s -X GET ${BASE_URL}/balance \
    -H "Authorization: Bearer $TOKEN")
  echo -e "${GREEN}Response:${NC} $RESPONSE\n"
}

# Test 10: All security tests
test_all_security() {
  echo -e "\n${BLUE}========================================${NC}"
  echo -e "${BLUE}TEST 10: All Security Tests${NC}"
  echo -e "${BLUE}========================================${NC}"
  
  test_invalid_token
  sleep 1
  test_missing_token
  sleep 1
  test_invalid_credentials
  sleep 1
  test_insufficient_balance
}

# Display menu
show_menu() {
  echo -e "\n${CYAN}========================================${NC}"
  echo -e "${CYAN}   Banking API Test Menu${NC}"
  echo -e "${CYAN}========================================${NC}"
  echo -e "${GREEN}1.${NC}  Login and get JWT token"
  echo -e "${GREEN}2.${NC}  Check account balance"
  echo -e "${GREEN}3.${NC}  Deposit money (custom amount)"
  echo -e "${GREEN}4.${NC}  Withdraw money (custom amount)"
  echo -e "${GREEN}5.${NC}  Test insufficient balance"
  echo -e "${GREEN}6.${NC}  Test invalid token"
  echo -e "${GREEN}7.${NC}  Test missing token"
  echo -e "${GREEN}8.${NC}  Test invalid credentials"
  echo -e "${GREEN}9.${NC}  Run full banking workflow"
  echo -e "${GREEN}10.${NC} Run all security tests"
  echo -e "${GREEN}11.${NC} Run all tests (1-10)"
  echo -e "${RED}0.${NC}  Exit"
  echo -e "${CYAN}========================================${NC}"
}

# Main loop
main() {
  echo -e "${BLUE}"
  echo "╔════════════════════════════════════════╗"
  echo "║   Banking API Interactive Test Suite  ║"
  echo "╚════════════════════════════════════════╝"
  echo -e "${NC}"
  
  while true; do
    show_menu
    echo -e -n "${YELLOW}Enter your choice [0-11]:${NC} "
    read CHOICE
    
    case $CHOICE in
      1) test_login ;;
      2) test_balance ;;
      3) test_deposit ;;
      4) test_withdraw ;;
      5) test_insufficient_balance ;;
      6) test_invalid_token ;;
      7) test_missing_token ;;
      8) test_invalid_credentials ;;
      9) test_full_workflow ;;
      10) test_all_security ;;
      11)
        test_login
        sleep 1
        test_balance
        sleep 1
        test_deposit
        sleep 1
        test_withdraw
        sleep 1
        test_insufficient_balance
        sleep 1
        test_invalid_token
        sleep 1
        test_missing_token
        sleep 1
        test_invalid_credentials
        ;;
      0)
        echo -e "\n${GREEN}Goodbye!${NC}\n"
        exit 0
        ;;
      *)
        echo -e "\n${RED}Invalid choice. Please enter a number between 0 and 11.${NC}"
        ;;
    esac
    
    echo -e "\n${YELLOW}Press Enter to continue...${NC}"
    read
  done
}

# Run main
main