#!/usr/bin/env bash
set -euo pipefail
echo "[1/3] Installing Foundry..."
if [[ ! -x "$HOME/.foundry/bin/forge" ]]; then
  curl -L https://foundry.paradigm.xyz | bash
fi
"$HOME/.foundry/bin/foundryup"
if ! grep -q 'HOME/.foundry/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.foundry/bin:$PATH"' >> "$HOME/.bashrc"
fi
export PATH="$HOME/.foundry/bin:$PATH"
echo "[2/3] Installing Slither in an isolated Python virtual environment..."
python3 -m venv "$HOME/.venvs/slither"
"$HOME/.venvs/slither/bin/python" -m pip install --upgrade pip
"$HOME/.venvs/slither/bin/pip" install --upgrade slither-analyzer
if ! grep -q 'venvs/slither/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.venvs/slither/bin:$PATH"' >> "$HOME/.bashrc"
fi
echo "[3/3] Verifying tools..."
forge --version
cast --version
anvil --version
"$HOME/.venvs/slither/bin/slither" --version
echo "Setup complete. Reopen the terminal if PATH changes are not visible."
