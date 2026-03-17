#!/bin/bash
# Create Overstory Python module structure

set -euo pipefail

OVERSTORY_HOME="${HOME}/claude-tools/overstory"
MODULE_DIR="${OVERSTORY_HOME}/overstory"

echo "📦 Creating Overstory Python module..."

mkdir -p "${MODULE_DIR}"/{cli,core,agents,orchestration,utils}

# Create __init__.py files
touch "${MODULE_DIR}/__init__.py"
touch "${MODULE_DIR}/cli/__init__.py"
touch "${MODULE_DIR}/core/__init__.py"
touch "${MODULE_DIR}/agents/__init__.py"
touch "${MODULE_DIR}/orchestration/__init__.py"
touch "${MODULE_DIR}/utils/__init__.py"

# Create CLI module
cat > "${MODULE_DIR}/cli/__init__.py" << 'EOF'
"""Overstory CLI interface"""

def main():
    """CLI entry point"""
    import sys
    import argparse
    from pathlib import Path

    parser = argparse.ArgumentParser(description="Overstory - Multi-agent orchestrator")
    parser.add_argument("--version", action="store_true", help="Show version")
    parser.add_argument("--config", default=str(Path.home() / ".overstory" / "config.yaml"))

    args = parser.parse_args()

    if args.version:
        print("Overstory v1.0")
        sys.exit(0)

    print(f"Overstory initialized with config: {args.config}")

if __name__ == "__main__":
    main()
EOF

# Create core orchestration module
cat > "${MODULE_DIR}/orchestration/orchestrator.py" << 'EOF'
"""Core orchestration engine for multi-agent coordination"""

import json
import asyncio
from pathlib import Path
from typing import Dict, List, Any, Optional
from dataclasses import dataclass, asdict
from datetime import datetime

@dataclass
class AgentTask:
    """Represents a task for an agent"""
    id: str
    agent_name: str
    description: str
    prompt: str
    priority: int = 0
    timeout: int = 300
    created_at: str = None

    def __post_init__(self):
        if not self.created_at:
            self.created_at = datetime.utcnow().isoformat()

class Orchestrator:
    """Main orchestration engine"""

    def __init__(self, config_path: Optional[str] = None):
        self.config_path = Path(config_path) if config_path else Path.home() / ".overstory" / "config.yaml"
        self.tasks: Dict[str, AgentTask] = {}
        self.results: Dict[str, Any] = {}
        self.state_dir = Path.home() / ".overstory" / "projects"
        self.state_dir.mkdir(parents=True, exist_ok=True)

    def add_task(self, agent_name: str, description: str, prompt: str, priority: int = 0) -> str:
        """Add a task for an agent"""
        task_id = f"{agent_name}_{len(self.tasks)}"
        task = AgentTask(
            id=task_id,
            agent_name=agent_name,
            description=description,
            prompt=prompt,
            priority=priority
        )
        self.tasks[task_id] = task
        return task_id

    def get_tasks_for_agent(self, agent_name: str) -> List[AgentTask]:
        """Get all pending tasks for an agent"""
        return [t for t in self.tasks.values() if t.agent_name == agent_name]

    def save_state(self, project_name: str) -> Path:
        """Save orchestrator state to disk"""
        state = {
            "tasks": {k: asdict(v) for k, v in self.tasks.items()},
            "results": self.results,
            "timestamp": datetime.utcnow().isoformat()
        }
        state_file = self.state_dir / f"{project_name}_state.json"
        with open(state_file, "w") as f:
            json.dump(state, f, indent=2)
        return state_file

    def load_state(self, project_name: str) -> Dict[str, Any]:
        """Load orchestrator state from disk"""
        state_file = self.state_dir / f"{project_name}_state.json"
        if state_file.exists():
            with open(state_file, "r") as f:
                return json.load(f)
        return {"tasks": {}, "results": {}}
EOF

# Create entry point
cat > "${MODULE_DIR}/__main__.py" << 'EOF'
"""Overstory main entry point"""

from .cli import main

if __name__ == "__main__":
    main()
EOF

echo "✅ Overstory module created at: ${MODULE_DIR}"
