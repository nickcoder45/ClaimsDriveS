# Instructions for Project Development

## 🎯 Purpose
This document governs how the engineer and AI assistants interact during the construction of the ClaimsDrive application. It ensures consistency, eliminates code regressions, and mandates a step-by-step Git commit workflow.

## 🛠️ Step-by-Step Workflow Rules
1. **One Thing at a Time:** The AI must only generate code or documentation for ONE file per turn. Never combine multiple files into a single response unless explicitly requested.
2. **Verification Check:** Before moving to a new file, the AI must mark the current file as reviewed, and the engineer must commit the file to Git.
3. **No Placeholders:** All generated code must be complete. Do not use comments like `// TODO: Implement later` or `// Your code here`. Write out every method, property, and edge case.
4. **Context Window Protection:** If the chat history grows too large, the AI must trigger a "Context Checkpoint" to summarize the project state before resetting the chat.

## 💻 Environment & Tooling
- **IDE:** Xcode / Cursor
- **Language Level:** Swift 6 Strict Concurrency
- **Target Platform:** iOS 15+ (to support Enterprise deployment ranges)

## 📦 Committing to Git
- Every single file addition or modification must be accompanied by a clean, semantic Git commit message (e.g., `docs: add master development instructions`, `feat: implement CoreKit HTTPClient protocol`).
