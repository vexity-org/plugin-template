# Vexity Plugin Template

This is a template repository for creating [Vexity](https://vexity.io) community plugins. Use the **"Use this template"** button on GitHub to create your own plugin repository.

## Plugin Standard

A Vexity plugin is a self-contained directory with the following structure:

```
my-plugin/
├── plugin.json              # Plugin manifest (required)
├── abis/                    # ABI descriptors for on-chain contracts
│   └── my-contract.json
├── actions/                 # Action descriptors for the agent
│   └── my-action.json
├── deployments/             # Per-chain contract addresses
│   └── arbitrum.json
├── strategies/              # Multi-step strategy templates
│   └── my-strategy.json
└── contracts/               # Solidity contracts (optional)
    ├── src/
    │   └── MyHelper.sol
    └── test/
        └── MyHelper.t.sol
```

## Plugin Manifest (`plugin.json`)

The manifest declares your plugin's identity and capabilities:

```json
{
  "id": "my-plugin",
  "name": "My Plugin",
  "description": "A brief description of what this plugin does",
  "version": "0.1.0",
  "aliases": ["my-plug", "mp"],
  "docs": "https://docs.example.com",
  "icon": "https://example.com/icon.png",
  "capabilities": ["abis", "actions", "deployments", "strategies"]
}
```

| Field          | Required | Description                                                   |
|----------------|----------|---------------------------------------------------------------|
| `id`           | Yes      | Unique plugin identifier (kebab-case, e.g. `my-plugin`)      |
| `name`         | Yes      | Human-readable plugin name                                    |
| `description`  | Yes      | Short description of the plugin's purpose                     |
| `version`      | Yes      | Semantic version string                                       |
| `aliases`      | No       | Alternative names for natural language matching                |
| `docs`         | No       | Link to protocol documentation                                |
| `icon`         | No       | URL or emoji for display in the UI                            |
| `capabilities` | Yes      | Array of directories this plugin provides (see below)         |

### Capabilities

- **`abis`** — ABI descriptors in `abis/`. Each JSON file describes a contract's functions with rich metadata.
- **`actions`** — Action descriptors in `actions/`. Each JSON file defines an atomic operation the agent can execute.
- **`deployments`** — Per-chain contract addresses in `deployments/`. Named by chain (e.g. `arbitrum.json`, `sepolia.json`).
- **`strategies`** — Multi-step strategy templates in `strategies/`. Compose multiple actions into automated flows.

## ABI Descriptor Format (`abis/*.json`)

```json
{
  "name": "MyContract",
  "description": "Description of the contract",
  "functions": {
    "myFunction": {
      "signature": "myFunction(address,uint256)",
      "inputs": [
        { "name": "param1", "type": "address", "description": "What this param does" }
      ],
      "outputs": [
        { "name": "result", "type": "uint256", "description": "What this returns" }
      ],
      "stateMutability": "view",
      "description": "What this function does"
    }
  }
}
```

## Action Descriptor Format (`actions/*.json`)

```json
{
  "id": "my-plugin:my-action",
  "abiRef": "my-contract",
  "functionName": "myFunction",
  "builderType": "standard",
  "name": "My Action",
  "description": "Short description",
  "detail": "Extended description for the agent",
  "tags": ["tag1", "tag2"],
  "triggers": ["natural language trigger 1", "trigger 2"],
  "params": {
    "param1": {
      "type": "address",
      "description": "Description of param1"
    }
  },
  "examples": [
    {
      "input": "Natural language request example",
      "params": { "param1": "0x..." }
    }
  ]
}
```

| Field         | Required | Description                                                        |
|---------------|----------|--------------------------------------------------------------------|
| `id`          | Yes      | Unique action ID, prefixed with plugin ID (`plugin-id:action-name`) |
| `abiRef`      | Yes      | References an ABI file name (without `.json`)                      |
| `functionName`| Yes      | Solidity function name from the referenced ABI                     |
| `builderType` | Yes      | `"standard"` for single calls, `"weiroll"` for multi-step scripts  |
| `name`        | Yes      | Human-readable action name                                        |
| `description` | Yes      | Short description for retrieval/ranking                            |
| `detail`      | No       | Extended description injected into the agent prompt                |
| `tags`        | Yes      | Keywords for semantic search matching                              |
| `triggers`    | Yes      | Natural language phrases that should activate this action          |
| `params`      | Yes      | Parameter definitions with types and descriptions                  |
| `examples`    | No       | Example input/output pairs for the agent                           |
| `composesBefore` | No   | Actions this typically precedes in a flow                          |
| `composesAfter`  | No   | Actions this typically follows in a flow                           |

### Builder Types

- **`standard`** — Single contract call. The agent resolves params and encodes one function call.
- **`weiroll`** — Multi-step Weiroll script. Includes a `steps` array where outputs chain between steps via `$step.N.output` references.

## Deployment Format (`deployments/*.json`)

```json
{
  "chainId": 42161,
  "contracts": {
    "my-contract": {
      "address": "0x...",
      "name": "MyContract",
      "abiRef": "my-contract",
      "description": "Description of this deployment"
    }
  }
}
```

File naming uses chain names: `arbitrum.json`, `sepolia.json`, `mainnet.json`, etc.

## Strategy Descriptor Format (`strategies/*.json`)

```json
{
  "id": "my-plugin:my-strategy",
  "name": "My Strategy",
  "description": "What this strategy does end-to-end",
  "tags": ["tag1", "tag2"],
  "triggers": ["natural language trigger for strategy"],
  "params": [
    {
      "name": "param1",
      "type": "address",
      "required": true,
      "description": "What this param controls"
    }
  ],
  "steps": [
    {
      "actionId": "my-plugin:action-1",
      "params": { "key": "$param1" },
      "label": "Step description"
    },
    {
      "actionId": "my-plugin:action-2",
      "params": { "input": "$step.0.output" },
      "label": "Uses output from step 0"
    }
  ],
  "examples": [
    {
      "input": "Natural language example",
      "params": { "param1": "0x..." }
    }
  ],
  "conditionTemplate": {
    "actionId": "my-plugin:check-condition",
    "params": { "key": "$param1" },
    "description": "When this condition triggers the strategy"
  }
}
```

### Step Output Chaining

Steps can reference outputs from previous steps using `$step.N.output`:
- `$step.0.output` — output of the first step
- `$step.1.output.fieldName` — specific field from the second step's output

### Condition Templates

Strategies can include a `conditionTemplate` for automation. This defines the on-chain condition check that triggers the strategy to execute.

## Contracts

If your plugin requires custom Solidity contracts (e.g., Weiroll-compatible helpers), place them in `contracts/`:

```
contracts/
├── src/
│   ├── MyHelper.sol          # Your helper contract
│   └── interfaces/
│       └── IProtocol.sol     # Protocol interfaces
├── test/
│   └── MyHelper.t.sol        # Foundry fork tests
├── foundry.toml              # Foundry config
└── remappings.txt            # Solidity remappings
```

Contracts should be:
- **Stateless** — Deploy once per chain, works with any pool/position
- **Weiroll-compatible** — View functions with ≤5 parameters
- **Well-tested** — Fork tests against live protocol deployments

## Installation

Community plugins can be installed in Vexity via the **Capabilities** page:

1. Enable **Dev Mode** in Settings → Developer
2. Click the **"+"** card in the capabilities grid
3. Enter your plugin's GitHub repository URL
4. Accept the community plugin risk notice

## Validation

Plugins are validated on load. The following checks are performed:

- `plugin.json` must be valid JSON with required fields
- All `abiRef` references in actions must resolve to files in `abis/`
- Deployment addresses must be valid Ethereum addresses
- Strategy step `actionId` references must exist in `actions/`
- Content is scanned for prompt injection patterns

## License

This template is provided under the [MIT License](LICENSE).
