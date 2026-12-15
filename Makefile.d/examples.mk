.PHONY: example-build example-run example-render

EXAMPLE_PATH ?= Examples/Showcase
EXAMPLE_OUTPUT ?= assets/hero.png

example-build: ## Build the Showcase example package
	$(SWIFT) build --package-path $(EXAMPLE_PATH)

example-run: ## Run the interactive Showcase app
	$(SWIFT) run --package-path $(EXAMPLE_PATH) Showcase

example-render: ## Render the README hero image through ThreeSwift
	$(SWIFT) run --package-path $(EXAMPLE_PATH) Showcase --render $(EXAMPLE_OUTPUT)
