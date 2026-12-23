GO ?= go
# The settings tests always run; the KMS tests run on a live Vault in
# development mode when REASONR_TEST_VAULT is set: make vault-up, then
# REASONR_TEST_VAULT=http://localhost:18200 make test (the token is root).

.PHONY: all check fmt-check vet lint test test-race vault-up vault-down api-diff

all: check

check: fmt-check vet lint test

fmt-check:
	@out=$$(gofmt -l .); if [ -n "$$out" ]; then echo "gofmt needed:"; echo "$$out"; exit 1; fi

vet:
	$(GO) vet ./...

lint:
	staticcheck ./...

test:
	$(GO) test ./...

test-race:
	$(GO) test -race ./...

# IMAGE: the server of the support matrix (plan 0042 §6): Vault, or OpenBao,
# its open fork (IMAGE=openbao/openbao:2.7.3), which takes the same API.
IMAGE ?= hashicorp/vault:2.2
vault-up:
	docker run -d --name reasonr-vault -p 18200:8200 -e VAULT_DEV_ROOT_TOKEN_ID=root -e BAO_DEV_ROOT_TOKEN_ID=root -e SKIP_SETCAP=true \
	  $(IMAGE) server -dev -dev-listen-address=0.0.0.0:8200
	until curl -sf http://localhost:18200/v1/sys/health >/dev/null; do sleep 1; done

vault-down:
	docker rm -f reasonr-vault

# The Go API changes since the last release (compiler plan 0056, F3): an
# incompatible one fails unless a commit says why (Breaks-API: <why>).
api-diff:
	ci/api-diff.sh .

# The stages of continuous delivery (reasonr-release): commit — the fast
# checks, no service, run before every commit by .githooks/pre-commit
# (git config core.hooksPath .githooks) and first in a release, every
# repository at once; acceptance — the slower checks, against the
# services (REASONR_TEST_*), after it.
.PHONY: commit acceptance
commit: fmt-check vet lint test
# The tests on the live service (skipped in commit, without its address).
acceptance:
	$(GO) test -count=1 ./...
