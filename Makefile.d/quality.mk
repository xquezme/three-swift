.PHONY: check lint check-package check-public-text check-docs check-skill check-api-parity ci

check: ## Run all repository gates through Scripts/check.sh
	@cd "$(ROOT)" && Scripts/check.sh

lint: ## Run the fast static gates without building or testing
	@$(MAKE) --no-print-directory check-package check-public-text check-docs check-skill check-api-parity

check-package: ## Verify package policy, dependencies, and source layout
	@cd "$(ROOT)" && $(SWIFT) Scripts/check-package.swift

check-public-text: ## Check public text for attribution and hygiene violations
	@cd "$(ROOT)" && $(SWIFT) Scripts/check-public-text.swift

check-docs: ## Verify paired js/swift documentation examples
	@cd "$(ROOT)" && $(SWIFT) Scripts/check-docs.swift

check-skill: ## Verify the migration skill API mapping covers public types
	@cd "$(ROOT)" && $(SWIFT) Scripts/check-skill-coverage.swift

check-api-parity: ## Verify every core Three.js public export exists in Swift
	@cd "$(ROOT)" && $(SWIFT) Scripts/check-api-parity.swift

ci: ## Run the local CI parity gates: build, checks, and iOS builds
	@$(MAKE) --no-print-directory build check apple-platforms
