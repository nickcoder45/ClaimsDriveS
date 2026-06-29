# Product Requirements Document (PRD): ClaimsDrive

## 🎯 Executive Summary
ClaimsDrive is a secure, high-performance mobile application designed for insurance policyholders. It allows users to authenticate securely, view a historical list of active/closed insurance claims, and inspect individual claim adjustor details.

## 📱 Core Features & User Stories

### 1. Secure Authentication (UIKit Gateway)
- **User Story:** As a customer, I want a clean, secure login screen so that my personal policy details remain private.
- **Functional Requirements:**
  - Standard email and password fields.
  - Client-side validation: Email must match a valid regex; password must be at least 8 characters.
  - Displays a native loading indicator while communicating with the network.
  - Clear error messaging for invalid credentials or network dropouts.

### 2. Claims Tracking Dashboard (SwiftUI List)
- **User Story:** As a customer, I want to see all my vehicle and property claims in one dashboard so I can track their status at a glance.
- **Functional Requirements:**
  - Pull-to-refresh mechanism to fetch the latest server-side claim state.
  - Seamless offline mode: The app must read from a local Core Data cache if the user has no internet connection.
  - Status indicators: Each claim must be visually tagged as `In Review`, `Approved`, or `Closed`.

### 3. Claim Detail Inspector (UIKit Sheet)
- **User Story:** As a customer, I want to tap on a claim to view comprehensive notes and details about my assigned insurance adjustor.
- **Functional Requirements:**
  - Must display the adjustor's name, contact email, and estimated payout amounts.
  - Tapping a close button smoothly dismisses the sheet back to the SwiftUI dashboard.

## 📊 Technical Quality Metrics
- **Offline Readiness:** 100% functional read access without a cellular data connection.
- **Release Cadence Compatibility:** Architecture structured for an Agile 3-week sprint deployment model (decoupled multi-module builds).
- **Test Coverage Target:** 100% of ViewModels and Business Logic layers under XCTest isolation.
