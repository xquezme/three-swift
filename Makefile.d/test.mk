.PHONY: test test-filter snapshot-verify snapshot-record

test: ## Run the macOS test suite with Metal required for snapshots
	@cd "$(ROOT)" && THREE_SWIFT_REQUIRE_METAL=1 $(SWIFT) test

test-filter: ## Run tests matching FILTER=<pattern>
	@if [ -z "$(FILTER)" ]; then echo "Usage: make test-filter FILTER=<pattern>" >&2; exit 2; fi
	@cd "$(ROOT)" && $(SWIFT) test --filter "$(FILTER)"

snapshot-verify: ## Verify all golden snapshots without recording
	@cd "$(ROOT)" && $(SWIFT) test --filter "Snapshot"
	@cd "$(ROOT)" && $(SWIFT) test --filter "NodeMaterialRenderTests/snapshot"

snapshot-record: ## Record snapshots for FILTER=<pattern> locally (inspect changed PNGs)
	@if [ -z "$(FILTER)" ]; then echo "Usage: make snapshot-record FILTER=<pattern>" >&2; exit 2; fi
	@cd "$(ROOT)" && THREE_SWIFT_SNAPSHOT_RECORD=1 $(SWIFT) test --filter "$(FILTER)"
