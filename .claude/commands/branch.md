---
allowed-tools: Bash(git checkout:*), Bash(git branch:*), Bash(git status:*)
description: Create a new git branch with standardized naming (e.g., /branch Add Login Feature)
---

## Context

- Current branch: !`git rev-parse --abbrev-ref HEAD`
- Git status: !`git status --short`
- Command arguments: {{ARGS}}

## Your task

Create a new git branch with a standardized name based on the provided arguments.

### Standardization Rules:

1. **Detect branch type from first word (case-insensitive):**
   - "add" / "create" / "implement" → `feature/`
   - "fix" / "bug" / "resolve" → `fix/`
   - "update" / "modify" / "change" / "refactor" → `chore/`
   - "docs" / "documentation" → `docs/`
   - "test" / "testing" → `test/`
   - Default (if no match) → `feature/`

2. **Standardize the rest of the branch name:**
   - Convert to lowercase
   - Replace spaces with hyphens
   - Remove special characters (keep only letters, numbers, hyphens)
   - Remove the type keyword from the branch name
   - Trim any leading/trailing hyphens

3. **Examples:**
   - "Add Login Feature" → `feature/login-feature`
   - "Fix authentication bug" → `fix/authentication-bug`
   - "Update documentation" → `docs/documentation`
   - "Refactor user service" → `chore/user-service`
   - "Login Feature" (no keyword) → `feature/login-feature`

### Steps:

1. **Check for uncommitted changes:**
   - If there are uncommitted changes, warn the user and ask if they want to proceed
   - Consider suggesting `git stash` if needed

2. **Standardize the branch name** following the rules above

3. **Check if branch already exists:**
   - Run `git branch --list <branch-name>` to check
   - If exists, inform user and suggest adding a suffix (e.g., `-v2`) or different name

4. **Create and checkout the new branch:**
   - Run `git checkout -b <standardized-branch-name>`

5. **Confirm success:**
   - Show the new branch name
   - Show current branch status

### Error Handling:

- If no arguments provided, explain usage and examples
- If branch creation fails, show the error and suggest solutions
- Handle edge cases (empty string, only special characters, etc.)