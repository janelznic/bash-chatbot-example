#!/bin/bash

# Chatbot with Anthropic API
# Usage: ./chatbot.sh

CONFIG_FILE="config.yaml"

# Check if config file exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: Configuration file '$CONFIG_FILE' not found!"
    echo "Please create config.yaml with required settings."
    exit 1
fi

# Check dependencies
if ! command -v yq &> /dev/null; then
    echo "Error: yq is not installed. Install it using:"
    echo "  sudo wget -qO /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64"
    echo "  sudo chmod +x /usr/local/bin/yq"
    exit 1
fi

if ! command -v jq &> /dev/null; then
    echo "Error: jq is not installed. Install it using: sudo apt-get install jq"
    exit 1
fi

if ! command -v curl &> /dev/null; then
    echo "Error: curl is not installed. Install it using: sudo apt-get install curl"
    exit 1
fi

# Load configuration from YAML
API_KEY=$(yq eval '.API_KEY' "$CONFIG_FILE")
API_URL=$(yq eval '.API_URL' "$CONFIG_FILE")
MODEL=$(yq eval '.MODEL' "$CONFIG_FILE")
MAX_TOKENS=$(yq eval '.MAX_TOKENS' "$CONFIG_FILE")
HISTORY_FILE=$(yq eval '.HISTORY_FILE' "$CONFIG_FILE")

# Validate configuration
if [ "$API_KEY" = "null" ] || [ -z "$API_KEY" ]; then
    echo "Error: API_KEY not found in config.yaml"
    exit 1
fi

if [ "$API_URL" = "null" ] || [ -z "$API_URL" ]; then
    echo "Error: API_URL not found in config.yaml"
    exit 1
fi

if [ "$MODEL" = "null" ] || [ -z "$MODEL" ]; then
    echo "Error: MODEL not found in config.yaml"
    exit 1
fi

if [ "$MAX_TOKENS" = "null" ] || [ -z "$MAX_TOKENS" ]; then
    MAX_TOKENS=1024
fi

if [ "$HISTORY_FILE" = "null" ] || [ -z "$HISTORY_FILE" ]; then
    HISTORY_FILE="/tmp/chatbot_history_$"
fi

# Initialize history
echo "[]" > "$HISTORY_FILE"

# Function to clear screen and show history
show_history() {
    clear
    echo "================================"
    echo "   CHATBOT - Anthropic Claude"
    echo "================================"
    echo ""
    
    # Load and display history
    local messages=$(cat "$HISTORY_FILE")
    local len=$(echo "$messages" | jq 'length')
    
    for ((i=0; i<len; i++)); do
        local role=$(echo "$messages" | jq -r ".[$i].role")
        local content=$(echo "$messages" | jq -r ".[$i].content")
        
        if [ "$role" = "user" ]; then
            echo -e "\033[1;34mYou:\033[0m $content"
        else
            echo -e "\033[1;32mClaude:\033[0m $content"
        fi
        echo ""
    done
    
    echo "--------------------------------"
}

# Function to add message to history
add_to_history() {
    local role=$1
    local content=$2
    local messages=$(cat "$HISTORY_FILE")
    
    # Escape quotes in content
    content=$(echo "$content" | sed 's/"/\\"/g' | sed 's/$/\\n/' | tr -d '\n' | sed 's/\\n$//')
    
    # Add new message
    echo "$messages" | jq ". += [{\"role\": \"$role\", \"content\": \"$content\"}]" > "$HISTORY_FILE"
}

# Function to call Anthropic API
call_api() {
    local user_message=$1
    local messages=$(cat "$HISTORY_FILE")
    
    # Prepare JSON request
    local json_data=$(jq -n \
        --arg model "$MODEL" \
        --arg max_tokens "$MAX_TOKENS" \
        --argjson messages "$messages" \
        '{
            model: $model,
            max_tokens: ($max_tokens | tonumber),
            messages: $messages
        }')
    
    # Call API
    local response=$(curl -s "$API_URL" \
        -H "content-type: application/json" \
        -H "x-api-key: $API_KEY" \
        -H "anthropic-version: 2023-06-01" \
        -d "$json_data")
    
    # Extract response
    local assistant_message=$(echo "$response" | jq -r '.content[0].text // "Error: Failed to get response"')
    
    # Check for error
    if echo "$response" | jq -e '.error' > /dev/null 2>&1; then
        local error_msg=$(echo "$response" | jq -r '.error.message')
        echo "API Error: $error_msg"
        return 1
    fi
    
    echo "$assistant_message"
}

# Main loop
echo "Starting chatbot..."
echo "Loading configuration from $CONFIG_FILE..."
sleep 1

while true; do
    show_history
    
    # User input
    echo -n "Enter message (or 'exit' to quit): "
    read -r user_input
    
    # Check for exit
    if [ "$user_input" = "exit" ] || [ "$user_input" = "quit" ]; then
        echo "Shutting down chatbot..."
        exit 0
    fi
    
    # Check empty input
    if [ -z "$user_input" ]; then
        continue
    fi
    
    # Add message to history
    add_to_history "user" "$user_input"
    
    # Show "loading"
    show_history
    echo -e "\033[1;32mClaude:\033[0m Thinking..."
    
    # Call API
    response=$(call_api "$user_input")
    
    if [ $? -eq 0 ]; then
        # Add response to history
        add_to_history "assistant" "$response"
    else
        echo "Failed to get response. Please try again."
        sleep 2
    fi
done
