## ADDED Requirements

### Requirement: Cloud-init provisions SSH keys from DigitalOcean
The system SHALL use cloud-init to inject the user's SSH public key (provided during droplet creation) into the `dev` user's `~/.ssh/authorized_keys`.

#### Scenario: SSH key injected on first boot
- **WHEN** a droplet is created with an SSH key selected in DigitalOcean
- **THEN** that key appears in `/home/dev/.ssh/authorized_keys` and the user can SSH in immediately

### Requirement: First-login Claude API key prompt
The system SHALL prompt for the Anthropic API key on the first interactive SSH login. The prompt SHALL store the key in `~/.claude/.credentials` with permissions `600`.

#### Scenario: First login prompts for API key
- **WHEN** the `dev` user SSH-connects for the first time
- **THEN** the shell displays a prompt asking for the Anthropic API key

#### Scenario: API key stored securely
- **WHEN** the user enters a valid API key at the prompt
- **THEN** the key is written to `~/.claude/.credentials` with file permissions `600` and exported as `ANTHROPIC_API_KEY` in the shell profile

#### Scenario: Subsequent logins skip the prompt
- **WHEN** the `dev` user SSH-connects after the API key is already configured
- **THEN** no API key prompt appears

### Requirement: First-login git identity prompt
The system SHALL prompt for git user name and email on first login if not already configured.

#### Scenario: Git identity configured on first login
- **WHEN** the user enters their name and email at the prompt
- **THEN** `git config --global user.name` and `git config --global user.email` are set to the provided values

### Requirement: Workspace directory created
The system SHALL create a `~/projects` directory as the default workspace for cloned repositories.

#### Scenario: Projects directory exists
- **WHEN** the `dev` user logs in
- **THEN** `~/projects` exists and is owned by the `dev` user
