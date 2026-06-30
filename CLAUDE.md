# CLAUDE.md — Claude Code Core Instructions

## 🛠️ Build & Test Commands
- Build Project: `xcodebuild -workspace ClaimsDrive.xcworkspace -scheme ClaimsDrive -configuration Debug`
- Run Tests: `xcodebuild test -workspace ClaimsDrive.xcworkspace -scheme ClaimsDrive -sdk iphonesimulator`

## 🚦 Loop Execution Constraints
- **Deterministic Bounds:** Do not write subjective fallback logic. Fail fast and surface exceptions directly to the user.
- **One-File Target:** Write, modify, or verify exactly one file at a time. Do not daisy-chain multiple package edits.
- **Zero Placeholders:** Never emit abbreviated snippets or stub files with structural comments.
