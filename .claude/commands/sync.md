---
allowed-tools: Bash(git checkout:*), Bash(git pull:*), Bash(git status:*), Bash(git stash:*)
description: Switch to main branch and pull latest remote changes
---

## Context

- Current branch: !`git rev-parse --abbrev-ref HEAD`
- Git status: !`git status --short`
- Command arguments: {{ARGS}}

## Your task

Switch to the main branch and pull the latest changes from remote.

### Steps:

1. **Check for uncommitted changes:**
   - Run `git status --short` to check for uncommitted changes
   - If there are uncommitted changes:
     - Warn the user
     - Ask if they want to:
       - Commit changes first
       - Stash changes (recommended)
       - Discard changes (dangerous)
       - Cancel operation
   - If user chooses stash: Run `git stash push -m "Auto-stash before sync"`

2. **Switch to main branch:**
   - Run `git checkout main`
   - If checkout fails, show error and suggest solutions

3. **Pull latest changes:**
   - Run `git pull origin main`
   - If pull fails due to conflicts, show error and guidance
   - Show summary of changes pulled

4. **Restore stashed changes (if applicable):**
   - If changes were stashed in step 1, ask user if they want to apply stash
   - If yes: Run `git stash pop`
   - Handle any conflicts that arise

5. **Confirm success:**
   - Show current branch
   - Show latest commit on main
   - Show if there are any changes between local and remote

### Error Handling:

- If not in a git repository, explain the error
- If main branch doesn't exist, suggest alternatives (master, develop)
- If no remote configured, explain how to add one
- If network issues, provide helpful troubleshooting

### Output:

Provide clear feedback at each step:
- "Checking for uncommitted changes..."
- "Switching to main branch..."
- "Pulling latest changes..."
- "✅ Successfully synced with remote. Now on main branch at commit [hash]"