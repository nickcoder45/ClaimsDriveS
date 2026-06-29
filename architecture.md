# Architecture Documentation: ClaimsDrive

## 🏛️ Architectural Pattern: Modular MVVM-C
ClaimsDrive scales reliably by decoupling features and enforcing a clean separation of concerns. The system uses local Swift Package Manager (SPM) modules to enforce boundaries. Features must never depend on each other directly; they can only communicate via interfaces provided by lower-level system modules.

```text
  [ App Executable Target ] 
            │
            ├───> [ AuthFeature ] ─────> [ CoreKit (DI / Network Interfaces) ]
            │                                  ▲
            └───> [ ClaimsFeature ] ───────────┤
                        │                      │
                        ▼                      │
                  [ DataKit ] ─────────────────┘
          (Core Data / API Client)
```

## 📦 Module Breakdown & Responsibilities

### 1. App Target (Main Executable)
- Initializes the global application window.
- Configures global dependencies inside the service container.
- Owns the root `AppCoordinator` to switch user routing between auth and features.

### 2. CoreKit (Foundational Tier)
- **Dependencies:** None.
- **Responsibilities:** Owns the `DependencyContainer`, base network protocols, navigation coordinator interfaces, and common custom typography/color tokens.

### 3. DataKit (Storage & Network Core)
- **Dependencies:** CoreKit.
- **Responsibilities:** Manages concrete URLSession client tasks, handles background Core Data stack management, and hosts global data transfer objects (DTOs).

### 4. AuthFeature (Authentication Presentation Tier)
- **Dependencies:** CoreKit.
- **Responsibilities:** Houses programmatic UIKit view flows for login entry points and validation view models.

### 5. ClaimsFeature (Dashboard Presentation Tier)
- **Dependencies:** CoreKit, DataKit.
- **Responsibilities:** Combines modern SwiftUI dashboards with a custom UIKit claim detail popup layer.

## 🧵 Threading & Concurrency Strategy
- **Actors:** Used to isolate shared state engines (like the dependency container) across background operations.
- **MainActor:** Every view model and view lifecycle is strictly annotated with `@MainActor` to guarantee UI modifications execute on the main thread safely.
