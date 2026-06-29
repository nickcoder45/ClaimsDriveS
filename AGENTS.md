# 🤖 Coding Agents Machine Context (AGENTS.md)

## 📌 Project Overview
- **Name:** ClaimsDrive
- **Context:** An enterprise-grade, multi-module insurance claims app designed for clean scalability, strict decoupling, and reliable offline-first caching.

## 🛠️ Build and Testing Environments
- **Environment:** Xcode / Command Line Toolchain (Swift 6 Strict Concurrency Mode)
- **Primary Targets:** Local Swift Package Manager (SPM) modules (`CoreKit`, `DataKit`, `AuthFeature`, `ClaimsFeature`).
- **Test Command:** `xcodebuild test -workspace ClaimsDrive.xcworkspace -scheme ClaimsDrive`

## 📐 Design & Structural Guardrails
- **Abstractions Over Implementations:** When creating features, do not instantiate external classes directly. Look for matching Protocol Contracts defined in `CoreKit`.
- **Zero Callbacks:** Always wrap networking asynchronous workflows in modern Swift `async/await` tasks or isolated `Actors`. Do not introduce old-style closure completions.
- ** প্রোগ্রামাটিক UI (UIKit):** For all files inside `AuthFeature` or UIKit parts of `ClaimsFeature`, do not rely on storyboard visual trees. Lay out constraints purely via Auto Layout anchor definitions.

## 📝 Commit Standard Instructions
- Maintain strict Semantic Commits for all operations:
  - `feat:` for new functional features or components.
  - `docs:` for tracking updates, specification adjustments, or markdown revisions.
  - `chore:` for general infrastructure, tool configuration changes, or updating `.gitignore`.
