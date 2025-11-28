# Bash Chatbot with Anthropic Claude API

A simple, interactive command-line chatbot written in Bash that connects to the Anthropic Claude API. This chatbot provides a clean terminal interface with conversation history and colored output.

## Features

- 💬 Interactive chat interface in terminal
- 📜 Full conversation history display
- 🎨 Color-coded messages (blue for user, green for Claude)
- ⚙️ YAML-based configuration
- 🔄 Real-time API communication
- 🚀 Lightweight and fast

## Requirements

The following packages must be installed on your Debian/Ubuntu system:

- `curl` - for API requests
- `jq` - for JSON parsing
- `yq` - for YAML configuration parsing
- `bash` 4.0 or higher

## Installation

### 1. Install Dependencies

```bash
# Update package list
sudo apt-get update

# Install curl and jq
sudo apt-get install curl jq

# Install yq (YAML parser)
sudo wget -qO /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64
sudo chmod +x /usr/local/bin/yq
```

### 2. Clone Repository

```bash
git clone https://github.com/janelznic/bash-chatbot-example.git
cd bash-chatbot-example
```

### 3. Configure the Chatbot

```bash
# Copy example configuration
cp config-example.yaml config.yaml

# Edit configuration with your API key
nano config.yaml
```

Update the following fields in `config.yaml`:

```yaml
API_KEY: "your-anthropic-api-key-here"
API_URL: "https://api.anthropic.com/v1/messages"
MODEL: "claude-sonnet-4-20250514"
MAX_TOKENS: 1024
HISTORY_FILE: "chat_history.json"
```

### 4. Make Script Executable

```bash
chmod +x chatbot.sh
```

## Usage

### Starting the Chatbot

```bash
./chatbot.sh
```

### Basic Commands

- Type your message and press `Enter` to send
- Type `exit` or `quit` to close the chatbot
- Conversation history is displayed above the input prompt

### Example Session

```
================================
   CHATBOT - Anthropic Claude
================================

You: Hello! How are you?

Claude: Hello! I'm doing well, thank you for asking. How can I help you today?

--------------------------------
Enter message (or 'exit' to quit): _
```

## Configuration Options

All configuration is stored in `config.yaml`:

| Parameter | Description | Example |
|-----------|-------------|---------|
| `API_KEY` | Your Anthropic API key | `sk-ant-api03-...` |
| `API_URL` | Anthropic API endpoint | `https://api.anthropic.com/v1/messages` |
| `MODEL` | Claude model to use | `claude-sonnet-4-20250514` |
| `MAX_TOKENS` | Maximum tokens in response | `1024` |
| `HISTORY_FILE` | Path to conversation history file | `chat_history.json` |

### Available Claude Models

- `claude-sonnet-4-20250514` - Balanced performance and cost
- `claude-opus-4-20250514` - Highest capability
- `claude-haiku-4-5-20251001` - Fastest and most cost-effective

## Security Notes

⚠️ **Important Security Practices:**

1. **Never commit `config.yaml` to version control**
   ```bash
   # Add to .gitignore
   echo "config.yaml" >> .gitignore
   ```

2. **Keep your API key private**
   - Don't share your `config.yaml` file
   - Don't expose your API key in screenshots or logs

3. **Set proper file permissions**
   ```bash
   chmod 600 config.yaml
   ```

## Troubleshooting

### "Error: yq is not installed"
Install yq using the commands in the Installation section.

### "Error: API_KEY not found in config.yaml"
Make sure you've copied `config-example.yaml` to `config.yaml` and added your API key.

### "API Error: authentication_error"
Check that your API key is correct and has not expired.

### "Failed to get response"
- Verify your internet connection
- Check that the API URL is correct
- Ensure your API key has sufficient credits

## File Structure

```
bash-chatbot-example/
├── chatbot.sh              # Main chatbot script
├── config-example.yaml     # Example configuration file
├── config.yaml            # Your configuration (gitignored)
├── chat_history.json      # Conversation history (auto-generated)
└── README.md              # This file
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Author

**Jan Elznic**
- Website: [https://janelznic.cz](https://janelznic.cz)
- Email: jan@elznic.com
- GitHub: [https://github.com/janelznic](https://github.com/janelznic)

## Repository

[https://github.com/janelznic/bash-chatbot-example](https://github.com/janelznic/bash-chatbot-example)

---

**Note:** This chatbot requires an active Anthropic API key. You can obtain one by signing up at [https://console.anthropic.com](https://console.anthropic.com).
