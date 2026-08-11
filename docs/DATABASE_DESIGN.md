# DATABASE DESIGN & SPECIFICATION

> **Project:** Group Fund Management App  
> **Database:** PostgreSQL 15+  
> **ORM:** Prisma 5+  
> **Currency:** VND (Stored as `BIGINT` integer units)  
> **Timezone:** Asia/Ho_Chi_Minh (UTC+7)  

---

## 1. FINANCIAL CORRECTNESS & INVARIANTS

1. **PostgreSQL as Single Source of Truth**: Redis and Client state are caches. PostgreSQL stores all definitive financial truth.
2. **BigInt Money Representation**: Floating-point types (`FLOAT`, `DOUBLE`, `DECIMAL` without precision) are strictly forbidden for currency amounts. All monetary values are represented as `BIGINT` storing whole VND amounts (e.g. `500000` for 500,000 ₫).
3. **Double-Entry Ledger Integrity**:
   - Every transaction affecting fund balances **MUST** produce a `ledger_entries` record.
   - Financial invariant: `balanceBefore + amount = balanceAfter` (for `CREDIT`) and `balanceBefore - amount = balanceAfter` (for `DEBIT`).
4. **Concurrency & Row Locking**:
   - Fund balance updates use atomic PostgreSQL transactions (`prisma.$transaction()`) with explicit row locking (`SELECT ... FOR UPDATE` on `funds` table) to prevent lost updates during concurrent payments.
5. **Financial Immutability**:
   - Financial transactions and ledger entries are **NEVER** hard deleted.
   - Corrections require creating `REVERSAL` or `ADJUSTMENT` transactions with audit log entries.
6. **Soft Delete Scoping**:
   - Users and Groups support soft deletion via `deletedAt`. Financial audit tables (`ledger_entries`, `payment_events`, `audit_logs`) do NOT support soft deletion.

---

## 2. ENUM DEFINITIONS

```prisma
enum UserStatus {
  ACTIVE
  INACTIVE
  BLOCKED
  PENDING
}

enum GroupType {
  FAMILY
  FRIENDS
  CLASS
  CLUB
  TEAM
  COMPANY
  PROJECT
  COMMUNITY
  OTHER
}

enum GroupRole {
  OWNER
  ADMIN
  TREASURER
  ACCOUNTANT
  MODERATOR
  MEMBER
  VIEWER
}

enum FundStatus {
  ACTIVE
  INACTIVE
  ARCHIVED
  FROZEN
}

enum CategoryType {
  INCOME
  EXPENSE
}

enum TransactionType {
  INCOME
  EXPENSE
  TRANSFER
  ADJUSTMENT
  REFUND
  REVERSAL
}

enum TransactionStatus {
  PENDING
  APPROVED
  REJECTED
  COMPLETED
  CANCELLED
  REVERSED
}

enum LedgerEntryType {
  CREDIT
  DEBIT
}

enum ContributionStatus {
  PENDING
  PARTIAL
  PAID
  OVERDUE
  CANCELLED
}

enum AmountType {
  FIXED
  CUSTOM
}

enum Frequency {
  WEEKLY
  MONTHLY
  YEARLY
}

enum PaymentProvider {
  MOMO
  VIETQR
  VNPAY
  ZALOPAY
  BANK_TRANSFER
  CASH
}

enum PaymentStatus {
  CREATED
  INITIATED
  PENDING
  SUCCESS
  FAILED
  CANCELLED
  EXPIRED
  UNKNOWN
  REFUNDED
}

enum DebtStatus {
  PENDING
  PARTIAL
  PAID
  CANCELLED
}

enum PeriodType {
  MONTHLY
  QUARTERLY
  YEARLY
  CUSTOM
}

enum NotificationType {
  PAYMENT_SUCCESS
  PAYMENT_FAILED
  CONTRIBUTION_CREATED
  CONTRIBUTION_DUE
  CONTRIBUTION_OVERDUE
  TRANSACTION_CREATED
  TRANSACTION_APPROVED
  TRANSACTION_REJECTED
  MEMBER_JOINED
  MEMBER_REMOVED
  DEBT_CREATED
  SYSTEM
}
```

---

## 3. TABLE SPECIFICATIONS

### 3.1 `users`
Stores user profile and authentication identity.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Primary key |
| `name` | `VARCHAR(255)` | `NOT NULL` | Full display name |
| `email` | `VARCHAR(255)` | `UNIQUE`, `NULLABLE` | User email address |
| `phone` | `VARCHAR(20)` | `UNIQUE`, `NULLABLE` | User phone number |
| `avatarUrl` | `TEXT` | `NULLABLE` | S3 URL to avatar |
| `passwordHash` | `VARCHAR(255)` | `NOT NULL` | Argon2 / Bcrypt hash |
| `status` | `UserStatus` | `NOT NULL`, `default(ACTIVE)` | Account status |
| `emailVerified` | `BOOLEAN` | `NOT NULL`, `default(false)` | Email verification state |
| `phoneVerified` | `BOOLEAN` | `NOT NULL`, `default(false)` | Phone verification state |
| `lastLoginAt` | `TIMESTAMPTZ` | `NULLABLE` | Last login timestamp |
| `deletedAt` | `TIMESTAMPTZ` | `NULLABLE` | Soft delete timestamp |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation timestamp |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Last update timestamp |

---

### 3.2 `user_sessions`
Manages refresh tokens and device sessions.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Session ID |
| `userId` | `UUID` | `FK(users.id)`, `NOT NULL` | Owner user ID |
| `refreshTokenHash` | `VARCHAR(255)` | `NOT NULL` | Hash of active refresh token |
| `deviceId` | `VARCHAR(255)` | `NOT NULL` | Unique device identifier |
| `deviceName` | `VARCHAR(255)` | `NULLABLE` | Friendly device name |
| `platform` | `VARCHAR(50)` | `NULLABLE` | iOS / Android / Web |
| `ipAddress` | `VARCHAR(45)` | `NULLABLE` | Client IP address |
| `userAgent` | `TEXT` | `NULLABLE` | Browser / App user agent |
| `expiresAt` | `TIMESTAMPTZ` | `NOT NULL` | Session expiry time |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Session creation |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Session last activity |

---

### 3.3 `user_devices`
Stores FCM push tokens for notification dispatch.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Device record ID |
| `userId` | `UUID` | `FK(users.id)`, `NOT NULL` | Associated user |
| `deviceId` | `VARCHAR(255)` | `NOT NULL` | Hardware device ID |
| `platform` | `VARCHAR(50)` | `NOT NULL` | android / ios / web |
| `pushToken` | `TEXT` | `NOT NULL` | Firebase Cloud Messaging token |
| `appVersion` | `VARCHAR(50)` | `NULLABLE` | Mobile application version |
| `lastSeenAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Last ping timestamp |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation time |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Update time |

---

### 3.4 `groups`
Top-level group entity managing members and funds.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Group ID |
| `name` | `VARCHAR(255)` | `NOT NULL` | Group name |
| `description` | `TEXT` | `NULLABLE` | Group description |
| `avatarUrl` | `TEXT` | `NULLABLE` | Group avatar image URL |
| `coverUrl` | `TEXT` | `NULLABLE` | Group header cover URL |
| `type` | `GroupType` | `NOT NULL`, `default(OTHER)` | Category type |
| `ownerId` | `UUID` | `FK(users.id)`, `NOT NULL` | Primary group owner |
| `currency` | `VARCHAR(10)` | `NOT NULL`, `default('VND')` | Base currency code |
| `timezone` | `VARCHAR(50)` | `NOT NULL`, `default('Asia/Ho_Chi_Minh')` | Timezone |
| `requireExpenseApproval` | `BOOLEAN` | `NOT NULL`, `default(false)` | Requires approval for expenses |
| `allowMemberCreateExpense` | `BOOLEAN` | `NOT NULL`, `default(true)` | Members can create expenses |
| `allowPartialPayment` | `BOOLEAN` | `NOT NULL`, `default(true)` | Partial contributions allowed |
| `deletedAt` | `TIMESTAMPTZ` | `NULLABLE` | Soft delete timestamp |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Group creation time |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Group modification time |

---

### 3.5 `group_members`
Junction table linking users to groups with custom roles & nicknames.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Member record ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Parent group ID |
| `userId` | `UUID` | `FK(users.id)`, `NOT NULL` | Associated user ID |
| `nickname` | `VARCHAR(255)` | `NULLABLE` | Group-specific nickname |
| `role` | `GroupRole` | `NOT NULL`, `default(MEMBER)` | Assigned group role |
| `customPermissions` | `TEXT[]` | `NOT NULL`, `default([])` | Custom permission string array |
| `status` | `UserStatus` | `NOT NULL`, `default(ACTIVE)` | Membership status |
| `joinedAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Join timestamp |
| `invitedBy` | `UUID` | `FK(users.id)`, `NULLABLE` | Inviter user ID |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Record creation time |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Record update time |

*Unique Constraint*: `(groupId, userId)`

---

### 3.6 `group_invitations`
Tracks pending email/phone/link group invitations.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Invitation ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `invitedBy` | `UUID` | `FK(users.id)`, `NOT NULL` | Creator user ID |
| `email` | `VARCHAR(255)` | `NULLABLE` | Invitee email |
| `phone` | `VARCHAR(20)` | `NULLABLE` | Invitee phone |
| `inviteCode` | `VARCHAR(100)` | `UNIQUE`, `NOT NULL` | Unique shareable link code |
| `role` | `GroupRole` | `NOT NULL`, `default(MEMBER)` | Assigned target role |
| `expiresAt` | `TIMESTAMPTZ` | `NOT NULL` | Invitation expiration |
| `acceptedAt` | `TIMESTAMPTZ` | `NULLABLE` | Acceptance timestamp |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation time |

---

### 3.7 `funds`
Financial fund containers within a group.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Fund ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `name` | `VARCHAR(255)` | `NOT NULL` | Fund name |
| `description` | `TEXT` | `NULLABLE` | Fund purpose |
| `currency` | `VARCHAR(10)` | `NOT NULL`, `default('VND')` | Currency |
| `initialBalance` | `BIGINT` | `NOT NULL`, `default(0)` | Opening balance |
| `currentBalance` | `BIGINT` | `NOT NULL`, `default(0)` | Denormalized current balance |
| `status` | `FundStatus` | `NOT NULL`, `default(ACTIVE)` | Operational status |
| `createdBy` | `UUID` | `FK(users.id)`, `NOT NULL` | Creator ID |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation time |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Update time |

---

### 3.8 `fund_categories`
Categories for transaction classification.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Category ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fundId` | `UUID` | `FK(funds.id)`, `NULLABLE` | Fund restriction (optional) |
| `name` | `VARCHAR(255)` | `NOT NULL` | Category name |
| `type` | `CategoryType` | `NOT NULL` | INCOME / EXPENSE |
| `icon` | `VARCHAR(100)` | `NULLABLE` | Material / Lucide icon key |
| `description` | `TEXT` | `NULLABLE` | Description |
| `isSystem` | `BOOLEAN` | `NOT NULL`, `default(false)` | Pre-seeded system category |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation timestamp |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Update timestamp |

---

### 3.9 `transactions`
Financial transaction headers.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Transaction ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fundId` | `UUID` | `FK(funds.id)`, `NOT NULL` | Target Fund ID |
| `categoryId` | `UUID` | `FK(fund_categories.id)`, `NOT NULL` | Category ID |
| `createdBy` | `UUID` | `FK(users.id)`, `NOT NULL` | Author user ID |
| `approvedBy` | `UUID` | `FK(users.id)`, `NULLABLE` | Approver user ID |
| `type` | `TransactionType` | `NOT NULL` | Giao dịch (INCOME/EXPENSE/...) |
| `status` | `TransactionStatus` | `NOT NULL`, `default(COMPLETED)` | Status |
| `amount` | `BIGINT` | `NOT NULL` | Amount in whole VND |
| `currency` | `VARCHAR(10)` | `NOT NULL`, `default('VND')` | Currency |
| `description` | `TEXT` | `NOT NULL` | Transaction details |
| `transactionDate` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Financial execution date |
| `paymentMethod` | `PaymentProvider` | `NOT NULL`, `default(CASH)` | Payment provider/method |
| `reference` | `VARCHAR(255)` | `NULLABLE` | External reference number |
| `metadata` | `JSONB` | `NULLABLE` | Arbitrary JSON metadata |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Record creation |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Record update |

---

### 3.10 `transaction_splits`
Expense split details among group members.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Split ID |
| `transactionId` | `UUID` | `FK(transactions.id)`, `NOT NULL` | Parent transaction |
| `memberId` | `UUID` | `FK(group_members.id)`, `NOT NULL` | Target group member |
| `amount` | `BIGINT` | `NOT NULL` | Assigned split amount |
| `status` | `DebtStatus` | `NOT NULL`, `default(PENDING)` | Settlement status of split |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation time |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Update time |

*Check Constraint*: `SUM(transaction_splits.amount) == transactions.amount`

---

### 3.11 `ledger_entries`
Immutable double-entry financial audit log.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Ledger Entry ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fundId` | `UUID` | `FK(funds.id)`, `NOT NULL` | Affected Fund ID |
| `transactionId` | `UUID` | `FK(transactions.id)`, `NOT NULL` | Originating Transaction ID |
| `entryType` | `LedgerEntryType` | `NOT NULL` | CREDIT (+) or DEBIT (-) |
| `amount` | `BIGINT` | `NOT NULL` | Entry amount |
| `balanceBefore` | `BIGINT` | `NOT NULL` | Fund balance prior to entry |
| `balanceAfter` | `BIGINT` | `NOT NULL` | Fund balance following entry |
| `createdBy` | `UUID` | `FK(users.id)`, `NOT NULL` | Actor ID |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Immutable entry timestamp |

---

### 3.12 `contribution_campaigns`
Fundraising / regular collection campaign headers.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Campaign ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fundId` | `UUID` | `FK(funds.id)`, `NOT NULL` | Target destination fund |
| `name` | `VARCHAR(255)` | `NOT NULL` | Campaign name |
| `description` | `TEXT` | `NULLABLE` | Campaign description |
| `amountType` | `AmountType` | `NOT NULL`, `default(FIXED)` | FIXED or CUSTOM |
| `fixedAmount` | `BIGINT` | `NULLABLE` | Fixed contribution requirement |
| `startDate` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Start date |
| `dueDate` | `TIMESTAMPTZ` | `NULLABLE` | Due date |
| `status` | `FundStatus` | `NOT NULL`, `default(ACTIVE)` | Campaign status |
| `createdBy` | `UUID` | `FK(users.id)`, `NOT NULL` | Campaign creator |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Record creation |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Record update |

---

### 3.13 `contributions`
Individual member contribution requests.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Contribution ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fundId` | `UUID` | `FK(funds.id)`, `NOT NULL` | Fund ID |
| `campaignId` | `UUID` | `FK(contribution_campaigns.id)`, `NULLABLE` | Campaign reference |
| `memberId` | `UUID` | `FK(group_members.id)`, `NOT NULL` | Member responsible |
| `requiredAmount` | `BIGINT` | `NOT NULL` | Total target amount |
| `paidAmount` | `BIGINT` | `NOT NULL`, `default(0)` | Cumulative paid amount |
| `remainingAmount` | `BIGINT` | `NOT NULL` | Remaining balance to pay |
| `dueDate` | `TIMESTAMPTZ` | `NULLABLE` | Due date |
| `status` | `ContributionStatus` | `NOT NULL`, `default(PENDING)` | Payment status |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation time |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Update time |

---

### 3.14 `recurring_contributions`
Automated scheduled contribution generator.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Rule ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fundId` | `UUID` | `FK(funds.id)`, `NOT NULL` | Target Fund ID |
| `memberId` | `UUID` | `FK(group_members.id)`, `NOT NULL` | Target Member ID |
| `amount` | `BIGINT` | `NOT NULL` | Recurring amount |
| `frequency` | `Frequency` | `NOT NULL` | WEEKLY / MONTHLY / YEARLY |
| `nextRunAt` | `TIMESTAMPTZ` | `NOT NULL` | Scheduled next run time |
| `startDate` | `TIMESTAMPTZ` | `NOT NULL` | Start boundary |
| `endDate` | `TIMESTAMPTZ` | `NULLABLE` | Optional end boundary |
| `status` | `FundStatus` | `NOT NULL`, `default(ACTIVE)` | Rule status |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation time |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Update time |

---

### 3.15 `payments`
External payment transaction attempts (MoMo, VietQR, etc.).

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Internal Payment ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fundId` | `UUID` | `FK(funds.id)`, `NOT NULL` | Destination Fund ID |
| `userId` | `UUID` | `FK(users.id)`, `NOT NULL` | Payer User ID |
| `contributionId` | `UUID` | `FK(contributions.id)`, `NULLABLE` | Linked contribution ID |
| `transactionId` | `UUID` | `FK(transactions.id)`, `NULLABLE` | Generated transaction ID |
| `provider` | `PaymentProvider` | `NOT NULL`, `default(MOMO)` | Payment Provider |
| `providerOrderId` | `VARCHAR(255)` | `UNIQUE`, `NOT NULL` | Partner order ID (`GF-...`) |
| `providerRequestId` | `VARCHAR(255)` | `UNIQUE`, `NOT NULL` | Partner request ID |
| `providerTransactionId` | `VARCHAR(255)` | `NULLABLE` | Gateway transaction reference |
| `amount` | `BIGINT` | `NOT NULL` | Attempted amount in VND |
| `currency` | `VARCHAR(10)` | `NOT NULL`, `default('VND')` | Currency |
| `status` | `PaymentStatus` | `NOT NULL`, `default(CREATED)` | Payment State |
| `paymentUrl` | `TEXT` | `NULLABLE` | Web payment URL |
| `deeplink` | `TEXT` | `NULLABLE` | Mobile app deep link URL |
| `qrCode` | `TEXT` | `NULLABLE` | Base64 / URL QR Code |
| `paidAt` | `TIMESTAMPTZ` | `NULLABLE` | Gateway confirmation time |
| `failedAt` | `TIMESTAMPTZ` | `NULLABLE` | Gateway failure time |
| `expiresAt` | `TIMESTAMPTZ` | `NOT NULL` | Payment link expiry time |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Record creation |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Record update |

---

### 3.16 `payment_events`
Raw webhook payload log for reconciliation and replay.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Event ID |
| `paymentId` | `UUID` | `FK(payments.id)`, `NULLABLE` | Linked internal Payment ID |
| `provider` | `PaymentProvider` | `NOT NULL` | Payment Gateway |
| `eventType` | `VARCHAR(100)` | `NOT NULL` | Webhook event type (e.g. `IPN`) |
| `providerOrderId` | `VARCHAR(255)` | `NOT NULL` | Order ID in webhook payload |
| `providerRequestId` | `VARCHAR(255)` | `NOT NULL` | Request ID in webhook payload |
| `payload` | `JSONB` | `NOT NULL` | Complete raw JSON payload |
| `signature` | `TEXT` | `NOT NULL` | Payload signature string |
| `signatureValid` | `BOOLEAN` | `NOT NULL` | HMAC verification result |
| `processed` | `BOOLEAN` | `NOT NULL`, `default(false)` | Processing status |
| `processedAt` | `TIMESTAMPTZ` | `NULLABLE` | Worker completion time |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Log reception time |

---

### 3.17 `debts`
Peer-to-peer debt ledgers between group members.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Debt ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fromMemberId` | `UUID` | `FK(group_members.id)`, `NOT NULL` | Debtor member (Nợ) |
| `toMemberId` | `UUID` | `FK(group_members.id)`, `NOT NULL` | Creditor member (Chủ nợ) |
| `amount` | `BIGINT` | `NOT NULL` | Initial debt amount |
| `paidAmount` | `BIGINT` | `NOT NULL`, `default(0)` | Repaid amount |
| `remainingAmount` | `BIGINT` | `NOT NULL` | Outstanding balance |
| `reason` | `TEXT` | `NOT NULL` | Debt origin description |
| `dueDate` | `TIMESTAMPTZ` | `NULLABLE` | Due date |
| `status` | `DebtStatus` | `NOT NULL`, `default(PENDING)` | Debt status |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Record creation |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Record update |

---

### 3.18 `settlements`
Settlement transactions clearing peer-to-peer debts.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Settlement ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `debtId` | `UUID` | `FK(debts.id)`, `NOT NULL` | Associated debt |
| `payerMemberId` | `UUID` | `FK(group_members.id)`, `NOT NULL` | Payer |
| `payeeMemberId` | `UUID` | `FK(group_members.id)`, `NOT NULL` | Payee |
| `amount` | `BIGINT` | `NOT NULL` | Settlement amount |
| `paymentMethod` | `PaymentProvider` | `NOT NULL`, `default(CASH)` | Payment method |
| `reference` | `VARCHAR(255)` | `NULLABLE` | External proof / transaction ref |
| `status` | `TransactionStatus` | `NOT NULL`, `default(COMPLETED)` | Status |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation time |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Update time |

---

### 3.19 `budgets`
Category spending caps and budget planning.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Budget ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NOT NULL` | Group ID |
| `fundId` | `UUID` | `FK(funds.id)`, `NULLABLE` | Target Fund |
| `categoryId` | `UUID` | `FK(fund_categories.id)`, `NOT NULL` | Category budget cap |
| `name` | `VARCHAR(255)` | `NOT NULL` | Budget title |
| `amount` | `BIGINT` | `NOT NULL` | Maximum budget limit |
| `periodType` | `PeriodType` | `NOT NULL`, `default(MONTHLY)` | Period cycle |
| `startDate` | `TIMESTAMPTZ` | `NOT NULL` | Budget start date |
| `endDate` | `TIMESTAMPTZ` | `NOT NULL` | Budget end date |
| `createdBy` | `UUID` | `FK(users.id)`, `NOT NULL` | Author ID |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Record creation |
| `updatedAt` | `TIMESTAMPTZ` | `NOT NULL`, `updatedAt` | Record update |

---

### 3.20 `notifications`
In-app notification records for group users.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Notification ID |
| `userId` | `UUID` | `FK(users.id)`, `NOT NULL` | Target recipient |
| `groupId` | `UUID` | `FK(groups.id)`, `NULLABLE` | Associated group |
| `type` | `NotificationType` | `NOT NULL` | Category type |
| `title` | `VARCHAR(255)` | `NOT NULL` | Header title |
| `message` | `TEXT` | `NOT NULL` | Notification payload text |
| `data` | `JSONB` | `NULLABLE` | Deep-linking routing payload |
| `readAt` | `TIMESTAMPTZ` | `NULLABLE` | Read timestamp |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Creation time |

---

### 3.21 `audit_logs`
System security and data alteration audit records.

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | Audit record ID |
| `actorId` | `UUID` | `FK(users.id)`, `NOT NULL` | Operating user ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NULLABLE` | Context group ID |
| `action` | `VARCHAR(100)` | `NOT NULL` | Action key (`TRANSACTION_REVERSED`) |
| `entity` | `VARCHAR(100)` | `NOT NULL` | Table name (`transactions`) |
| `entityId` | `UUID` | `NOT NULL` | Target row UUID |
| `oldData` | `JSONB` | `NULLABLE` | Snapshot state before change |
| `newData` | `JSONB` | `NULLABLE` | Snapshot state after change |
| `ipAddress` | `VARCHAR(45)` | `NULLABLE` | Client IP address |
| `userAgent` | `TEXT` | `NULLABLE` | Client User Agent |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Immutable event timestamp |

---

### 3.22 `files`
Metadata catalog for uploaded assets (receipts, avatars).

| Column | Type | Constraints | Description |
|---|---|---|---|
| `id` | `UUID` | `PK`, `default(uuid())` | File ID |
| `groupId` | `UUID` | `FK(groups.id)`, `NULLABLE` | Owning group ID |
| `uploadedBy` | `UUID` | `FK(users.id)`, `NOT NULL` | Upload user ID |
| `fileName` | `VARCHAR(255)` | `NOT NULL` | Original file name |
| `fileKey` | `VARCHAR(512)` | `UNIQUE`, `NOT NULL` | Object Storage key |
| `mimeType` | `VARCHAR(100)` | `NOT NULL` | Validated MIME type |
| `fileSize` | `INTEGER` | `NOT NULL` | Size in bytes |
| `bucket` | `VARCHAR(100)` | `NOT NULL` | Storage bucket name |
| `createdAt` | `TIMESTAMPTZ` | `NOT NULL`, `default(now())` | Upload timestamp |

---

## 4. PRISMA SCHEMA (`schema.prisma`)

```prisma
// ============================================================================
// PRISMA SCHEMA FOR GROUP FUND MANAGEMENT APP
// PostgreSQL 15+ Source of Truth
// ============================================================================

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

generator client {
  provider = "prisma-client-js"
}

// ----------------------------------------------------------------------------
// ENUMS
// ----------------------------------------------------------------------------

enum UserStatus {
  ACTIVE
  INACTIVE
  BLOCKED
  PENDING
}

enum GroupType {
  FAMILY
  FRIENDS
  CLASS
  CLUB
  TEAM
  COMPANY
  PROJECT
  COMMUNITY
  OTHER
}

enum GroupRole {
  OWNER
  ADMIN
  TREASURER
  ACCOUNTANT
  MODERATOR
  MEMBER
  VIEWER
}

enum FundStatus {
  ACTIVE
  INACTIVE
  ARCHIVED
  FROZEN
}

enum CategoryType {
  INCOME
  EXPENSE
}

enum TransactionType {
  INCOME
  EXPENSE
  TRANSFER
  ADJUSTMENT
  REFUND
  REVERSAL
}

enum TransactionStatus {
  PENDING
  APPROVED
  REJECTED
  COMPLETED
  CANCELLED
  REVERSED
}

enum LedgerEntryType {
  CREDIT
  DEBIT
}

enum ContributionStatus {
  PENDING
  PARTIAL
  PAID
  OVERDUE
  CANCELLED
}

enum AmountType {
  FIXED
  CUSTOM
}

enum Frequency {
  WEEKLY
  MONTHLY
  YEARLY
}

enum PaymentProvider {
  MOMO
  VIETQR
  VNPAY
  ZALOPAY
  BANK_TRANSFER
  CASH
}

enum PaymentStatus {
  CREATED
  INITIATED
  PENDING
  SUCCESS
  FAILED
  CANCELLED
  EXPIRED
  UNKNOWN
  REFUNDED
}

enum DebtStatus {
  PENDING
  PARTIAL
  PAID
  CANCELLED
}

enum PeriodType {
  MONTHLY
  QUARTERLY
  YEARLY
  CUSTOM
}

enum NotificationType {
  PAYMENT_SUCCESS
  PAYMENT_FAILED
  CONTRIBUTION_CREATED
  CONTRIBUTION_DUE
  CONTRIBUTION_OVERDUE
  TRANSACTION_CREATED
  TRANSACTION_APPROVED
  TRANSACTION_REJECTED
  MEMBER_JOINED
  MEMBER_REMOVED
  DEBT_CREATED
  SYSTEM
}

// ----------------------------------------------------------------------------
// MODELS
// ----------------------------------------------------------------------------

model User {
  id            String     @id @default(uuid()) @db.Uuid
  name          String     @db.VarChar(255)
  email         String?    @unique @db.VarChar(255)
  phone         String?    @unique @db.VarChar(20)
  avatarUrl     String?    @db.Text
  passwordHash  String     @db.VarChar(255)
  status        UserStatus @default(ACTIVE)
  emailVerified Boolean    @default(false)
  phoneVerified Boolean    @default(false)
  lastLoginAt   DateTime?  @db.Timestamptz
  deletedAt     DateTime?  @db.Timestamptz
  createdAt     DateTime   @default(now()) @db.Timestamptz
  updatedAt     DateTime   @updatedAt @db.Timestamptz

  // Relations
  sessions             UserSession[]
  devices              UserDevice[]
  ownedGroups          Group[]                @relation("GroupOwner")
  groupMemberships     GroupMember[]          @relation("MemberUser")
  invitedMembers       GroupMember[]          @relation("InviterUser")
  createdInvitations   GroupInvitation[]      @relation("InvitationCreator")
  createdFunds         Fund[]                 @relation("FundCreator")
  createdTransactions  Transaction[]          @relation("TransactionCreator")
  approvedTransactions Transaction[]          @relation("TransactionApprover")
  ledgerEntries        LedgerEntry[]          @relation("LedgerCreator")
  createdCampaigns     ContributionCampaign[] @relation("CampaignCreator")
  payments             Payment[]              @relation("PayerUser")
  createdBudgets       Budget[]               @relation("BudgetCreator")
  notifications        Notification[]
  auditLogs            AuditLog[]             @relation("AuditActor")
  uploadedFiles        File[]                 @relation("FileUploader")

  @@index([email])
  @@index([phone])
  @@map("users")
}

model UserSession {
  id               String   @id @default(uuid()) @db.Uuid
  userId           String   @db.Uuid
  refreshTokenHash String   @db.VarChar(255)
  deviceId         String   @db.VarChar(255)
  deviceName       String?  @db.VarChar(255)
  platform         String?  @db.VarChar(50)
  ipAddress        String?  @db.VarChar(45)
  userAgent        String?  @db.Text
  expiresAt        DateTime @db.Timestamptz
  createdAt        DateTime @default(now()) @db.Timestamptz
  updatedAt        DateTime @updatedAt @db.Timestamptz

  user User @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@index([userId])
  @@index([deviceId])
  @@map("user_sessions")
}

model UserDevice {
  id         String   @id @default(uuid()) @db.Uuid
  userId     String   @db.Uuid
  deviceId   String   @db.VarChar(255)
  platform   String   @db.VarChar(50)
  pushToken  String   @db.Text
  appVersion String?  @db.VarChar(50)
  lastSeenAt DateTime @default(now()) @db.Timestamptz
  createdAt  DateTime @default(now()) @db.Timestamptz
  updatedAt  DateTime @updatedAt @db.Timestamptz

  user User @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@index([userId])
  @@map("user_devices")
}

model Group {
  id                        String    @id @default(uuid()) @db.Uuid
  name                      String    @db.VarChar(255)
  description               String?   @db.Text
  avatarUrl                 String?   @db.Text
  coverUrl                  String?   @db.Text
  type                      GroupType @default(OTHER)
  ownerId                   String    @db.Uuid
  currency                  String    @default("VND") @db.VarChar(10)
  timezone                  String    @default("Asia/Ho_Chi_Minh") @db.VarChar(50)
  requireExpenseApproval    Boolean   @default(false)
  allowMemberCreateExpense Boolean   @default(true)
  allowPartialPayment       Boolean   @default(true)
  deletedAt                 DateTime? @db.Timestamptz
  createdAt                 DateTime  @default(now()) @db.Timestamptz
  updatedAt                 DateTime  @updatedAt @db.Timestamptz

  owner User @relation("GroupOwner", fields: [ownerId], references: [id])

  // Relations
  members               GroupMember[]
  invitations           GroupInvitation[]
  funds                 Fund[]
  categories            FundCategory[]
  transactions          Transaction[]
  ledgerEntries         LedgerEntry[]
  contributionCampaigns ContributionCampaign[]
  contributions         Contribution[]
  recurringRules        RecurringContribution[]
  payments              Payment[]
  debts                 Debt[]
  settlements           Settlement[]
  budgets               Budget[]
  notifications         Notification[]
  auditLogs             AuditLog[]
  files                 File[]

  @@index([ownerId])
  @@map("groups")
}

model GroupMember {
  id                String     @id @default(uuid()) @db.Uuid
  groupId           String     @db.Uuid
  userId            String     @db.Uuid
  nickname          String?    @db.VarChar(255)
  role              GroupRole  @default(MEMBER)
  customPermissions String[]   @default([])
  status            UserStatus @default(ACTIVE)
  joinedAt          DateTime   @default(now()) @db.Timestamptz
  invitedBy         String?    @db.Uuid
  createdAt         DateTime   @default(now()) @db.Timestamptz
  updatedAt         DateTime   @updatedAt @db.Timestamptz

  group   Group @relation(fields: [groupId], references: [id], onDelete: Cascade)
  user    User  @relation("MemberUser", fields: [userId], references: [id], onDelete: Cascade)
  inviter User? @relation("InviterUser", fields: [invitedBy], references: [id])

  // Relations
  splits           TransactionSplit[]
  contributions    Contribution[]
  recurringRules   RecurringContribution[]
  outgoingDebts    Debt[]                  @relation("DebtorMember")
  incomingDebts    Debt[]                  @relation("CreditorMember")
  payerSettlements Settlement[]            @relation("PayerMember")
  payeeSettlements Settlement[]            @relation("PayeeMember")

  @@unique([groupId, userId])
  @@index([groupId])
  @@index([userId])
  @@map("group_members")
}

model GroupInvitation {
  id         String    @id @default(uuid()) @db.Uuid
  groupId    String    @db.Uuid
  invitedBy  String    @db.Uuid
  email      String?   @db.VarChar(255)
  phone      String?   @db.VarChar(20)
  inviteCode String    @unique @db.VarChar(100)
  role       GroupRole @default(MEMBER)
  expiresAt  DateTime  @db.Timestamptz
  acceptedAt DateTime? @db.Timestamptz
  createdAt  DateTime  @default(now()) @db.Timestamptz

  group   Group @relation(fields: [groupId], references: [id], onDelete: Cascade)
  creator User  @relation("InvitationCreator", fields: [invitedBy], references: [id])

  @@index([groupId])
  @@index([inviteCode])
  @@map("group_invitations")
}

model Fund {
  id             String     @id @default(uuid()) @db.Uuid
  groupId        String     @db.Uuid
  name           String     @db.VarChar(255)
  description    String?    @db.Text
  currency       String     @default("VND") @db.VarChar(10)
  initialBalance BigInt     @default(0)
  currentBalance BigInt     @default(0)
  status         FundStatus @default(ACTIVE)
  createdBy      String     @db.Uuid
  createdAt      DateTime   @default(now()) @db.Timestamptz
  updatedAt      DateTime   @updatedAt @db.Timestamptz

  group   Group @relation(fields: [groupId], references: [id], onDelete: Cascade)
  creator User  @relation("FundCreator", fields: [createdBy], references: [id])

  // Relations
  categories            FundCategory[]
  transactions          Transaction[]
  ledgerEntries         LedgerEntry[]
  contributionCampaigns ContributionCampaign[]
  contributions         Contribution[]
  recurringRules        RecurringContribution[]
  payments              Payment[]
  budgets               Budget[]

  @@index([groupId])
  @@map("funds")
}

model FundCategory {
  id          String       @id @default(uuid()) @db.Uuid
  groupId     String       @db.Uuid
  fundId      String?      @db.Uuid
  name        String       @db.VarChar(255)
  type        CategoryType
  icon        String?      @db.VarChar(100)
  description String?      @db.Text
  isSystem    Boolean      @default(false)
  createdAt   DateTime     @default(now()) @db.Timestamptz
  updatedAt   DateTime     @updatedAt @db.Timestamptz

  group Group @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fund  Fund? @relation(fields: [fundId], references: [id], onDelete: SetNull)

  // Relations
  transactions Transaction[]
  budgets      Budget[]

  @@index([groupId])
  @@index([fundId])
  @@map("fund_categories")
}

model Transaction {
  id              String            @id @default(uuid()) @db.Uuid
  groupId         String            @db.Uuid
  fundId          String            @db.Uuid
  categoryId      String            @db.Uuid
  createdBy       String            @db.Uuid
  approvedBy      String?           @db.Uuid
  type            TransactionType
  status          TransactionStatus @default(COMPLETED)
  amount          BigInt
  currency        String            @default("VND") @db.VarChar(10)
  description     String            @db.Text
  transactionDate DateTime          @default(now()) @db.Timestamptz
  paymentMethod   PaymentProvider   @default(CASH)
  reference       String?           @db.VarChar(255)
  metadata        Json?             @db.JsonB
  createdAt       DateTime          @default(now()) @db.Timestamptz
  updatedAt       DateTime          @updatedAt @db.Timestamptz

  group    Group        @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fund     Fund         @relation(fields: [fundId], references: [id])
  category FundCategory @relation(fields: [categoryId], references: [id])
  creator  User         @relation("TransactionCreator", fields: [createdBy], references: [id])
  approver User?        @relation("TransactionApprover", fields: [approvedBy], references: [id])

  // Relations
  splits        TransactionSplit[]
  ledgerEntries LedgerEntry[]
  payments      Payment[]

  @@index([groupId])
  @@index([fundId])
  @@index([categoryId])
  @@index([createdAt])
  @@index([transactionDate])
  @@map("transactions")
}

model TransactionSplit {
  id            String     @id @default(uuid()) @db.Uuid
  transactionId String     @db.Uuid
  memberId      String     @db.Uuid
  amount        BigInt
  status        DebtStatus @default(PENDING)
  createdAt     DateTime   @default(now()) @db.Timestamptz
  updatedAt     DateTime   @updatedAt @db.Timestamptz

  transaction Transaction @relation(fields: [transactionId], references: [id], onDelete: Cascade)
  member      GroupMember @relation(fields: [memberId], references: [id])

  @@index([transactionId])
  @@index([memberId])
  @@map("transaction_splits")
}

model LedgerEntry {
  id            String          @id @default(uuid()) @db.Uuid
  groupId       String          @db.Uuid
  fundId        String          @db.Uuid
  transactionId String          @db.Uuid
  entryType     LedgerEntryType
  amount        BigInt
  balanceBefore BigInt
  balanceAfter  BigInt
  createdBy     String          @db.Uuid
  createdAt     DateTime        @default(now()) @db.Timestamptz

  group       Group       @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fund        Fund        @relation(fields: [fundId], references: [id])
  transaction Transaction @relation(fields: [transactionId], references: [id])
  creator     User        @relation("LedgerCreator", fields: [createdBy], references: [id])

  @@index([groupId])
  @@index([fundId])
  @@index([transactionId])
  @@index([createdAt])
  @@map("ledger_entries")
}

model ContributionCampaign {
  id          String     @id @default(uuid()) @db.Uuid
  groupId     String     @db.Uuid
  fundId      String     @db.Uuid
  name        String     @db.VarChar(255)
  description String?    @db.Text
  amountType  AmountType @default(FIXED)
  fixedAmount BigInt?
  startDate   DateTime   @default(now()) @db.Timestamptz
  dueDate     DateTime?  @db.Timestamptz
  status      FundStatus @default(ACTIVE)
  createdBy   String     @db.Uuid
  createdAt   DateTime   @default(now()) @db.Timestamptz
  updatedAt   DateTime   @updatedAt @db.Timestamptz

  group   Group @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fund    Fund  @relation(fields: [fundId], references: [id])
  creator User  @relation("CampaignCreator", fields: [createdBy], references: [id])

  // Relations
  contributions Contribution[]

  @@index([groupId])
  @@index([fundId])
  @@map("contribution_campaigns")
}

model Contribution {
  id              String             @id @default(uuid()) @db.Uuid
  groupId         String             @db.Uuid
  fundId          String             @db.Uuid
  campaignId      String?            @db.Uuid
  memberId        String             @db.Uuid
  requiredAmount  BigInt
  paidAmount      BigInt             @default(0)
  remainingAmount BigInt
  dueDate         DateTime?          @db.Timestamptz
  status          ContributionStatus @default(PENDING)
  createdAt       DateTime           @default(now()) @db.Timestamptz
  updatedAt       DateTime           @updatedAt @db.Timestamptz

  group    Group                 @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fund     Fund                  @relation(fields: [fundId], references: [id])
  campaign ContributionCampaign? @relation(fields: [campaignId], references: [id], onDelete: SetNull)
  member   GroupMember           @relation(fields: [memberId], references: [id])

  // Relations
  payments Payment[]

  @@index([groupId])
  @@index([fundId])
  @@index([memberId])
  @@index([status])
  @@index([dueDate])
  @@map("contributions")
}

model RecurringContribution {
  id        String     @id @default(uuid()) @db.Uuid
  groupId   String     @db.Uuid
  fundId    String     @db.Uuid
  memberId  String     @db.Uuid
  amount    BigInt
  frequency Frequency
  nextRunAt DateTime   @db.Timestamptz
  startDate DateTime   @db.Timestamptz
  endDate   DateTime?  @db.Timestamptz
  status    FundStatus @default(ACTIVE)
  createdAt DateTime   @default(now()) @db.Timestamptz
  updatedAt DateTime   @updatedAt @db.Timestamptz

  group  Group       @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fund   Fund        @relation(fields: [fundId], references: [id])
  member GroupMember @relation(fields: [memberId], references: [id])

  @@index([groupId])
  @@index([nextRunAt])
  @@map("recurring_contributions")
}

model Payment {
  id                    String          @id @default(uuid()) @db.Uuid
  groupId               String          @db.Uuid
  fundId                String          @db.Uuid
  userId                String          @db.Uuid
  contributionId        String?         @db.Uuid
  transactionId         String?         @db.Uuid
  provider              PaymentProvider @default(MOMO)
  providerOrderId       String          @unique @db.VarChar(255)
  providerRequestId     String          @unique @db.VarChar(255)
  providerTransactionId String?         @db.VarChar(255)
  amount                BigInt
  currency              String          @default("VND") @db.VarChar(10)
  status                PaymentStatus   @default(CREATED)
  paymentUrl            String?         @db.Text
  deeplink              String?         @db.Text
  qrCode                String?         @db.Text
  paidAt                DateTime?       @db.Timestamptz
  failedAt              DateTime?       @db.Timestamptz
  expiresAt             DateTime        @db.Timestamptz
  createdAt             DateTime        @default(now()) @db.Timestamptz
  updatedAt             DateTime        @updatedAt @db.Timestamptz

  group        Group         @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fund         Fund          @relation(fields: [fundId], references: [id])
  payer        User          @relation("PayerUser", fields: [userId], references: [id])
  contribution Contribution? @relation(fields: [contributionId], references: [id])
  transaction  Transaction?  @relation(fields: [transactionId], references: [id])

  // Relations
  events PaymentEvent[]

  @@index([groupId])
  @@index([userId])
  @@index([providerOrderId])
  @@index([providerRequestId])
  @@index([status])
  @@map("payments")
}

model PaymentEvent {
  id                String          @id @default(uuid()) @db.Uuid
  paymentId         String?         @db.Uuid
  provider          PaymentProvider
  eventType         String          @db.VarChar(100)
  providerOrderId   String          @db.VarChar(255)
  providerRequestId String          @db.VarChar(255)
  payload           Json            @db.JsonB
  signature         String          @db.Text
  signatureValid    Boolean
  processed         Boolean         @default(false)
  processedAt       DateTime?       @db.Timestamptz
  createdAt         DateTime        @default(now()) @db.Timestamptz

  payment Payment? @relation(fields: [paymentId], references: [id], onDelete: SetNull)

  @@index([paymentId])
  @@index([providerOrderId])
  @@map("payment_events")
}

model Debt {
  id              String     @id @default(uuid()) @db.Uuid
  groupId         String     @db.Uuid
  fromMemberId    String     @db.Uuid
  toMemberId      String     @db.Uuid
  amount          BigInt
  paidAmount      BigInt     @default(0)
  remainingAmount BigInt
  reason          String     @db.Text
  dueDate         DateTime?  @db.Timestamptz
  status          DebtStatus @default(PENDING)
  createdAt       DateTime   @default(now()) @db.Timestamptz
  updatedAt       DateTime   @updatedAt @db.Timestamptz

  group      Group       @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fromMember GroupMember @relation("DebtorMember", fields: [fromMemberId], references: [id])
  toMember   GroupMember @relation("CreditorMember", fields: [toMemberId], references: [id])

  // Relations
  settlements Settlement[]

  @@index([groupId])
  @@index([fromMemberId])
  @@index([toMemberId])
  @@map("debts")
}

model Settlement {
  id            String            @id @default(uuid()) @db.Uuid
  groupId       String            @db.Uuid
  debtId        String            @db.Uuid
  payerMemberId String            @db.Uuid
  payeeMemberId String            @db.Uuid
  amount        BigInt
  paymentMethod PaymentProvider   @default(CASH)
  reference     String?           @db.VarChar(255)
  status        TransactionStatus @default(COMPLETED)
  createdAt     DateTime          @default(now()) @db.Timestamptz
  updatedAt     DateTime          @updatedAt @db.Timestamptz

  group       Group       @relation(fields: [groupId], references: [id], onDelete: Cascade)
  debt        Debt        @relation(fields: [debtId], references: [id])
  payerMember GroupMember @relation("PayerMember", fields: [payerMemberId], references: [id])
  payeeMember GroupMember @relation("PayeeMember", fields: [payeeMemberId], references: [id])

  @@index([groupId])
  @@index([debtId])
  @@map("settlements")
}

model Budget {
  id         String     @id @default(uuid()) @db.Uuid
  groupId    String     @db.Uuid
  fundId     String?    @db.Uuid
  categoryId String     @db.Uuid
  name       String     @db.VarChar(255)
  amount     BigInt
  periodType PeriodType @default(MONTHLY)
  startDate  DateTime   @db.Timestamptz
  endDate    DateTime   @db.Timestamptz
  createdBy  String     @db.Uuid
  createdAt  DateTime   @default(now()) @db.Timestamptz
  updatedAt  DateTime   @updatedAt @db.Timestamptz

  group    Group        @relation(fields: [groupId], references: [id], onDelete: Cascade)
  fund     Fund?        @relation(fields: [fundId], references: [id], onDelete: SetNull)
  category FundCategory @relation(fields: [categoryId], references: [id])
  creator  User         @relation("BudgetCreator", fields: [createdBy], references: [id])

  @@index([groupId])
  @@index([categoryId])
  @@map("budgets")
}

model Notification {
  id        String           @id @default(uuid()) @db.Uuid
  userId    String           @db.Uuid
  groupId   String?          @db.Uuid
  type      NotificationType
  title     String           @db.VarChar(255)
  message   String           @db.Text
  data      Json?            @db.JsonB
  readAt    DateTime?        @db.Timestamptz
  createdAt DateTime         @default(now()) @db.Timestamptz

  user  User   @relation(fields: [userId], references: [id], onDelete: Cascade)
  group Group? @relation(fields: [groupId], references: [id], onDelete: SetNull)

  @@index([userId])
  @@index([readAt])
  @@map("notifications")
}

model AuditLog {
  id        String   @id @default(uuid()) @db.Uuid
  actorId   String   @db.Uuid
  groupId   String?  @db.Uuid
  action    String   @db.VarChar(100)
  entity    String   @db.VarChar(100)
  entityId  String   @db.Uuid
  oldData   Json?    @db.JsonB
  newData   Json?    @db.JsonB
  ipAddress String?  @db.VarChar(45)
  userAgent String?  @db.Text
  createdAt DateTime @default(now()) @db.Timestamptz

  actor User   @relation("AuditActor", fields: [actorId], references: [id])
  group Group? @relation(fields: [groupId], references: [id], onDelete: SetNull)

  @@index([groupId])
  @@index([entity, entityId])
  @@index([createdAt])
  @@map("audit_logs")
}

model File {
  id         String   @id @default(uuid()) @db.Uuid
  groupId    String?  @db.Uuid
  uploadedBy String   @db.Uuid
  fileName   String   @db.VarChar(255)
  fileKey    String   @unique @db.VarChar(512)
  mimeType   String   @db.VarChar(100)
  fileSize   Int
  bucket     String   @db.VarChar(100)
  createdAt  DateTime @default(now()) @db.Timestamptz

  group    Group? @relation(fields: [groupId], references: [id], onDelete: SetNull)
  uploader User   @relation("FileUploader", fields: [uploadedBy], references: [id])

  @@index([groupId])
  @@index([uploadedBy])
  @@map("files")
}
```
