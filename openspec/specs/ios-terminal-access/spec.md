## ADDED Requirements

### Requirement: SSH server optimized for mobile connections
The system SHALL configure sshd with `ClientAliveInterval 60` and `ClientAliveCountMax 3` to detect and handle dropped mobile connections gracefully.

#### Scenario: Idle connection stays alive
- **WHEN** an iOS terminal app maintains an SSH session with no input for 2 minutes
- **THEN** the connection remains open due to keep-alive packets

#### Scenario: Dropped connection detected
- **WHEN** an iOS terminal app loses network connectivity for more than 3 minutes
- **THEN** the server detects the dead connection and cleans up the session

### Requirement: MOTD displays quick-start guide
The system SHALL display a Message of the Day (MOTD) on SSH login that shows the droplet status, available tools, and common Claude commands.

#### Scenario: MOTD shown on login
- **WHEN** the `dev` user SSH-connects to the droplet
- **THEN** the terminal displays a concise quick-start guide including: Claude version, Node version, how to start a project (`cd ~/projects && git clone <repo> && cd <repo> && claude`), and the `update-claude` alias

### Requirement: Shell aliases for common operations
The system SHALL provide shell aliases: `update-claude` (updates Claude Code CLI), `c` (shortcut for `claude`), and `projects` (cd to ~/projects).

#### Scenario: Update Claude alias works
- **WHEN** the user runs `update-claude`
- **THEN** npm updates the global `@anthropic-ai/claude-code` package

#### Scenario: Claude shortcut alias works
- **WHEN** the user runs `c`
- **THEN** the `claude` CLI is invoked

### Requirement: Tmux auto-attach on login
The system SHALL configure the shell to automatically attach to an existing tmux session named `main` or create one if it doesn't exist.

#### Scenario: New tmux session on first login
- **WHEN** the `dev` user SSH-connects and no tmux session exists
- **THEN** a new tmux session named `main` is created and attached

#### Scenario: Reattach to existing session
- **WHEN** the `dev` user SSH-connects and a tmux session named `main` already exists
- **THEN** the user is attached to the existing `main` session with all previous work intact
