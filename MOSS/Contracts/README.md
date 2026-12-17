# Cross-Module Contracts

`Contracts` holds the service protocols, configuration models and notification conventions used across business Modules in the main app.
It is a directory of the main project, not a standalone SDK or build target. Concrete service implementations stay in their owning Modules,
are registered by `AppDelegate.registerService()`, and are obtained through `ServiceCenter`.

## Dependency Rules

* Modules call each other's capabilities through the protocols here, and never reference each other's Views, Controllers or Service implementations directly.
* Parameters and return values use basic types, UIKit types, public SDK types or public contract models.
* SDKs do not depend on the app's Contracts; business handling is passed to the host through configuration or callbacks.
* Directory moves do not change existing protocols, registration order, call patterns or target membership.

## Service Protocols

Current protocols:

* `AccountServiceProtocol`
* `ChatServiceProtocol`
* `ChatCallServiceProtocol`
* `ContactServiceProtocol`
* `ForwardServiceProtocol`
* `MomentsServiceProtocol`
* `QRCodeServiceProtocol`
* `RelayManageServiceProtocol`
* `SearchServiceProtocol`
* `SettingsServiceProtocol`

`Model/` holds the shared models used by cross-module protocols.

For host configuration and SDK integration, see the [App README](../App/README.md).
