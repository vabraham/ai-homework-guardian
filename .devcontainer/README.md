# Claude Code Development Container

This devcontainer provides a secure, isolated environment for developing the AI Homework Guard project with Claude Code.

## Features

- **Node.js 20** with npm pre-installed
- **Claude Code CLI** globally available
- **Security firewall** restricting network access to trusted domains
- **ZSH with Oh My Zsh** for an enhanced terminal experience
- **Git, fzf, vim, nano** and other essential dev tools
- **Session persistence** - your command history and settings are preserved

## Getting Started

### Prerequisites

1. Install [Visual Studio Code](https://code.visualstudio.com/)
2. Install the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
3. Install [Docker Desktop](https://www.docker.com/products/docker-desktop)

### Opening the DevContainer

1. Open this project in VS Code
2. When prompted, click **"Reopen in Container"**
   - Or use Command Palette (Cmd/Ctrl+Shift+P) → "Dev Containers: Reopen in Container"
3. Wait for the container to build (first time takes a few minutes)
4. Once ready, you'll have a terminal inside the container

### Using Claude Code

Inside the devcontainer, Claude Code is already installed:

```bash
# Start Claude Code normally
claude

# Or skip permissions for automated workflows (use with caution!)
claude --dangerously-skip-permissions
```

## Security Features

### Firewall Protection

The container includes a custom firewall (`init-firewall.sh`) that:

- ✅ **Allows**: Anthropic API, GitHub, npm registry, DNS, SSH
- ❌ **Blocks**: All other outbound connections
- 🔒 **Protects**: Against unauthorized data exfiltration

### Safe Usage of `--dangerously-skip-permissions`

The firewall makes it safer to use `--dangerously-skip-permissions` by:

1. **Isolating** Claude Code from your host system
2. **Restricting** network access to whitelisted domains only
3. **Preventing** connections to arbitrary external servers

**Important**: Even with these protections, only use `--dangerously-skip-permissions` with trusted code.

## Customization

### Adding Network Access

If you need to access additional domains, edit `.devcontainer/init-firewall.sh`:

```bash
# Example: Allow access to a specific IP range
iptables -A OUTPUT -d 1.2.3.0/24 -j ACCEPT
```

### Adding VS Code Extensions

Edit `.devcontainer/devcontainer.json` to add extensions:

```json
"extensions": [
  "dbaeumer.vscode-eslint",
  "esbenp.prettier-vscode",
  "your-extension-here"
]
```

### Changing Node.js Version

Edit `.devcontainer/devcontainer.json` features:

```json
"ghcr.io/devcontainers/features/node:1": {
  "version": "18"  // or "latest"
}
```

## Project Structure

```
.devcontainer/
├── devcontainer.json    # Container configuration
├── Dockerfile           # Container image definition
├── init-firewall.sh     # Firewall security rules
└── README.md           # This file
```

## Troubleshooting

### Container won't start

```bash
# Rebuild the container
# In VS Code: Cmd/Ctrl+Shift+P → "Dev Containers: Rebuild Container"
```

### Network access issues

```bash
# Inside container, check firewall rules
sudo iptables -L -v -n

# Test DNS
nslookup github.com

# Test connectivity
ping -c 3 github.com
```

### Claude Code authentication

Your `.claude` directory is mounted from your host machine, so authentication persists between container sessions.

```bash
# If needed, re-authenticate
claude login
```

## Benefits

- **Consistent environment** across your team
- **Security isolation** from your host system
- **Easy onboarding** for new developers
- **Safe automation** with `--dangerously-skip-permissions`
- **No host pollution** - dependencies stay in the container

## Related Resources

- [Claude Code Documentation](https://docs.anthropic.com/en/docs/claude-code)
- [VS Code DevContainers](https://code.visualstudio.com/docs/devcontainers/containers)
- [Claude Code Devcontainer Reference](https://github.com/anthropics/claude-code/tree/main/.devcontainer)

## Security Warning

⚠️ **Only use this devcontainer with trusted repositories.** While the firewall provides substantial protections, it cannot prevent malicious code from exfiltrating credentials through allowed network channels if you use `--dangerously-skip-permissions`.

For untrusted code:
- Use normal Claude Code (without `--dangerously-skip-permissions`)
- Review the code manually first
- Use additional security measures like read-only mounts