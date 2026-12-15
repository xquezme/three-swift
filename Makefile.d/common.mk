SWIFT ?= swift
XCODEBUILD ?= xcodebuild
NPM ?= npm

SCHEME ?= ThreeSwift-Package
SWIFT_FLAGS ?= -Xswiftc -warnings-as-errors
CODE_SIGNING ?= CODE_SIGNING_ALLOWED=NO

IOS_DEVICE_DESTINATION ?= generic/platform=iOS
IOS_SIM_DESTINATION ?= generic/platform=iOS Simulator
IOS_SIM_TEST_DESTINATION ?= platform=iOS Simulator,name=iPhone 17

.DELETE_ON_ERROR:
