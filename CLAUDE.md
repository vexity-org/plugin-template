# Vexity Plugin Development

This repository is a Vexity community plugin. Follow the requirements below when building or modifying this plugin.

## Plugin Standard

A Vexity plugin is a self-contained package that extends the Vexity agent with new protocol capabilities. The agent loads plugins at runtime, registers their ABIs, actions, deployments, and strategies, then uses them to compile user intents into executable Weiroll scripts.

## Required Structure

```
├── plugin.json              # Plugin manifest (REQUIRED)
├── abis/                    # ABI descriptors (REQUIRED if actions reference contracts)
│   └── <contract-name>.json
├── actions/                 # Action descriptors (REQUIRED — at least one)
│   └── <action-name>.json
├── deployments/             # Per-chain contract addresses (REQUIRED if plugin has contracts)
│   └── <chain-name>.json
├── strategies/              # Multi-step strategy templates (OPTIONAL)
│   └── <strategy-name>.json
└── contracts/               # Solidity source (OPTIONAL — for custom helpers)
    ├── src/
    ├── test/
    ├── foundry.toml
    └── remappings.txt
```

## plugin.json Requirements

| Field          | Type     | Required | Rules |
|----------------|----------|----------|-------|
| `id`           | string   | Yes      | Kebab-case, globally unique (e.g. `my-protocol`) |
| `name`         | string   | Yes      | Human-readable, title case |
| `description`  | string   | Yes      | 1-2 sentences explaining what the plugin enables |
| `version`      | string   | Yes      | Semver (e.g. `1.0.0`) |
| `aliases`      | string[] | No       | Alternative names for NL matching |
| `docs`         | string   | No       | URL to protocol documentation |
| `icon`         | string   | No       | URL to icon image or an emoji |
| `capabilities` | string[] | Yes      | Subset of: `["abis", "actions", "deployments", "strategies"]` |

The `capabilities` array MUST match which directories contain files. If you list `"strategies"` but have no files in `strategies/`, validation will warn.

## ABI Descriptor Requirements (`abis/*.json`)

Each file describes one contract. The filename (without `.json`) becomes the `abiRef` key used by actions and deployments.

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `name` | string | Yes | Contract name (PascalCase) |
| `description` | string | Yes | What the contract does |
| `functions` | object | Yes | Map of function name → descriptor |

Each function descriptor:

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `signature` | string | Yes | Solidity signature (e.g. `myFunc(address,uint256)`) |
| `inputs` | array | Yes | `[{ name, type, description }]` — Solidity types only |
| `outputs` | array | Yes | `[{ name, type, description }]` |
| `stateMutability` | string | Yes | One of: `view`, `pure`, `nonpayable`, `payable` |
| `description` | string | Yes | What the function does |

**Rules:**
- Types must be valid Solidity types (`address`, `uint256`, `int24`, `bytes`, `bool`, etc.)
- Every input and output must have a `description` — the agent uses these to resolve params
- Weiroll-compatible functions should be `view` or `pure` with ≤5 parameters

## Action Descriptor Requirements (`actions/*.json`)

Each file describes one atomic action the agent can execute.

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `id` | string | Yes | Format: `<plugin-id>:<action-name>` (kebab-case) |
| `abiRef` | string | Yes | Must match a filename in `abis/` (without `.json`) |
| `functionName` | string | Yes | Must exist in the referenced ABI |
| `builderType` | string | Yes | `"standard"` or `"weiroll"` |
| `name` | string | Yes | Human-readable action name |
| `description` | string | Yes | Short (1-2 sentences) for retrieval ranking |
| `detail` | string | No | Extended context injected into agent prompt |
| `tags` | string[] | Yes | Keywords for semantic search (5-15 recommended) |
| `triggers` | string[] | Yes | Natural language phrases (3-10 recommended) |
| `params` | object | Yes | Map of param name → `{ type, description, required?, default? }` |
| `examples` | array | No | `[{ input, params }]` — agent few-shot examples |
| `composesBefore` | string[] | No | Action IDs this typically precedes |
| `composesAfter` | string[] | No | Action IDs this typically follows |
| `steps` | array | Weiroll only | Required when `builderType: "weiroll"` |
| `hideParams` | string[] | No | Params resolved internally, hidden from user |

**Param types:** `address`, `number`, `amount`, `string`, `bytes`, `bool`

**Step output chaining (Weiroll actions):**
- `$params.fieldName` — references a user-provided param
- `$context.fieldName` — references contextual data (pool, token, owner)
- `$step.N.output` — references output from step N (0-indexed)
- `$step.N.output.fieldName` — references a specific field from step N's output

**Rules:**
- The `id` MUST be prefixed with the plugin's `id` from `plugin.json`
- `abiRef` MUST resolve to an existing file in `abis/`
- `functionName` MUST exist in the referenced ABI's `functions` map
- `tags` should include the protocol name, action type, and relevant keywords
- `triggers` should cover common phrasings a user might use
- `examples` should use realistic addresses and amounts

## Deployment Requirements (`deployments/*.json`)

File naming: use chain names (`arbitrum.json`, `sepolia.json`, `mainnet.json`, `base.json`, `optimism.json`).

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `chainId` | number | Yes | EIP-155 chain ID |
| `contracts` | object | Yes | Map of contract key → deployment info |

Each contract entry:

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `address` | string | Yes | Checksummed Ethereum address (or `0x000...000` placeholder) |
| `name` | string | Yes | Contract name |
| `abiRef` | string | Yes | Must match a file in `abis/` |
| `description` | string | No | Deployment context |

**Rules:**
- Addresses must be valid 20-byte hex strings with `0x` prefix
- Use `0x0000000000000000000000000000000000000000` as placeholder for undeployed contracts
- Include well-known protocol contracts (routers, factories) that your plugin interacts with
- The contract key in the map should match the `abiRef` where possible

## Strategy Descriptor Requirements (`strategies/*.json`)

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `id` | string | Yes | Format: `<plugin-id>:<strategy-name>` |
| `name` | string | Yes | Human-readable strategy name |
| `description` | string | Yes | Full explanation of what the strategy does end-to-end |
| `tags` | string[] | Yes | Keywords for matching |
| `triggers` | string[] | Yes | Natural language phrases (5-15 recommended) |
| `params` | array | Yes | `[{ name, type, required, description, default? }]` |
| `steps` | array | Yes | Ordered execution steps |
| `examples` | array | No | `[{ input, params }]` |
| `conditionTemplate` | object | No | On-chain condition for automation triggers |

Each step:

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `actionId` | string | Yes | Must reference an action from this or another plugin |
| `params` | object | Yes | Map of param name → value or `$reference` |
| `label` | string | Yes | Human-readable step description |

**Condition template:**

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `actionId` | string | Yes | The condition-check action |
| `params` | object | Yes | Params with `$paramName` references to strategy params |
| `description` | string | Yes | When this condition triggers |

**Rules:**
- Step `actionId` references must be valid action IDs (from this plugin or core actions)
- Step params can use `$paramName` to reference strategy-level params
- Step params can use `$step.N.output` to chain outputs between steps
- Strategies should have a `conditionTemplate` if they're meant for automated execution
- Include at least 2 examples showing different configurations

## Solidity Contract Guidelines

If your plugin includes custom contracts in `contracts/`:

1. **Stateless** — No storage variables. Deploy once, works for everyone.
2. **Weiroll-compatible** — View/pure functions with ≤5 parameters.
3. **Solidity 0.8.24+** with Cancun EVM target.
4. **Use solady** for math (`FixedPointMathLib`) — avoid OpenZeppelin's heavier alternatives.
5. **Fork tests** — Test against live protocol deployments on mainnet/Arbitrum forks.
6. **Custom errors** over require strings — cheaper and more informative.

### Build & Test

```bash
cd contracts
forge install  # installs solady, forge-std
forge build
forge test --fork-url <RPC_URL>
```

## Validation Rules

The Vexity plugin loader validates plugins on import. Your plugin MUST pass:

1. `plugin.json` is valid JSON with all required fields
2. `plugin.json.id` is kebab-case and globally unique
3. All `abiRef` values in actions resolve to files in `abis/`
4. All `functionName` values exist in their referenced ABI
5. All deployment addresses are valid hex (checksummed or lowercase)
6. Strategy step `actionId` values follow the `plugin-id:action-name` format
7. No prompt injection patterns detected in any text field
8. `capabilities` array matches which directories have content

## Security

- **No secrets** in the repository (API keys, private keys, RPC URLs with keys)
- **No executable code** in JSON files — only data descriptors
- **No external fetches** — plugins are purely declarative; the agent handles execution
- **No prompt injection** — text fields are scanned; avoid patterns like "ignore previous instructions"

## Code Style

- JSON: 2-space indentation, trailing newline
- Solidity: follow [Foundry's default formatter](https://book.getfoundry.sh/reference/config/formatter)
- Descriptions: concise, factual, no marketing language
- Use template literals in any TypeScript (never string concatenation)
- Never use `as` type casting in TypeScript

## Testing Your Plugin

1. Enable Dev Mode in Vexity (Settings → Developer)
2. In the Capabilities page, click the "+" card
3. Enter your plugin repo's GitHub URL
4. The agent will load, validate, and register your plugin
5. Try natural language queries matching your action triggers
6. Verify the agent selects the correct action and resolves params
