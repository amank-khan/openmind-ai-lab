# BNB Smart Contract Audit

Private workspace for defensive Solidity review and authorized bug-bounty research on BNB Smart Chain.

## Scope and safety

- Audit only contracts you own or targets explicitly included in a bug-bounty program.
- Follow each program's rules, exclusions, rate limits, and disclosure policy.
- Use local tests or a local fork for proof-of-concept validation.
- Do not attempt private-key recovery, wallet access, theft, denial of service, or destructive testing against live assets.
- Treat automated findings as hypotheses; manually verify impact and exploitability.

## Toolchain

- Foundry: forge, cast, anvil
- Slither: static analysis for Solidity
- Python 3: helper scripts and report automation

## Start in GitHub Codespaces

1. Open this repository on GitHub.
2. Select **Code → Codespaces → Create codespace on main**.
3. Wait for the devcontainer setup to finish.
4. Verify:

```bash
forge --version
cast --version
anvil --version
slither --version
```

If setup was interrupted, rerun:

```bash
bash .devcontainer/setup.sh
```

## Project layout

```text
.
├── .devcontainer/
├── contracts/
├── src/
├── test/
├── script/
├── reports/
├── foundry.toml
└── slither.config.json
```

Create working directories when needed; Git does not track empty directories.

## Typical workflow

1. Record the target address, chain ID, source URL, program scope, and commit/block reference.
2. Obtain verified source code or a permitted local source snapshot.
3. Run Slither and review each finding manually.
4. Write a minimal Foundry test that reproduces the suspected issue locally.
5. Validate severity, preconditions, impact, and remediation.
6. Submit a concise report through the program's approved channel.

## BNB Smart Chain

- Mainnet chain ID: **56**
- Testnet chain ID: **97**

Never put RPC credentials, API keys, private keys, or wallet seed phrases in source files. Use Codespaces Secrets or environment variables.
