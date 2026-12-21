# ReasonR Vault KMS

[![CI](https://github.com/reasonr-lang/reasonr-vault/actions/workflows/ci.yml/badge.svg)](https://github.com/reasonr-lang/reasonr-vault/actions/workflows/ci.yml) [![coverage](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Freasonr-lang%2Freasonr-site%2Fstatus%2Freasonr-vault%2Fcoverage.json)](https://reasonr.dev/status/) [![tests](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Freasonr-lang%2Freasonr-site%2Fstatus%2Freasonr-vault%2Ftests.json)](https://reasonr.dev/status/) [![release](https://img.shields.io/github/v/tag/reasonr-lang/reasonr-vault?filter=v*&label=release)](https://github.com/reasonr-lang/reasonr-vault/tags) [![license](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE) [![Go reference](https://pkg.go.dev/badge/github.com/reasonr-lang/reasonr-vault.svg)](https://pkg.go.dev/github.com/reasonr-lang/reasonr-vault)

The personal data master key of the [ReasonR engine](https://github.com/reasonr-lang/reasonr-engine) on HashiCorp Vault Transit (RFC §20): a Transit key that never leaves Vault wraps the tenant keys. Only `net/http`, no SDK. The adapter requires the contract of plugins alone (`reasonr-engine/port`).

The standard `reasonrd` distribution includes it. A server of your own imports the package:

```go
import _ "github.com/reasonr-lang/reasonr-vault/src" // crypto.kms: { type: vault }
```

```yaml
crypto:
  kms: { type: vault, address: "https://vault:8200", key: reasonr, token_env: VAULT_TOKEN }  # mount (transit), namespace, timeout (10s)
```

## Contracts

Imports: `port` (`port.KMS`) and `port/registry` (`RegisterKMS`, `Secret`); tests: `port/porttest` (`RunKMS`).

## Layout

| Path | What is in it |
|---|---|
| `src/vault.go` | The Transit client: wrap and unwrap with the key context as associated data |
| `src/register.go` | The `crypto.kms: { type: vault }` factory |
| `docs` | The documentation |

## Documentation

- [Development and tests](docs/development.md)
