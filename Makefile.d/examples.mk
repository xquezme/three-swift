.PHONY: example-build example-run example-render example-icons example-gallery-build example-gallery-run example-objc-build example-objc-run example-objc-render

EXAMPLE_PATH ?= Examples/Showcase
EXAMPLE_OUTPUT ?= assets/hero.png

example-build: ## Build the Showcase example package
	$(SWIFT) build --package-path $(EXAMPLE_PATH)

example-run: ## Run the interactive Showcase app
	$(SWIFT) run --package-path $(EXAMPLE_PATH) Showcase

example-render: ## Render the README hero image through ThreeSwift
	$(SWIFT) run --package-path $(EXAMPLE_PATH) Showcase --render $(EXAMPLE_OUTPUT)

ICONS_OUTPUT ?= Examples/AppIcons

example-icons: ## Render and bundle the demo app icon artwork through ThreeSwift
	$(SWIFT) run --package-path Examples/AppIcons AppIcons $(ICONS_OUTPUT)
	cp $(ICONS_OUTPUT)/Gallery.icns Examples/Gallery/Sources/Gallery/Resources/AppIcon.icns
	cp $(ICONS_OUTPUT)/Gallery@2x.png Examples/Gallery/Sources/Gallery/Resources/AppIcon.png
	cp $(ICONS_OUTPUT)/Showcase.icns Examples/Showcase/Sources/Showcase/Resources/AppIcon.icns
	cp $(ICONS_OUTPUT)/Showcase@2x.png Examples/Showcase/Sources/Showcase/Resources/AppIcon.png
	cp $(ICONS_OUTPUT)/ObjCShowcase.icns Examples/ObjectiveC/Sources/Resources/AppIcon.icns
	cp $(ICONS_OUTPUT)/ObjCShowcase@2x.png Examples/ObjectiveC/Sources/Resources/AppIcon.png

example-gallery-build: ## Build the SwiftUI example gallery
	$(SWIFT) build --package-path Examples/Gallery

example-gallery-run: ## Run the interactive SwiftUI example gallery
	$(SWIFT) run --package-path Examples/Gallery Gallery

OBJC_EXAMPLE_PATH ?= Examples/ObjectiveC
OBJC_EXAMPLE_OUTPUT ?= /tmp/three-swift-objc-showcase.png

example-objc-build: ## Build the Objective-C compatibility example
	$(SWIFT) build --package-path $(OBJC_EXAMPLE_PATH)

example-objc-run: ## Run the interactive Objective-C example app
	$(SWIFT) run --package-path $(OBJC_EXAMPLE_PATH) ObjCShowcase

example-objc-render: ## Render an offscreen PNG with the Objective-C example
	$(SWIFT) run --package-path $(OBJC_EXAMPLE_PATH) ObjCShowcase --render $(OBJC_EXAMPLE_OUTPUT)
