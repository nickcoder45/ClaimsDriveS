# Architecture & Wireframe Documentation: ClaimsDrive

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

## 📱 End-to-End Application Wireframe Flow
This flowchart maps the complete programmatic lifecycle, security layers, and error states of the application:

```text
[ USER TAPS APP ICON ]
         │
         ▼
[ STATE 1: INITIAL LAUNCH / COORDINATOR BOOT ]
         │
         ├───► Secure Token Found? ──► [ TRIGGER NATIVE FACE ID / BIOMETRICS ] ──► Success?
         │                                    │                                    ├──► YES ──► [ SCREEN 3: DASHBOARD ]
         │                                    └─► Fails / Cancelled by User ───────┼──► NO  ──► [ SCREEN 1: MANUAL LOGIN ]
         └───► No Token Found ─────────────────────────────────────────────────────┘
                                                      │
                                                      ▼
                                      [ SCREEN 1: MANUAL LOGIN (UIKit) ]
                                      ├── Email Input (Regex check)
                                      ├── Password Input (Secure Entry)
                                      ├── [ 👉 Forgot Password? ] ──► [ OPEN SAFARI / WEBSHEET RESET FLOW ]
                                      └── [ 👉 Link Existing Policy ] ──► [ SCREEN 2: POLICY REGISTRATION ]
                                              │                                   │
                                              │                                   ▼
                                              │                        Inputs Policy # & Birthdate
                                              │                                   │
                                              │                        ┌──────────┴──────────┐
                                              │                        ▼ (Pass)              ▼ (Fail)
                                              │              [ API Link Account ]     [ SHOW ALERT POPUP ]
                                              │                        │              "Policy not found"
                                              │                        ▼
                                              │              [ Route back to Login ]
                                              │
                                              ▼
                                   User clicks [ LOGIN ]
                                              │
                              ┌───────────────┴───────────────┐
                              ▼ (Local Validation Passes)     ▼ (Local Validation Fails)
               [ DISPLAY NATIVE LOADING SPINNER ]       [ HIGHLIGHT FIELD RED ]
                              │                         "Invalid Email Format"
                 [ Async Server API Request ]
                              │
                    ┌─────────┴─────────┐
                    ▼ (Success)         ▼ (Fail: 401 Unauthorized / Timeout)
             [ Save Token to Keychain ] [ STOP SPINNER & SHOW SYSTEM BANNER ]
                    │                   "Incorrect username/password or offline status"
                    ▼
   [ SCREEN 3: CLAIMS DASHBOARD (SwiftUI) ]
         │
         ├───► Pull-to-Refresh ↻ ──► Throws Network Timeout? ──► [ SHOW INLINE TOAST ] "Cached Data Offline"
         │
         ├───► Select Claim ──► [ SCREEN 4: DETAIL SHEET (UIKit programmatically hosted) ]
         │                               │
         │                               ▼ User taps '✕ Close' ──► [ Smooth Modal Dismissal ]
         │
         └───► Tap [ LOGOUT ]
                   │
                   ▼
       [ CONFIRMATION ALERT POPUP ]
                   │
         ┌─────────┴─────────┐
         ▼ (Cancel)          ▼ (Confirm Logout)
   [ Dismiss Alert ]   [ Execute Async State Wipe ]
                       ├── Clear Keychain Auth Tokens
                       ├── Clear Background Core Data Context Memory Cache
                       └── [ Root Window Swap ] ──► Immediately resets view tree back to SCREEN 1
```

## 📦 Module Breakdown & Responsibilities

### 1. App Target (Main Executable)
- Initializes the global application window.
- Configures global dependencies inside the service container.
- Owns the root `AppCoordinator` to switch user routing between auth and features natively via root window swaps (avoiding programmatic app reboots).

### 2. CoreKit (Foundational Tier)
- **Dependencies:** None.
- **Responsibilities:** Owns the `DependencyContainer`, base network protocols, navigation coordinator interfaces, and biometrics/keychain storage contracts.

### 3. DataKit (Storage & Network Core)
- **Dependencies:** CoreKit.
- **Responsibilities:** Manages concrete URLSession tasks, background Core Data stack memory parsing, and Keychain token persistence.

### 4. AuthFeature (Authentication Presentation Tier)
- **Dependencies:** CoreKit.
- **Responsibilities:** Houses programmatic UIKit view flows for policy matching, login entry fields, and input validation view models.

### 5. ClaimsFeature (Dashboard Presentation Tier)
- **Dependencies:** CoreKit, DataKit.
- **Responsibilities:** Combines modern SwiftUI dashboards with a custom UIKit claim detail popup layer.

## 🧵 Threading & Concurrency Strategy
- **Actors:** Used to isolate shared state engines (like the dependency container) across background operations.
- **MainActor:** Every view model and view lifecycle is strictly annotated with `@MainActor` to guarantee UI modifications execute on the main thread safely.
