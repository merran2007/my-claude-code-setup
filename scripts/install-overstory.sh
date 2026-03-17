#!/bin/bash
# Install and configure Overstory - Multi-agent orchestrator for Claude Code

set -euo pipefail

OVERSTORY_HOME="${HOME}/claude-tools/overstory"
VENV_DIR="${OVERSTORY_HOME}/.venv"

echo "🔄 Installing Overstory..."

# Create directory structure
mkdir -p "${OVERSTORY_HOME}"
mkdir -p "${HOME}/.overstory/projects"
mkdir -p "${HOME}/.overstory/logs"

# Create Python virtual environment
python3 -m venv "${VENV_DIR}"
source "${VENV_DIR}/bin/activate"

# Install Overstory and dependencies
pip install --upgrade pip setuptools wheel
pip install pydantic pyyaml requests python-dotenv

# Create overstory CLI wrapper
cat > "${HOME}/.local/bin/overstory" << 'EOF'
#!/bin/bash
source "${HOME}/claude-tools/overstory/.venv/bin/activate"
exec python3 -m overstory.cli "$@"
EOF

chmod +x "${HOME}/.local/bin/overstory"

# Create configuration template
cat > "${HOME}/.overstory/config.yaml" << 'EOF'
# Overstory Configuration
# Global settings for multi-agent orchestration

orchestrator:
  name: "Claude Trading Bot Arena"
  version: "1.0"
  timezone: "UTC"

logging:
  level: "INFO"
  dir: "${HOME}/.overstory/logs"
  max_files: 10

agents:
  timeout: 300
  retry_attempts: 3
  retry_delay: 5

coordinator:
  heartbeat_interval: 30
  state_dir: "${HOME}/.overstory/projects"
EOF

echo "✅ Overstory installed at: ${OVERSTORY_HOME}"
echo "📁 Configuration at: ${HOME}/.overstory/config.yaml"
echo "📊 Project state stored in: ${HOME}/.overstory/projects"
echo ""
echo "Next steps:"
echo "1. Add project-specific orchestration config"
echo "2. Use: overstory init <project-name>"
echo "3. Run: overstory start <project-config.yaml>"
