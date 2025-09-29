# Claude Code Configuration

## Project Permissions

### Allowed Operations
- Create, read, update, and delete files within this project directory
- Run common development commands:
  - `npm` commands (install, run, build, test, etc.)
  - `pytest` and other testing frameworks
  - `git add` and `git commit`
  - Linting tools (eslint, prettier, ruff, etc.)
  - `yarn`, `pnpm` package managers
  - Build tools (webpack, vite, etc.)
  - Development servers

### Require Confirmation For
- Deleting files outside temp/cache directories
- `git push` commands
- Modifying `.env` files or environment configuration
- Running `rm -rf` commands
- Installing global packages
- Modifying system-wide configurations

### Project Context
This is the AI Homework Guardian project - a Chrome extension and web dashboard for monitoring children's AI tool usage to help parents detect potential academic dishonesty.