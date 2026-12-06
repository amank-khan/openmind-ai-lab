#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <contract-address>" >&2
  exit 1
fi

ADDRESS="$1"
if [[ ! "$ADDRESS" =~ ^0x[0-9a-fA-F]{40}$ ]]; then
  echo "Error: address must be a 20-byte EVM address (0x + 40 hex characters)." >&2
  exit 1
fi

: "${BNB_RPC_URL:?Set BNB_RPC_URL first, for example: export BNB_RPC_URL=https://bsc-dataseed.binance.org/}"

CHAIN_ID="$(cast chain-id --rpc-url "$BNB_RPC_URL")"
if [[ "$CHAIN_ID" != "56" ]]; then
  echo "Error: expected BNB Chain mainnet (56), received chain ID $CHAIN_ID." >&2
  exit 1
fi

CODE="$(cast code "$ADDRESS" --rpc-url "$BNB_RPC_URL")"
if [[ "$CODE" == "0x" || -z "$CODE" ]]; then
  echo "No runtime bytecode found at $ADDRESS on BNB mainnet."
  echo "This may be an EOA, an unused address, or a contract on another network."
  exit 2
fi

HEX_LENGTH=$(("${#CODE}" - 2))
BYTE_LENGTH=$((HEX_LENGTH / 2))
CODE_HASH="$(cast keccak "$CODE")"
BALANCE="$(cast balance "$ADDRESS" --ether --rpc-url "$BNB_RPC_URL")"

IMPL_SLOT="0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc"
BEACON_SLOT="0xa3f0ad74e5423aebfd80d3ef4346578335a9a72aeaee59ff6cb3582b35133d50"
ADMIN_SLOT="0xb53127684a568b3173ae13b9f8a6016e01900000000000000000000000000000"

read_slot() {
  cast storage "$ADDRESS" "$1" --rpc-url "$BNB_RPC_URL" 2>/dev/null || true
}

word_to_address() {
  local word="$1"
  local tail="${word: -40}"
  if [[ "$tail" =~ ^0{40}$ ]]; then
    echo "not set"
  else
    echo "0x$tail"
  fi
}

IMPL_WORD="$(read_slot "$IMPL_SLOT")"
BEACON_WORD="$(read_slot "$BEACON_SLOT")"
ADMIN_WORD="$(read_slot "$ADMIN_SLOT")"

echo "=== BNB Smart Chain contract inspection (read-only) ==="
echo "Address:          $ADDRESS"
echo "Chain ID:         $CHAIN_ID"
echo "Runtime bytecode: $BYTE_LENGTH bytes"
echo "Bytecode hash:    $CODE_HASH"
echo "Native balance:   $BALANCE BNB"
echo "EIP-1967 impl:    $(word_to_address "$IMPL_WORD")"
echo "EIP-1967 beacon:  $(word_to_address "$BEACON_WORD")"
echo "EIP-1967 admin:   $(word_to_address "$ADMIN_WORD")"
echo
echo "Note: empty EIP-1967 slots do not rule out custom proxies, diamonds, or other delegation patterns."
echo "This script only reads public chain data; it does not send transactions."
