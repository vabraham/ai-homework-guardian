#!/bin/bash

# Post-create script to install Claude Code

set -e

echo "Installing Claude Code CLI..."
npm install -g @anthropic-ai/claude-code

echo "Claude Code installed successfully!"
echo "Run 'claude --version' to verify."