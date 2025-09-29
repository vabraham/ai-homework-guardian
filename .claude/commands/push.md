---
allowed-tools: Bash(git add:*), Bash(git status:*), Bash(git commit:*), Bash(git push:*)
description: Create a git commit and push to remote
---

## Context

- Current git status: !`git status`
- Current git diff: !`git diff HEAD`
- Recent commits for style reference: !`git log --oneline -5`
- Current branch: !`git branch --show-current`

## Your task

1. Review the staged and unstaged changes
2. Create a commit following conventional commit format (feat:, fix:, docs:, etc.)
3. Write a clear, concise commit message
4. Include the 🤖 Generated with Claude Code footer
5. Push the commit to the remote repository

## Important notes

- Before pushing, verify the current branch is correct
- If pushing to main/master, warn the user and confirm it's intentional
- If the push fails (e.g., due to diverged history), explain the error and suggest solutions