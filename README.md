
# Cricky Score 📱
Cricket scoring App

[![Swift Version](https://img.shields.io/badge/Swift-5.9-F05138.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS-lightgrey.svg)](https://www.apple.com/ios)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
![Persistence](https://img.shields.io/badge/Persistence-SwiftData-green.svg)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2B%20MVVM-informational.svg)

With this application, we can score during live matches .
## 📸 Screenshots

| Home Screen |
|:---:|
|<img width="220" height="440" alt="scoring_1" src="https://github.com/user-attachments/assets/8b362dd5-aa7b-4d60-8306-717ffdb70f0f" />|

## Overview

- **Real-Time Scoring Engine:** Tracks runs off the bat, wickets, and standard cricket extras (wides, no-balls, byes, leg-byes, penalties), dynamically computing legal delivery counts, over progression, and current run rate (CRR).
- **Offline-First Persistence:** Persists granular ball-by-ball event records locally using SwiftData, encoding complex event payloads as binary data alongside synchronization metadata for future cloud sync.
- **Home Screen Widgets:** Supports small and medium widget families displaying live match totals, overs, run rate, and color-coded recent ball outcomes.
- **Event-Driven Synchronization:** Persisting a delivery in the main application immediately triggers widget timeline invalidation for near-instant Home Screen updates.

---

## Architecture

The project is structured around **Clean Architecture** and **MVVM**, leveraging Swift's Observation framework (`@Observable`) and **Swift Concurrency** to maintain strict boundaries between business logic, storage, and platform UI frameworks.

| Layer / Target | Technical Responsibilities |
| :--- | :--- |
| **Domain Layer** | Pure Swift business rules, scoring calculations, repository protocols, and semantic outcome classification. Zero dependencies on UI or persistence frameworks. |
| **Data Layer** | SwiftData schema definitions, shared container configuration, binary encoding/decoding of complex domain events, and repository implementations. |
| **Presentation Layer** | Reactive ViewModels and declarative SwiftUI views driven by structured concurrency. |
| **Composition Root** | Centralized dependency injection container managing shared persistence contexts, use case factories, and main-actor isolation. |
| **Widget Extension** | Lightweight timeline provider querying the shared persistence store directly without loading main-app presentation dependencies. |

---

## Key Technical Decisions

### 1. Cross-Process Persistence (SwiftData + App Groups)
Because iOS executes the main application and WidgetKit extension in isolated sandboxed processes, both targets are provisioned with a shared **App Group** entitlement. The SwiftData model configuration points to this shared group container so both processes read from and write to a single underlying SQLite database offline-first, supplemented by a 15-minute fallback refresh policy on the widget timeline.

### 2. Decoupled Widget Timeline Invalidation
To prevent `WidgetKit` dependencies from leaking into the data layer, timeline invalidation is abstracted behind a pure-Swift protocol injected into the repository layer at runtime. When a new delivery is committed to the store, the repository notifies the abstraction to reload active widget timelines—keeping persistence unit tests fast, deterministic, and framework-independent.

### 3. Semantic Domain Classification
Rather than deriving badge colors or visual states by parsing formatted display strings inside views, raw delivery records are mapped into strongly typed domain outcome categories (`dot`, `runs`, `boundary`, `wicket`, `extra`). This enforces exhaustive compile-time handling across both the main app and widget targets.

### 4. Concurrency & Memory Discipline
- **Actor Isolation:** Shared persistence contexts and dependency factories are isolated to `@MainActor` to guarantee thread-safe reads and writes.
- **Extension Footprint:** The widget target links only the lightweight persistence configuration and shared domain logic, avoiding heavy app-level dependencies to stay well within iOS's strict widget memory ceiling (~30 MB).

---

## Getting Started

### Prerequisites
- **Xcode 15.0+** (Xcode 16+ recommended)
- **iOS 17.0+** Deployment Target

### Setup
1. Clone the repository and open the Xcode project.
2. Select your Development Team under **Signing & Capabilities** for both the **Main App** target and the **Widget Extension** target.
3. Ensure the **App Groups** capability is enabled on **both** targets using an identical App Group identifier so cross-process SwiftData sharing works on Simulator and physical devices.
4. Build and run the main app scheme, record deliveries in an active match, and add the widget to the Home Screen.

  ```bash
   git clone [https://github.com/vijithvg/Cricky-Score.git](https://github.com/vijithvg/Cricky-Score.git)

   # Cricket Score
```
---

## Roadmap

- **Live Activities & Dynamic Island:** Real-time ball-by-ball updates on the Lock Screen and Dynamic Island using `ActivityKit`.
