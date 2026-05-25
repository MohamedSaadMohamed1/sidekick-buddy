# Implementation Plan: Flutter & Firebase Architecture (Sidekick Buddy)

This document establishes a highly professional, comprehensive, and scalable blueprint for implementing **Sidekick Buddy** as a mobile-first application using **Flutter (Frontend)** and **Firebase (Backend)**. 

It details the database schema (NoSQL Collection structures), complex transaction workflows, the periodic execution engine, and real-time pre-aggregation to ensure high performance and low-latency metrics.

---

## 1. High-Level Architecture Overview

Sidekick Buddy requires a highly responsive, mobile-first experience to encourage daily expense tracking. We utilize Flutter for multi-platform delivery (iOS/Android) with premium 120fps micro-animations, and Firebase for fully-managed serverless operations.

```mermaid
graph TD
    A[Flutter App] -->|Reads O(1) Pre-aggregated Stats| B[(Cloud Firestore)]
    A -->|Executes Client-Side ACID Transactions| B
    C[Google Cloud Scheduler] -->|Hourly Trigger| D[Cloud Functions]
    D -->|Queries Periodic Blueprints & Spawns Pending Instances| B
    D -->|Sends Push Notifications| E[Firebase Cloud Messaging]
    B -->|Trigger: onWrite Transactions| D
    D -->|Updates Aggregations| B
```

---

## 2. Technical Stack Configuration

*   **Frontend**: Flutter (Dart)
    *   **State Management**: Riverpod (for type-safe, decoupled state tracking) or BLoC.
    *   **Navigation**: GoRouter (declarative routing with deep-linking support).
    *   **Animations**: `flutter_animate` & `Rive` (for interactive, gamified dashboards).
*   **Backend**: Firebase Services
    *   **Authentication**: Phone OTP + Google Sign-In.
    *   **Database**: Cloud Firestore (NoSQL Document Store).
    *   **Background Processing**: Cloud Functions for Firebase (TypeScript / Node.js runtime).
    *   **Scheduling**: Google Cloud Scheduler (Cron triggers for Cloud Functions).
    *   **Storage**: Firebase Cloud Storage (rich text goal attachments and transaction receipts).
    *   **Notifications**: Firebase Cloud Messaging (FCM).

---

## 3. Database Schema (Firestore Collections Blueprint)

To optimize read/write performance, prevent high Firestore reading costs, and enforce strict ownership boundary, all data is partitioned per user under a primary `users` collection.

### 3.1 `/users/{userId}`
Stores global user profile, authentication metadata, and customizable system configurations.
```json
{
  "id": "USER_UID",
  "name": "Mohamed Ibrahim",
  "email": "user@example.com",
  "phone": "+201012345678",
  "createdAt": "TIMESTAMP",
  "updatedAt": "TIMESTAMP",
  "preferences": {
    "defaultCurrency": "USD",
    "themeMode": "dark",
    "language": "ar"
  }
}
```

### 3.2 `/users/{userId}/wallets/{walletId}`
Represents financial asset categories, bank accounts, or cash wallets.
```json
{
  "id": "WALLET_UUID",
  "name": "Main Bank Vault",
  "type": "BANK", // CASH, BANK, CREDIT, INVESTMENT, CUSTOM_ASSET
  "currencyOrUnit": "EGP", // EGP, USD, GRAMS, BTC
  "currentBalance": 1250050, // Stored in lowest denominator (e.g. cents)
  "createdAt": "TIMESTAMP"
}
```

### 3.3 `/users/{userId}/spaces/{spaceId}`
Provides structural context boundary. Multiple users can share spaces (for future family/collaboration expansion).
```json
{
  "id": "SPACE_UUID",
  "name": "Personal", // Personal, Family, Work
  "icon": "home_rounded",
  "color": "#4CAF50",
  "createdAt": "TIMESTAMP"
}
```

### 3.4 `/users/{userId}/tags/{tagId}`
Flat tag objects enabling multi-dimensional classification of transactions.
```json
{
  "id": "TAG_UUID",
  "name": "Groceries",
  "color": "#FF5722",
  "icon": "shopping_cart",
  "createdAt": "TIMESTAMP"
}
```

### 3.5 `/users/{userId}/transactions/{transactionId}`
Logs every single financial flow. Dynamic assets include quantities and unit indicators.
```json
{
  "id": "TRANSACTION_UUID",
  "walletId": "WALLET_UUID",
  "spaceId": "SPACE_UUID",
  "type": "EXPENSE", // INCOME, EXPENSE, TRANSFER
  "amount": 45000, // Cents
  "assetQuantity": 0, // Used if tracking non-numeric asset (e.g. 5.5 grams of gold)
  "date": "TIMESTAMP",
  "note": "Weekly grocery list",
  "tagIds": ["TAG_UUID_1", "TAG_UUID_2"],
  "isPeriodicInstance": true,
  "periodicId": "BLUEPRINT_UUID", // Nullable
  "createdAt": "TIMESTAMP"
}
```

### 3.6 `/users/{userId}/budgets/{budgetId}`
Enforces spending caps with cron-based periodic intervals.
```json
{
  "id": "BUDGET_UUID",
  "spaceId": "SPACE_UUID", // Nullable
  "tagId": "TAG_UUID", // Nullable
  "limitAmount": 500000, // Cents
  "currentSpent": 120500, // Cents (Pre-calculated via triggers)
  "resetCron": "0 0 * * 0", // e.g., Reset every Sunday at midnight
  "nextResetAt": "TIMESTAMP",
  "createdAt": "TIMESTAMP"
}
```

### 3.7 `/users/{userId}/periodic_blueprints/{blueprintId}`
The blueprint definitions for recurring transactions (Time Alarm blueprints).
```json
{
  "id": "BLUEPRINT_UUID",
  "walletId": "WALLET_UUID",
  "spaceId": "SPACE_UUID",
  "amount": 150000,
  "type": "EXPENSE",
  "cronExpression": "0 9 1 * *", // e.g., First day of every month at 9 AM
  "isActive": true,
  "autoCommit": false, // If true, commits directly to wallet balance on trigger
  "createdAt": "TIMESTAMP"
}
```

### 3.8 `/users/{userId}/periodic_instances/{instanceId}`
Maintains the state machine of generated recurring events.
```json
{
  "id": "INSTANCE_UUID",
  "blueprintId": "BLUEPRINT_UUID",
  "expectedCycleTime": "TIMESTAMP",
  "status": "PENDING", // PENDING, RESOLVED, RESOLVED_EARLY, SKIPPED
  "resolvedTransactionId": "TRANSACTION_UUID", // Nullable
  "createdAt": "TIMESTAMP"
}
```

### 3.9 `/users/{userId}/stats/{statId}`
Real-time compiled aggregations. Documents are named strictly `YYYY-MM-DD` or `YYYY-MM` to query metrics in O(1).
```json
{
  "id": "2026-05-20", // YYYY-MM-DD format
  "totalIncome": 150000, // Cents
  "totalExpense": 45000, // Cents
  "walletBalances": {
    "WALLET_UUID_1": 1250050,
    "WALLET_UUID_2": 30000
  },
  "updatedAt": "TIMESTAMP"
}
```

---

## 4. Key Architectural Workflows

### 4.1 ACID Transactions (Double-Entry Balance Updates)
To maintain financial consistency, updating a wallet balance and registering a transaction must be atomic. 
*   **Workflow**: When adding a transaction on the client:
    1.  Call Firestore `FirebaseFirestore.instance.runTransaction()`.
    2.  Read current wallet document `users/{uid}/wallets/{walletId}` to retrieve `currentBalance`.
    3.  Assert user budget limits or account validations.
    4.  Update wallet `currentBalance` (e.g., subtracting or adding `amount`).
    5.  Insert the transaction document into `users/{uid}/transactions/`.
    6.  If transaction succeeds, locally refresh Riverpod UI state.

### 4.2 O(1) Dashboard Pre-aggregation (Real-time Analytics Trigger)
To scale beautifully to millions of transactions without reading thousands of documents, we utilize Firestore Triggers.
*   **Workflow**:
    1.  A Cloud Function trigger `exports.onTransactionCreated` listens to `/users/{userId}/transactions/{transactionId}` creations.
    2.  Upon invocation, it calculates the transaction's date string `YYYY-MM-DD` and `YYYY-MM`.
    3.  It runs a Firestore transaction on the `/users/{userId}/stats/{date_string}` document.
    4.  It increments `totalIncome` or `totalExpense` by `amount`.
    5.  It updates the cached wallet balance value within the dashboard stats document.
    6.  The Flutter app listens directly to `/users/{userId}/stats/{today}` and `/users/{userId}/stats/{current_month}`, loading dashboard metrics instantly via exactly **two document reads**.

### 4.3 Decoupled Periodic Engine Scheduler
Managing time-based subscriptions and recurring payments without in-memory timers.
*   **Workflow**:
    1.  **Google Cloud Scheduler** triggers a Cloud Function `exports.processPeriodicScheduler` every hour.
    2.  The Function queries `/users/{userId}/periodic_blueprints` where `isActive == true` and evaluates whether they are due within the hour based on `cronExpression`.
    3.  For each due blueprint:
        - Check if a `periodic_instances` document already exists for this `expectedCycleTime` (Ensuring Idempotency).
        - If not, create a `periodic_instances` document with state `PENDING`.
        - If `autoCommit == true`: immediately trigger a Firestore transaction creating a resolved transaction and adjusting wallet balance.
        - If `autoCommit == false`: invoke FCM to send a rich push notification: *"Your subscription Internet Bill (150 EGP) is due today. Tap to confirm."*

### 4.4 The "Undo" State Machine
Allows users to revert a confirmed transaction cleanly.
*   **Workflow**:
    1.  User clicks "Undo" on a resolved transaction or periodic instance.
    2.  A Firestore transaction:
        - Deletes the `transactions/{transactionId}` document.
        - Restores the original balance of the `wallets/{walletId}` document.
        - Decrements the spent count in `budgets/{budgetId}`.
        - Sets the `periodic_instances/{instanceId}` state back from `RESOLVED` to `PENDING`.
        - Recalculates the daily/monthly stats document aggregates.

---

## 5. Clean Architecture Project Directory Structure (Flutter)

Inside the `lib/` directory, we structure code into a modular **Feature-First Architecture** to isolate features completely.

```text
lib/
├── core/
│   ├── theme/           # Premium Dark Mode styles, HSL custom colors
│   ├── routing/         # GoRouter configurations
│   ├── services/        # Firebase Auth client, Storage client singletons
│   └── utils/           # Date formatters, lowest-denominator converters
├── features/
│   ├── auth/            # Phone OTP pages, logic, Riverpod providers
│   ├── dashboard/       # Rich animated dashboard charts, stat streams
│   ├── wallets/         # Asset tracking cards, wallet creation forms
│   ├── transactions/    # Transaction log lists, custom add transaction pages
│   ├── periodic/        # List of bills, pending notification alert widgets
│   ├── budgets/         # Weekly/Monthly circular progress trackers
│   └── goals/           # Rich Text savings goal checklists
└── main.dart            # Flutter app setup & system initialization
```

---

## 6. Implementation Stages & Phases

### Phase 1: Environment Provisioning (Week 1)
*   Initialize Flutter project with Dart SDK `3.x` with desktop/mobile support.
*   Create Firebase project `sidekick-buddy` in Firebase Console.
*   Configure Firebase CLI and initialize configurations (`firebase.json`, `.firebaserc`).
*   Enable Cloud Firestore, Firebase Authentication (Phone/OTP & Google), and Cloud Storage.

### Phase 2: Database Schema & Local Emulator (Week 1 - 2)
*   Configure Local Firebase Emulators (Firestore, Auth, Functions) for fast local debugging.
*   Establish strict security rules in `firestore.rules` protecting user documents:
    `allow read, write: if request.auth != null && request.auth.uid == userId;`
*   Create model classes (with JSON serialization/deserialization) in Flutter for all DB schemas.

### Phase 3: Core Transaction Logic & ACID Operations (Week 2 - 3)
*   Implement `WalletRepository` and `TransactionRepository` in Flutter.
*   Implement client-side Firestore transactions for creating, deleting, and updating transactions.
*   Ensure full type safety in Dart utilizing Riverpod StateNotifier/Notifier interfaces.

### Phase 4: Cloud Functions & Pre-aggregations (Week 3 - 4)
*   Create Node.js/TypeScript Cloud Functions environment.
*   Write `onTransactionWrite` triggers to compile daily/monthly data rollups into `stats` collection.
*   Write Cloud Scheduler functions executing hourly cron verification for `periodic_blueprints`.
*   Establish Firebase Cloud Messaging deep-link payloads to route tapped notifications to pending transaction lists.

### Phase 5: High-Fidelity UI & Dashboard Polish (Week 4 - 5)
*   Implement dark-mode responsive glassmorphic cards for assets and wallets.
*   Integrate smooth progress charts representing budgets and goal progress.
*   Add micro-animations for transaction insertions and swipe-to-delete events.
