---
allowed-tools: Bash(git add:*), Bash(git status:*), Bash(git commit:*)
description: Create a git commit with conventional commit format (optional: provide custom message)
---

## Context

- Current git status: !`git status`
- Current git diff: !`git diff HEAD`
- Recent commits for style reference: !`git log --oneline -5`
- Command arguments: {{ARGS}}

## Your task

**If a custom commit message was provided in the arguments:**
1. Review the staged and unstaged changes
2. Use the provided commit message as-is
3. Add files to staging if needed
4. Create the commit with the provided message
5. Include the 🤖 Generated with Claude Code footer

**If no commit message was provided:**
1. Review the staged and unstaged changes
2. Create a commit following conventional commit format (feat:, fix:, docs:, etc.)
3. Write a clear, concise commit message based on the changes
4. Include the 🤖 Generated with Claude Code footer