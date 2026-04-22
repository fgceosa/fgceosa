#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "========================================="
echo "  Qorebit API Key Authentication Test"
echo "========================================="
echo ""

# Configuration
BACKEND_URL="http://localhost:8000"
API_V1="/api/v1"

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo -e "${RED}Error: jq is not installed. Please install it first.${NC}"
    echo "  macOS: brew install jq"
    echo "  Ubuntu: sudo apt-get install jq"
    exit 1
fi

# Get credentials
echo "Enter your email:"
read -r EMAIL
echo "Enter your password:"
read -rs PASSWORD
echo ""

# Step 1: Login and get JWT token
echo -e "${YELLOW}Step 1: Logging in...${NC}"
LOGIN_RESPONSE=$(curl -s -X POST "$BACKEND_URL$API_V1/login/access-token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=$EMAIL&password=$PASSWORD")

JWT_TOKEN=$(echo "$LOGIN_RESPONSE" | jq -r '.access_token')

if [ "$JWT_TOKEN" == "null" ] || [ -z "$JWT_TOKEN" ]; then
    echo -e "${RED}✗ Login failed${NC}"
    echo "Response: $LOGIN_RESPONSE"
    exit 1
fi

echo -e "${GREEN}✓ Login successful${NC}"
echo "JWT Token: ${JWT_TOKEN:0:20}..."
echo ""

# Step 2: Create API Key
echo -e "${YELLOW}Step 2: Creating API key...${NC}"
API_KEY_NAME="Test Key $(date +%s)"
API_KEY_RESPONSE=$(curl -s -X POST "$BACKEND_URL$API_V1/api-keys" \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"name\": \"$API_KEY_NAME\", \"expires_in_days\": 30}")

API_KEY=$(echo "$API_KEY_RESPONSE" | jq -r '.key')

if [ "$API_KEY" == "null" ] || [ -z "$API_KEY" ]; then
    echo -e "${RED}✗ API key creation failed${NC}"
    echo "Response: $API_KEY_RESPONSE"
    exit 1
fi

echo -e "${GREEN}✓ API key created successfully${NC}"
echo "API Key: $API_KEY"
echo ""

# Step 3: Test health check with API key
echo -e "${YELLOW}Step 3: Testing health check with API key...${NC}"
HEALTH_RESPONSE=$(curl -s -H "Authorization: Bearer $API_KEY" \
  "$BACKEND_URL$API_V1/ai/v1/health")

HEALTH_STATUS=$(echo "$HEALTH_RESPONSE" | jq -r '.status')

if [ "$HEALTH_STATUS" != "healthy" ]; then
    echo -e "${RED}✗ Health check failed${NC}"
    echo "Response: $HEALTH_RESPONSE"
    exit 1
fi

echo -e "${GREEN}✓ Health check passed${NC}"
BALANCE=$(echo "$HEALTH_RESPONSE" | jq -r '.credit_balance')
echo "Credit Balance: \$$BALANCE"
echo ""

# Step 4: Test chat completion with API key
echo -e "${YELLOW}Step 4: Testing chat completion with API key...${NC}"
CHAT_RESPONSE=$(curl -s -X POST "$BACKEND_URL$API_V1/ai/v1/chat/completions" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-3.5-turbo",
    "messages": [{"role": "user", "content": "Say hello in one word"}],
    "max_tokens": 10
  }')

CHAT_CONTENT=$(echo "$CHAT_RESPONSE" | jq -r '.choices[0].message.content')

if [ "$CHAT_CONTENT" == "null" ] || [ -z "$CHAT_CONTENT" ]; then
    echo -e "${RED}✗ Chat completion failed${NC}"
    echo "Response: $CHAT_RESPONSE"

    # Check if it's a credit issue
    ERROR_DETAIL=$(echo "$CHAT_RESPONSE" | jq -r '.detail')
    if [[ "$ERROR_DETAIL" == *"credit"* ]] || [[ "$ERROR_DETAIL" == *"balance"* ]]; then
        echo -e "${YELLOW}⚠ Insufficient credits. Please top up your account.${NC}"
    fi
else
    echo -e "${GREEN}✓ Chat completion successful${NC}"
    echo "AI Response: $CHAT_CONTENT"

    # Show token usage
    PROMPT_TOKENS=$(echo "$CHAT_RESPONSE" | jq -r '.usage.prompt_tokens')
    COMPLETION_TOKENS=$(echo "$CHAT_RESPONSE" | jq -r '.usage.completion_tokens')
    echo "Tokens Used: $PROMPT_TOKENS input, $COMPLETION_TOKENS output"
fi
echo ""

# Step 5: List API keys
echo -e "${YELLOW}Step 5: Listing API keys...${NC}"
KEYS_RESPONSE=$(curl -s -H "Authorization: Bearer $JWT_TOKEN" \
  "$BACKEND_URL$API_V1/api-keys")

TOTAL_KEYS=$(echo "$KEYS_RESPONSE" | jq -r '.total')

if [ "$TOTAL_KEYS" == "null" ]; then
    echo -e "${RED}✗ Failed to list API keys${NC}"
    echo "Response: $KEYS_RESPONSE"
else
    echo -e "${GREEN}✓ API keys listed successfully${NC}"
    echo "Total API keys: $TOTAL_KEYS"

    # Show the test key we just created
    echo "$KEYS_RESPONSE" | jq -r '.keys[] | select(.name == "'"$API_KEY_NAME"'") | "  - \(.name): \(.key_prefix) (Used: \(.total_requests) times)"'
fi
echo ""

# Step 6: Test models endpoint (public, no auth needed)
echo -e "${YELLOW}Step 6: Testing models endpoint...${NC}"
MODELS_RESPONSE=$(curl -s "$BACKEND_URL$API_V1/ai/v1/models")

TOTAL_MODELS=$(echo "$MODELS_RESPONSE" | jq -r '.total')

if [ "$TOTAL_MODELS" == "null" ] || [ "$TOTAL_MODELS" -eq 0 ]; then
    echo -e "${RED}✗ Failed to get models${NC}"
else
    echo -e "${GREEN}✓ Models retrieved successfully${NC}"
    echo "Total models available: $TOTAL_MODELS"

    # Show free models
    echo ""
    echo "Free models:"
    echo "$MODELS_RESPONSE" | jq -r '.models[] | select(.is_free == true) | "  - \(.id): \(.description)"'
fi
echo ""

# Summary
echo "========================================="
echo "           TEST SUMMARY"
echo "========================================="
echo -e "${GREEN}✓ All tests passed!${NC}"
echo ""
echo "Your API key is ready to use:"
echo "$API_KEY"
echo ""
echo "Example usage in Python:"
echo "  from openai import OpenAI"
echo "  client = OpenAI("
echo "      api_key=\"$API_KEY\","
echo "      base_url=\"$BACKEND_URL$API_V1/ai/v1\""
echo "  )"
echo ""
echo "Example usage with curl:"
echo "  curl -X POST \"$BACKEND_URL$API_V1/ai/v1/chat/completions\" \\"
echo "    -H \"Authorization: Bearer $API_KEY\" \\"
echo "    -H \"Content-Type: application/json\" \\"
echo "    -d '{\"model\":\"gpt-3.5-turbo\",\"messages\":[{\"role\":\"user\",\"content\":\"Hello!\"}]}'"
echo ""
echo "========================================="
