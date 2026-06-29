# 📱 ClaimsDrive — iOS Claims Tracker

ClaimsDrive is a high-performance, modular iOS application built to showcase enterprise-level design patterns, strict type-safety, and modern mobile engineering principles.

This repository demonstrates the technical standards required for building a scalable app, fully optimized for a multi-team Agile release train.

## 🏗️ Architectural Highlights
- **Pattern:** Modular MVVM-C (Model-View-ViewModel-Coordinator) using local Swift Package Manager (SPM) targets to enforce deep separation of concerns.
- **UI Frameworks:** Hybrid architecture utilizing stateless **SwiftUI** for high-velocity dashboards and programmatic, storyboardless **UIKit** for authentication gateways.
- **Concurrency:** Built completely on native Swift 6 Concurrency (`async/await`, `Actors`, and `Tasks`).
- **Local Cache:** Robust **Core Data** offline-first sync mechanism utilizing isolated background parsing contexts.
- **Testing Layer:** 100% protocol-oriented programming allowing full mock injection for robust unit testing suites.

## 📦 Project Structure
- `instructions.md`: Rules governing developer workflow and AI guardrails.
- `product_requirements.md`: Comprehensive product requirements and user stories.
- `architecture.md`: Module decomposition map and concurrency strategy details.
- `progress_log.md`: Chronological audit trail showing atomic, step-by-step development.

## 🛠️ How to Run
1. Open the project root folder in Xcode or Cursor.
2. Ensure you have selected an iOS 15+ compatible simulator.
3. Press `Cmd + R` to compile and launch.
