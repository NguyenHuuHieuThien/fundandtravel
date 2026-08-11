# PROJECT_GUIDE.md

# GROUP FUND MANAGEMENT APP

> **Version:** 2.0.0
> **Architecture:** Mobile-first
> **Frontend:** Flutter
> **Backend:** Node.js + Express + TypeScript
> **Database:** PostgreSQL
> **ORM:** Prisma
> **Cache:** Redis
> **Queue:** BullMQ
> **Realtime:** Socket.IO
> **Payment:** MoMo API
> **Storage:** S3-compatible storage
> **Deployment:** Docker
> **Primary Currency:** VND
> **Primary Timezone:** Asia/Ho_Chi_Minh

---

# 1. PROJECT OVERVIEW

## 1.1. Mục tiêu

Xây dựng một ứng dụng quản lý quỹ dành cho:

* Gia đình
* Nhóm bạn bè
* Lớp học
* Câu lạc bộ
* Đội nhóm
* Nhóm thể thao
* Nhóm dự án
* Cộng đồng
* Hội đồng hương
* Tổ chức nhỏ

Ứng dụng cho phép người dùng:

* Tạo nhóm
* Mời thành viên
* Phân quyền
* Tạo nhiều quỹ
* Quản lý thu
* Quản lý chi
* Tạo kỳ đóng quỹ
* Theo dõi thành viên đã đóng/chưa đóng
* Thanh toán bằng MoMo
* Theo dõi công nợ
* Chia tiền
* Duyệt khoản chi
* Quản lý ngân sách
* Theo dõi số dư
* Xem báo cáo
* Nhận thông báo
* Realtime
* Audit lịch sử
* Export dữ liệu

---

# 2. CORE PRINCIPLE

Đây **không phải CRUD app thông thường**.

Hệ thống phải được xây dựng theo nguyên tắc:

```text
Financial Correctness
        ↓
Data Integrity
        ↓
Security
        ↓
Authorization
        ↓
Auditability
        ↓
Performance
        ↓
UX
```

Không được hy sinh tính chính xác tài chính để đơn giản hóa implementation.

---

# 3. TECHNOLOGY STACK

## 3.1. Mobile

```text
Flutter
Dart
Material 3
Riverpod
Dio
GoRouter
Freezed
json_serializable
Flutter Secure Storage
Socket.IO Client
```

Có thể sử dụng thêm package nếu thật sự cần.

Không được thêm dependency chỉ để giải quyết vấn đề nhỏ nếu Flutter/Dart có thể xử lý trực tiếp.

---

# 4. BACKEND

```text
Node.js
Express
TypeScript
Prisma
PostgreSQL
Redis
BullMQ
Socket.IO
JWT
Argon2 hoặc bcrypt
Zod hoặc class-validator
Pino
Swagger/OpenAPI
```

Backend phải được thiết kế:

```text
REST API
+
WebSocket
+
Background Jobs
+
Payment Integration
```

---

# 5. DATABASE

Sử dụng:

```text
PostgreSQL
```

PostgreSQL là source of truth duy nhất cho dữ liệu tài chính.

Không sử dụng:

```text
Redis
Flutter local storage
Memory
```

làm nguồn dữ liệu tài chính chính.

---

# 6. WHY POSTGRESQL

PostgreSQL được chọn vì hệ thống cần:

```text
ACID
Foreign Key
Unique Constraint
Transaction
Row Lock
Index
Aggregation
Consistency
```

Các thao tác như:

```text
Payment SUCCESS
Contribution PAID
Transaction COMPLETED
Ledger CREATED
Fund Balance UPDATED
```

phải được xử lý trong database transaction.

---

# 7. ARCHITECTURE

```text
                    ┌──────────────────────┐
                    │      Flutter App     │
                    │                      │
                    │ Android              │
                    │ iOS                  │
                    │ Tablet               │
                    │ Desktop (future)     │
                    └──────────┬───────────┘
                               │
                         HTTPS / REST
                               │
                         WebSocket
                               │
                    ┌──────────▼───────────┐
                    │    Node.js Express   │
                    │       Backend        │
                    └──────────┬───────────┘
                               │
             ┌─────────────────┼──────────────────┐
             │                 │                  │
             ▼                 ▼                  ▼
       ┌──────────┐      ┌──────────┐      ┌────────────┐
       │PostgreSQL│      │  Redis   │      │   MoMo     │
       │          │      │          │      │    API     │
       └──────────┘      └────┬─────┘      └────────────┘
                              │
                           BullMQ
                              │
                   ┌──────────┼──────────┐
                   ▼          ▼          ▼
              Notification  Payment    Reports
```

---

# 8. REPOSITORY STRUCTURE

```text
group-fund-app/

├── docs/
│   ├── PROJECT_GUIDE.md
│   ├── ARCHITECTURE.md
│   ├── DATABASE_DESIGN.md
│   ├── API_SPEC.md
│   ├── MOMO_INTEGRATION.md
│   ├── SECURITY.md
│   ├── DEPLOYMENT.md
│   └── IMPLEMENTATION_STATUS.md
│
├── mobile/
│   ├── lib/
│   ├── test/
│   ├── integration_test/
│   ├── assets/
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
│
├── backend/
│   ├── src/
│   ├── prisma/
│   │   ├── schema.prisma
│   │   └── migrations/
│   ├── test/
│   ├── package.json
│   └── Dockerfile
│
├── infrastructure/
│   ├── nginx/
│   ├── docker/
│   └── scripts/
│
├── docker-compose.yml
├── .env.example
├── .gitignore
└── README.md
```

---

# 9. MOBILE ARCHITECTURE

Flutter sử dụng:

```text
Clean Architecture
+
Feature-first structure
```

Cấu trúc:

```text
mobile/lib/

├── main.dart
│
├── app/
│   ├── app.dart
│   ├── router.dart
│   ├── theme.dart
│   └── config.dart
│
├── core/
│   ├── api/
│   ├── auth/
│   ├── storage/
│   ├── network/
│   ├── errors/
│   ├── utils/
│   ├── constants/
│   └── widgets/
│
├── features/
│
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── groups/
│   ├── members/
│   ├── funds/
│   ├── transactions/
│   ├── contributions/
│   ├── payments/
│   ├── debts/
│   ├── settlements/
│   ├── reports/
│   ├── notifications/
│   └── profile/
│
└── shared/
    ├── models/
    ├── widgets/
    └── extensions/
```

---

# 10. MOBILE ARCHITECTURE RULE

Mỗi feature nên có:

```text
data/
domain/
presentation/
```

Ví dụ:

```text
features/funds/

├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
│
└── presentation/
    ├── providers/
    ├── screens/
    └── widgets/
```

---

# 11. STATE MANAGEMENT

Sử dụng:

```text
Riverpod
```

Phân biệt:

```text
Server State
Local UI State
Authentication State
```

Không lưu financial truth lâu dài trong client state.

---

# 12. LOCAL STORAGE

Có thể lưu:

```text
Access Token
Refresh Token
User preferences
Theme
Language
Selected group
```

Không lưu lâu dài:

```text
Fund balance
Payment success
Transaction status
```

nếu dữ liệu đó có thể thay đổi từ server.

---

# 13. SECURE STORAGE

Token phải lưu bằng:

```text
Flutter Secure Storage
```

Không lưu token vào:

```text
SharedPreferences
Plain text file
SQLite không mã hóa
```

---

# 14. BACKEND STRUCTURE

```text
backend/src/

├── app.ts
├── server.ts
│
├── config/
│
├── common/
│   ├── middleware/
│   ├── errors/
│   ├── validators/
│   ├── auth/
│   ├── logger/
│   └── utils/
│
├── modules/
│
│   ├── auth/
│   ├── users/
│   ├── groups/
│   ├── members/
│   ├── funds/
│   ├── categories/
│   ├── transactions/
│   ├── ledger/
│   ├── contributions/
│   ├── payments/
│   ├── momo/
│   ├── debts/
│   ├── settlements/
│   ├── notifications/
│   ├── reports/
│   ├── files/
│   ├── audit/
│   └── health/
│
├── jobs/
│   ├── payment/
│   ├── notification/
│   ├── recurring/
│   └── reports/
│
└── routes/
```

---

# 15. EXPRESS ARCHITECTURE

Request flow:

```text
Request
 ↓
Helmet
 ↓
CORS
 ↓
Request ID
 ↓
Logger
 ↓
Rate Limit
 ↓
Authentication
 ↓
Authorization
 ↓
Validation
 ↓
Controller
 ↓
Service
 ↓
Repository / Prisma
 ↓
Response
```

Controller không chứa business logic.

Business logic nằm trong service.

---

# 16. API VERSION

Tất cả API:

```text
/api/v1
```

Ví dụ:

```text
GET /api/v1/groups
```

---

# 17. RESPONSE FORMAT

Success:

```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Success",
  "data": {},
  "requestId": "..."
}
```

Error:

```json
{
  "success": false,
  "code": "GROUP_NOT_FOUND",
  "message": "Group not found",
  "data": null,
  "requestId": "..."
}
```

---

# 18. AUTHENTICATION

Hỗ trợ:

```text
Register
Login
Logout
Refresh Token
Forgot Password
Reset Password
Email Verification
Phone Verification
Google Login
```

MVP tối thiểu:

```text
Phone/Email
+
Password
+
Refresh Token
```

---

# 19. JWT

Có:

```text
Access Token
Refresh Token
```

Access Token:

```text
short-lived
```

Refresh Token:

```text
long-lived
```

Refresh token phải có session management.

---

# 20. USER

PostgreSQL table:

```text
users
```

Fields:

```text
id UUID
name
email
phone
avatarUrl
passwordHash
status
emailVerified
phoneVerified
lastLoginAt
createdAt
updatedAt
```

Status:

```text
ACTIVE
INACTIVE
BLOCKED
PENDING
```

---

# 21. USER SESSION

Table:

```text
user_sessions
```

Fields:

```text
id
userId
refreshTokenHash
deviceId
deviceName
platform
ipAddress
userAgent
expiresAt
createdAt
updatedAt
```

---

# 22. GROUP

Table:

```text
groups
```

Fields:

```text
id UUID
name
description
avatarUrl
coverUrl
type
ownerId
currency
timezone
status
createdAt
updatedAt
```

Group types:

```text
FAMILY
FRIENDS
CLASS
CLUB
TEAM
COMPANY
PROJECT
COMMUNITY
OTHER
```

---

# 23. GROUP MEMBER

Table:

```text
group_members
```

Fields:

```text
id
groupId
userId
nickname
role
status
joinedAt
invitedBy
createdAt
updatedAt
```

Unique:

```text
(groupId, userId)
```

---

# 24. ROLES

Default roles:

```text
OWNER
ADMIN
TREASURER
ACCOUNTANT
MODERATOR
MEMBER
VIEWER
```

Role không được dùng một mình để authorize.

Permission mới là source của authorization.

---

# 25. PERMISSION

Permissions:

```text
group.view
group.update
group.delete

member.view
member.invite
member.update
member.remove

fund.view
fund.create
fund.update
fund.delete

category.view
category.create
category.update
category.delete

transaction.view
transaction.create
transaction.update
transaction.approve
transaction.reject
transaction.reverse

contribution.view
contribution.create
contribution.update
contribution.cancel

payment.view
payment.create
payment.retry
payment.query

report.view
report.export

notification.view

audit.view

settings.view
settings.update
```

---

# 26. CUSTOM PERMISSION

Group có thể custom permission.

Ví dụ:

```text
Treasurer:
fund.*
transaction.*
payment.*

Member:
group.view
fund.view
transaction.create
contribution.view
payment.create
```

Không hardcode role logic rải rác trong controller.

---

# 27. FUND

Table:

```text
funds
```

Fields:

```text
id
groupId
name
description
currency
initialBalance
currentBalance
status
createdBy
createdAt
updatedAt
```

Một group có thể có:

```text
Quỹ hoạt động
Quỹ sự kiện
Quỹ từ thiện
Quỹ dự phòng
```

---

# 28. FUND BALANCE

Không được chỉ dựa vào:

```text
currentBalance
```

Mà phải có:

```text
Fund
 +
Ledger
```

`currentBalance` là cached/denormalized balance để đọc nhanh.

Ledger mới là lịch sử tài chính.

---

# 29. CATEGORY

Table:

```text
fund_categories
```

Fields:

```text
id
groupId
fundId
name
type
icon
description
isSystem
createdAt
updatedAt
```

Type:

```text
INCOME
EXPENSE
```

---

# 30. TRANSACTION

Table:

```text
transactions
```

Fields:

```text
id
groupId
fundId
categoryId
createdBy
approvedBy

type
status

amount
currency

description
transactionDate

paymentMethod

reference
metadata

createdAt
updatedAt
```

---

# 31. TRANSACTION TYPE

```text
INCOME
EXPENSE
TRANSFER
ADJUSTMENT
REFUND
REVERSAL
```

---

# 32. TRANSACTION STATUS

```text
PENDING
APPROVED
REJECTED
COMPLETED
CANCELLED
REVERSED
```

---

# 33. MONEY REPRESENTATION

Không sử dụng floating point để tính tiền.

Trong PostgreSQL:

```text
BIGINT
```

lưu số tiền theo đơn vị nhỏ nhất.

Với VND:

```text
500000
```

Không:

```text
500000.50
```

nếu hệ thống chỉ hỗ trợ VND nguyên.

Backend TypeScript phải xử lý tiền an toàn, tránh lỗi floating point.

---

# 34. LEDGER

Table:

```text
ledger_entries
```

Fields:

```text
id
groupId
fundId
transactionId

entryType

amount
balanceBefore
balanceAfter

createdBy
createdAt
```

Entry type:

```text
CREDIT
DEBIT
```

---

# 35. LEDGER RULE

Mọi thay đổi tài chính phải tạo ledger entry.

Ví dụ:

```text
Fund = 0

Income 500000
 ↓
Ledger CREDIT 500000
 ↓
Fund = 500000

Expense 200000
 ↓
Ledger DEBIT 200000
 ↓
Fund = 300000
```

---

# 36. FINANCIAL DATABASE TRANSACTION

Ví dụ:

```text
BEGIN

UPDATE payment

UPDATE contribution

INSERT transaction

INSERT ledger_entry

UPDATE fund

COMMIT
```

Nếu bất kỳ bước nào fail:

```text
ROLLBACK
```

Không được để:

```text
Payment = SUCCESS
Contribution = PAID
Ledger = missing
Fund = old
```

---

# 37. ROW LOCKING

Khi cập nhật fund balance, phải cân nhắc:

```text
SELECT ... FOR UPDATE
```

hoặc cơ chế transaction tương đương của PostgreSQL/Prisma.

Mục tiêu:

```text
Request A
Request B
```

cùng lúc không làm sai balance.

---

# 38. CONCURRENT PAYMENT

Nếu:

```text
A đóng 500k
B đóng 500k
```

cùng lúc:

```text
Fund = 0
```

Expected:

```text
Fund = 1.000.000
```

Không được:

```text
Fund = 500.000
```

do lost update.

---

# 39. CONTRIBUTION

Table:

```text
contributions
```

Fields:

```text
id
groupId
fundId
campaignId
memberId

requiredAmount
paidAmount
remainingAmount

dueDate
status

createdAt
updatedAt
```

Status:

```text
PENDING
PARTIAL
PAID
OVERDUE
CANCELLED
```

---

# 40. CONTRIBUTION CAMPAIGN

Table:

```text
contribution_campaigns
```

Fields:

```text
id
groupId
fundId
name
description

amountType
fixedAmount

startDate
dueDate

status

createdBy
createdAt
updatedAt
```

Amount type:

```text
FIXED
CUSTOM
```

---

# 41. RECURRING CONTRIBUTION

Table:

```text
recurring_contributions
```

Fields:

```text
id
groupId
fundId
memberId

amount
frequency

nextRunAt
startDate
endDate

status

createdAt
updatedAt
```

Frequency:

```text
WEEKLY
MONTHLY
YEARLY
```

---

# 42. PAYMENT ARCHITECTURE

Không để business logic phụ thuộc trực tiếp vào MoMo.

Kiến trúc:

```text
ContributionService
       ↓
PaymentService
       ↓
PaymentProvider
       ↓
MoMoProvider
```

Interface:

```text
PaymentProvider

createPayment()
queryPayment()
verifyWebhook()
handleWebhook()
refundPayment()
```

Sau này có thể:

```text
MoMo
VietQR
VNPay
ZaloPay
Bank
```

mà không thay đổi ContributionService.

---

# 43. PAYMENT TABLE

```text
payments
```

Fields:

```text
id
groupId
fundId
userId
contributionId
transactionId

provider

providerOrderId
providerRequestId
providerTransactionId

amount
currency

status

paymentUrl
deeplink
qrCode

paidAt
failedAt
expiresAt

createdAt
updatedAt
```

---

# 44. PAYMENT STATUS

```text
CREATED
INITIATED
PENDING
SUCCESS
FAILED
CANCELLED
EXPIRED
UNKNOWN
REFUNDED
```

---

# 45. PAYMENT EVENTS

Table:

```text
payment_events
```

Fields:

```text
id
paymentId
provider

eventType

providerOrderId
providerRequestId

payload
signature
signatureValid

processed
processedAt

createdAt
```

Lưu lại callback để:

```text
Debug
Audit
Replay analysis
Reconciliation
```

---

# 46. MOMO CONFIGURATION

`.env`:

```env
MOMO_ENVIRONMENT=sandbox

MOMO_BASE_URL=
MOMO_PARTNER_CODE=
MOMO_ACCESS_KEY=
MOMO_SECRET_KEY=
MOMO_PUBLIC_KEY=

MOMO_REDIRECT_URL=
MOMO_IPN_URL=
```

Production dùng credential production.

Không commit secret.

---

# 47. MOMO PROVIDER

Structure:

```text
backend/src/modules/momo/

├── momo.controller.ts
├── momo.service.ts
├── momo.provider.ts
├── momo.signature.ts
├── momo.types.ts
├── momo.mapper.ts
└── momo.constants.ts
```

---

# 48. CREATE MOMO PAYMENT

Flow:

```text
Flutter
   ↓
POST /api/v1/payments/momo/create
   ↓
Authenticate
   ↓
Check membership
   ↓
Check contribution
   ↓
Validate amount
   ↓
Create Payment
   ↓
Generate orderId
   ↓
Generate requestId
   ↓
Generate signature
   ↓
Call MoMo
   ↓
Return payment information
   ↓
Flutter opens payment
```

---

# 49. ORDER ID

Order ID phải unique.

Format ví dụ:

```text
GF-{timestamp}-{random}
```

Không dùng client-generated order ID làm source of truth.

Backend phải generate.

---

# 50. REQUEST ID

Mỗi create payment request phải có unique request ID.

Không reuse giữa các payment khác nhau.

---

# 51. MOMO SIGNATURE

Signature phải được tạo:

```text
ONLY ON BACKEND
```

Không được đưa:

```text
MOMO_SECRET_KEY
```

vào Flutter.

Không log secret.

Không gửi secret trong API response.

---

# 52. MOMO REDIRECT

Redirect chỉ được dùng để:

```text
Return user to app
```

Không được dùng redirect để tự xác nhận:

```text
Fund credited
Contribution paid
Transaction completed
```

---

# 53. MOMO IPN

Endpoint:

```text
POST /api/v1/payments/momo/ipn
```

IPN:

```text
Không yêu cầu JWT
Không yêu cầu Flutter session
```

Backend phải:

```text
Validate payload
 ↓
Save PaymentEvent
 ↓
Verify signature
 ↓
Find Payment
 ↓
Validate orderId
 ↓
Validate amount
 ↓
Check current state
 ↓
Idempotency
 ↓
Process financial transaction
```

---

# 54. IPN IDEMPOTENCY

Nếu MoMo gửi:

```text
IPN #1 SUCCESS
IPN #2 SUCCESS
IPN #3 SUCCESS
```

chỉ được:

```text
Credit = 1 lần
```

Expected:

```text
Payment = SUCCESS
Contribution = PAID
Transaction = COMPLETED
Ledger = +500000
Fund = +500000
```

Không được:

```text
Fund = +1500000
```

---

# 55. PAYMENT AMOUNT VALIDATION

Backend phải so sánh:

```text
MoMo amount
==
Payment.amount
```

và kiểm tra business rule với:

```text
Contribution.remainingAmount
```

Nếu amount mismatch:

```text
Không credit fund
Payment = UNKNOWN hoặc SECURITY_REVIEW
Audit log
Alert
```

---

# 56. MOMO QUERY

Endpoint nội bộ:

```text
POST /api/v1/payments/:paymentId/query
```

Flow:

```text
Flutter
 ↓
Backend
 ↓
PaymentService
 ↓
MoMoProvider
 ↓
MoMo Query API
 ↓
Update Payment
```

Query dùng khi:

```text
UNKNOWN
PENDING lâu
IPN chưa nhận
User yêu cầu kiểm tra
Reconciliation
```

---

# 57. PAYMENT STATE MACHINE

```text
CREATED
   ↓
INITIATED
   ↓
PENDING
   ├─────────────┐
   ↓             ↓
SUCCESS        FAILED
   │
   ↓
COMPLETED

PENDING
   ↓
EXPIRED

SUCCESS
   ↓
REFUNDED
```

Không cho phép transition tùy ý.

---

# 58. PAYMENT RECONCILIATION

Background job:

```text
PaymentReconciliationJob
```

Tìm:

```text
PENDING
UNKNOWN
```

quá thời gian.

Sau đó query provider.

Nếu SUCCESS:

```text
FinalizePayment()
```

Nếu FAILED:

```text
MarkPaymentFailed()
```

---

# 59. FINALIZE PAYMENT

Hàm này phải là một business operation duy nhất.

```text
finalizeSuccessfulPayment(paymentId)
```

Thực hiện trong PostgreSQL transaction:

```text
Lock Payment
 ↓
Check already processed
 ↓
Lock Contribution
 ↓
Lock Fund
 ↓
Update Payment
 ↓
Update Contribution
 ↓
Create Transaction
 ↓
Create Ledger
 ↓
Update Fund
 ↓
Create Audit
 ↓
COMMIT
```

---

# 60. DUPLICATE PAYMENT PROTECTION

Database phải có unique constraint:

```text
provider + providerOrderId
provider + providerRequestId
```

Ngoài ra business logic phải chống:

```text
same contribution
same member
same payment
```

bị ghi nhận nhiều lần.

---

# 61. TRANSACTION REVERSAL

Không delete financial transaction.

Ví dụ:

```text
Expense 500000
```

muốn hủy:

```text
Create REVERSAL
+500000
```

Ledger cũ vẫn tồn tại.

---

# 62. AUDIT LOG

Table:

```text
audit_logs
```

Fields:

```text
id
actorId
groupId

action
entity
entityId

oldData
newData

ipAddress
userAgent

createdAt
```

Không lưu:

```text
password
JWT
refreshToken
secretKey
```

---

# 63. DEBT

Table:

```text
debts
```

Fields:

```text
id
groupId

fromMemberId
toMemberId

amount
paidAmount
remainingAmount

reason
dueDate
status

createdAt
updatedAt
```

Ví dụ:

```text
A ứng cho nhóm 1.000.000

B nợ A 300.000
C nợ A 300.000
D nợ A 400.000
```

---

# 64. SETTLEMENT

Table:

```text
settlements
```

Dùng để:

```text
Ai nợ ai
Số tiền
Đã thanh toán chưa
```

---

# 65. SPLIT EXPENSE

Table:

```text
transaction_splits
```

Ví dụ:

```text
Expense = 1.000.000

A 400.000
B 300.000
C 300.000
```

Fields:

```text
id
transactionId
memberId
amount
status
```

Tổng split phải bằng transaction amount.

Database/service phải validate:

```text
SUM(splits) == transaction.amount
```

---

# 66. BUDGET

Table:

```text
budgets
```

Fields:

```text
id
groupId
fundId
categoryId

name
amount

periodType
startDate
endDate

createdBy
createdAt
updatedAt
```

Ví dụ:

```text
Ăn uống
Budget = 3.000.000

Spent = 2.700.000

Usage = 90%
```

---

# 67. NOTIFICATION

Table:

```text
notifications
```

Fields:

```text
id
userId
groupId

type
title
message

data

readAt
createdAt
```

Types:

```text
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
```

---

# 68. NOTIFICATION CHANNELS

MVP:

```text
IN_APP
```

Phase tiếp:

```text
PUSH
EMAIL
```

---

# 69. PUSH NOTIFICATION

Flutter sẽ sử dụng:

```text
Firebase Cloud Messaging
```

Backend lưu:

```text
user_devices
```

Fields:

```text
id
userId
deviceId
platform
pushToken
appVersion
lastSeenAt
createdAt
updatedAt
```

---

# 70. REALTIME

Socket.IO.

Rooms:

```text
group:{groupId}
user:{userId}
```

Events:

```text
payment.updated
contribution.updated
transaction.created
transaction.updated
fund.balance.updated
notification.created
member.joined
member.updated
```

---

# 71. REALTIME SECURITY

Không cho client tự join:

```text
group:{groupId}
```

mà chưa kiểm tra:

```text
user belongs to group
```

Server phải authorize room subscription.

---

# 72. REPORTS

Các report:

```text
Fund Summary
Income
Expense
Contribution
Member Contribution
Category
Debt
Settlement
Payment
Budget
```

---

# 73. DASHBOARD

Group dashboard:

```text
Current Balance
Total Income
Total Expense
Total Contribution
Outstanding Contribution
Member Count
Pending Approval
```

Charts:

```text
Income vs Expense
Expense by Category
Contribution Progress
Balance Over Time
```

---

# 74. MEMBER DASHBOARD

```text
My Contribution
My Paid Amount
My Remaining Amount
My Overdue
My Debt
My Recent Transactions
```

---

# 75. GROUP DASHBOARD FLOW

```text
Group
 ↓
Select Fund
 ↓
Dashboard
 ↓
Balance
 ↓
Income
 ↓
Expense
 ↓
Contribution
 ↓
Members
 ↓
Reports
```

---

# 76. MOBILE NAVIGATION

Main navigation:

```text
Home
Groups
Notifications
Profile
```

Trong Group:

```text
Overview
Transactions
Contributions
Members
Funds
Reports
Settings
```

---

# 77. MOBILE UI

Ứng dụng phải ưu tiên mobile.

Mục tiêu:

```text
Android Phone
iPhone
Tablet
```

Responsive layout.

---

# 78. MOBILE HOME

Hiển thị:

```text
My Groups

Recent Activity

Pending Contributions

Payment Status

Notifications
```

---

# 79. GROUP HOME

```text
Current Balance
```

là thông tin nổi bật nhất.

Sau đó:

```text
Income
Expense
Contribution
Recent Activity
```

---

# 80. QUICK ACTIONS

Trong Group:

```text
+ Thu tiền
+ Chi tiền
+ Đóng quỹ
+ Mời thành viên
```

Quick action phải kiểm tra permission.

---

# 81. TRANSACTION SCREEN

Filter:

```text
Date
Fund
Category
Member
Type
Status
Amount
```

Pagination server-side.

---

# 82. CREATE EXPENSE SCREEN

Fields:

```text
Fund
Category
Amount
Description
Date
Attachment
```

Optional:

```text
Split
```

Nếu approval bật:

```text
PENDING
```

---

# 83. CREATE INCOME SCREEN

Fields:

```text
Fund
Category
Amount
Member
Description
Date
Attachment
```

---

# 84. CONTRIBUTION SCREEN

Ví dụ:

```text
Đóng quỹ tháng 08/2026

Target:
10.000.000 ₫

Collected:
7.000.000 ₫

Progress:
70%
```

Danh sách:

```text
Nguyễn A     500.000   PAID
Nguyễn B     500.000   PAID
Nguyễn C     500.000   PENDING
```

---

# 85. PAYMENT SCREEN

Flow:

```text
Contribution
 ↓
Payment Method
 ↓
MoMo
 ↓
Confirm
 ↓
Open MoMo
 ↓
Return App
 ↓
Processing
 ↓
Success / Failed
```

---

# 86. PAYMENT RESULT

States:

```text
PROCESSING
SUCCESS
FAILED
EXPIRED
UNKNOWN
```

Nếu `PROCESSING`:

```text
Đang xác nhận giao dịch...
```

Không tự chuyển thành SUCCESS dựa trên local state.

---

# 87. OFFLINE MODE

MVP:

```text
Read cache
```

Không cho phép offline tạo financial transaction rồi tự sync nếu chưa có conflict strategy rõ ràng.

Các operation tiền:

```text
Require online
```

---

# 88. NETWORK ERROR

Flutter phải có:

```text
No Internet
Timeout
Server Error
Unauthorized
Forbidden
Payment Error
```

UI thân thiện.

Không hiển thị stack trace.

---

# 89. TOKEN REFRESH

Dio interceptor:

```text
Request
 ↓
401
 ↓
Refresh Token
 ↓
Update Access Token
 ↓
Retry request
```

Nếu refresh thất bại:

```text
Logout
 ↓
Login screen
```

Phải chống multiple simultaneous refresh requests.

---

# 90. API CLIENT

Flutter:

```text
Dio
```

Tạo:

```text
core/api/api_client.dart
```

Không gọi Dio trực tiếp trong Widget.

---

# 91. FLUTTER MODELS

Sử dụng:

```text
Freezed
json_serializable
```

Ví dụ:

```text
User
Group
GroupMember
Fund
Transaction
Contribution
Payment
Notification
Report
```

---

# 92. FORM VALIDATION

Validate client để UX tốt.

Nhưng backend phải validate lại.

Không bao giờ coi Flutter validation là security boundary.

---

# 93. DATABASE SCHEMA OVERVIEW

Các bảng chính:

```text
users
user_sessions
user_devices

groups
group_members
group_invitations

funds
fund_categories

transactions
transaction_splits
ledger_entries

contribution_campaigns
contributions
recurring_contributions

payments
payment_events

debts
settlements

budgets

notifications
audit_logs

files
```

---

# 94. DATABASE RELATIONSHIP

```text
User
 │
 ├──────────────┐
 │              │
 ▼              ▼
GroupMember   UserSession
 │
 ▼
Group
 │
 ├── Fund
 │    │
 │    ├── Category
 │    ├── Transaction
 │    │      │
 │    │      └── Ledger
 │    │
 │    └── Contribution
 │             │
 │             └── Payment
 │
 ├── Members
 ├── Debts
 ├── Settlements
 ├── Budgets
 └── Notifications
```

---

# 95. DATABASE CONSTRAINTS

Bắt buộc dùng:

```text
PRIMARY KEY
FOREIGN KEY
UNIQUE
NOT NULL
CHECK
INDEX
```

Các business invariant quan trọng phải được bảo vệ cả ở service layer và database layer khi phù hợp.

---

# 96. IMPORTANT UNIQUE CONSTRAINTS

Ví dụ:

```text
users.email
users.phone

group_members(groupId, userId)

payments(provider, providerOrderId)

payments(provider, providerRequestId)

recurring_contributions unique period key

contributions campaign + member
```

Không tạo duplicate dữ liệu tài chính.

---

# 97. SOFT DELETE

Dữ liệu user/group có thể:

```text
deletedAt
```

Nhưng financial records:

```text
Không hard delete
```

---

# 98. TRANSACTION HISTORY

Financial transaction phải giữ:

```text
createdAt
createdBy
approvedAt
approvedBy
reversedAt
reversedBy
```

nếu nghiệp vụ cần.

---

# 99. AUDIT HISTORY

Ví dụ:

```text
Treasurer sửa Expense:

500.000
→
700.000
```

Audit:

```text
actor
entity
oldData
newData
timestamp
```

---

# 100. FILE STORAGE

Files:

```text
Invoice
Receipt
Payment Proof
Group Avatar
User Avatar
```

Storage:

```text
S3
Cloudflare R2
MinIO
```

PostgreSQL chỉ lưu metadata.

---

# 101. FILE SECURITY

Không expose bucket private trực tiếp.

Dùng:

```text
Signed URL
```

khi cần.

Validate:

```text
mime
size
extension
```

Không tin extension từ client.

---

# 102. REDIS

Redis dùng cho:

```text
Cache
Rate Limit
BullMQ
Socket.IO coordination
Temporary data
```

Không dùng Redis làm financial source of truth.

---

# 103. BULLMQ

Queues:

```text
notifications
emails
push
payment-reconciliation
payment-retry
recurring-contribution
report-export
cleanup
```

---

# 104. BACKGROUND JOB RULE

Job phải idempotent.

Nếu job chạy hai lần:

```text
Không tạo duplicate financial data
```

---

# 105. RECURRING CONTRIBUTION JOB

Flow:

```text
Find active rules
 ↓
Find due rules
 ↓
Check current period
 ↓
Check duplicate
 ↓
Create contribution
 ↓
Create notification
```

---

# 106. PAYMENT RECONCILIATION JOB

Flow:

```text
Find pending/unknown
 ↓
Check expiration
 ↓
Query MoMo
 ↓
Map provider result
 ↓
Finalize payment if success
 ↓
Mark failed if failed
```

---

# 107. RATE LIMIT

Áp dụng cho:

```text
/register
/login
/forgot-password
/payment/create
/payment/query
```

IPN phải có cơ chế bảo vệ riêng để không làm mất callback hợp lệ.

---

# 108. SECURITY

Backend bắt buộc:

```text
Helmet
CORS
Rate Limit
Input Validation
JWT
Refresh Token Rotation
Password Hash
Authorization
Audit
Secure Headers
HTTPS
```

---

# 109. PASSWORD

Dùng:

```text
Argon2
```

hoặc:

```text
bcrypt
```

Không lưu plaintext.

---

# 110. AUTHORIZATION

Mỗi request tới resource phải kiểm tra:

```text
Authenticated?
 ↓
Member of group?
 ↓
Has permission?
 ↓
Owns/accesses resource?
```

---

# 111. GROUP ISOLATION

User thuộc Group A không thể:

```text
GET Group B
GET Fund B
GET Transaction B
GET Payment B
GET Contribution B
```

chỉ bằng cách biết UUID.

Backend phải kiểm tra membership.

---

# 112. UUID

Khuyến nghị sử dụng:

```text
UUID
```

làm primary key cho entity public.

Không expose sequential integer IDs nếu không cần.

---

# 113. PAGINATION

API:

```text
?page=1&limit=20
```

Response:

```json
{
  "items": [],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 100,
    "totalPages": 5
  }
}
```

Không load toàn bộ transaction table.

---

# 114. SORTING

Whitelist:

```text
createdAt
transactionDate
amount
name
```

Không cho client truyền arbitrary SQL/order expression.

---

# 115. SEARCH

Search:

```text
Members
Transactions
Contributions
Funds
```

Backend phải sanitize search input.

---

# 116. API DOCUMENTATION

Swagger:

```text
/api/docs
```

Mỗi endpoint phải có:

```text
Authentication
Permission
Request
Response
Errors
Examples
```

---

# 117. HEALTH CHECK

Endpoint:

```text
GET /api/v1/health
```

Kiểm tra:

```text
PostgreSQL
Redis
Queue
```

Response:

```json
{
  "status": "ok",
  "database": "ok",
  "redis": "ok",
  "timestamp": "..."
}
```

---

# 118. LOGGING

Dùng:

```text
Pino
```

Mỗi request:

```text
requestId
userId
route
method
status
duration
```

Không log:

```text
password
JWT
refreshToken
MoMo secret
API secret
```

---

# 119. PAYMENT LOGGING

Được log:

```text
paymentId
orderId
requestId
amount
status
resultCode
duration
```

Không log:

```text
secretKey
signature secret
authorization credential
```

---

# 120. TESTING STRATEGY

Backend:

```text
Unit Test
Integration Test
E2E Test
```

Flutter:

```text
Unit Test
Widget Test
Integration Test
```

---

# 121. FINANCIAL TEST

Scenario:

```text
Fund = 0

Payment SUCCESS
Amount = 500000
```

Expected:

```text
Payment = SUCCESS
Contribution = PAID
Transaction = COMPLETED
Ledger = CREDIT 500000
Fund = 500000
```

---

# 122. DUPLICATE IPN TEST

Gửi cùng IPN:

```text
3 lần
```

Expected:

```text
1 payment
1 contribution update
1 transaction
1 ledger
Fund +500000
```

---

# 123. CONCURRENT PAYMENT TEST

Hai payment:

```text
A = 500000
B = 500000
```

đồng thời.

Expected:

```text
Fund +1000000
```

Không lost update.

---

# 124. AMOUNT TAMPERING TEST

Client gửi:

```text
amount = 100
```

trong khi contribution:

```text
500000
```

Backend phải reject.

---

# 125. PAYMENT SIGNATURE TEST

Invalid signature:

```text
signature = fake
```

Expected:

```text
No credit
PaymentEvent saved
Audit
Error
```

---

# 126. AUTHORIZATION TEST

User A thuộc Group A.

Thử:

```text
GET Group B
```

Expected:

```text
403
```

---

# 127. ROLE ESCALATION TEST

Member gửi:

```json
{
  "role": "OWNER"
}
```

Backend phải bỏ qua field này nếu user không có quyền thay đổi role.

---

# 128. BALANCE RECONCILIATION

Service:

```text
FundReconciliationService
```

Tính:

```text
initialBalance
+
SUM(CREDIT)
-
SUM(DEBIT)
```

so với:

```text
fund.currentBalance
```

Nếu mismatch:

```text
ALERT
```

Không tự sửa âm thầm.

---

# 129. DATABASE MIGRATION

Prisma:

```text
prisma migrate dev
prisma migrate deploy
```

Production không dùng:

```text
prisma db push
```

để thay đổi schema tùy tiện.

Mọi schema change phải có migration.

---

# 130. PRISMA RULE

Không truy cập database trực tiếp từ controller.

Đúng:

```text
Controller
 ↓
Service
 ↓
Prisma
```

---

# 131. DATABASE TRANSACTION WITH PRISMA

Các operation tài chính phải sử dụng:

```text
prisma.$transaction()
```

và transaction isolation/locking phù hợp.

Đặc biệt:

```text
Finalize Payment
Create Ledger
Update Fund
```

---

# 132. DATABASE INDEXING

Index:

```text
users.email
users.phone

group_members.groupId
group_members.userId

funds.groupId

transactions.groupId
transactions.fundId
transactions.categoryId
transactions.createdAt
transactions.transactionDate

contributions.groupId
contributions.memberId
contributions.status
contributions.dueDate

payments.providerOrderId
payments.providerRequestId
payments.status

ledger_entries.fundId
ledger_entries.createdAt

notifications.userId
notifications.readAt

audit_logs.groupId
audit_logs.createdAt
```

---

# 133. MOBILE ROUTES

```text
/splash

/login
/register
/forgot-password

/home

/groups
/groups/create
/groups/:groupId

/groups/:groupId/overview
/groups/:groupId/members
/groups/:groupId/funds
/groups/:groupId/transactions
/groups/:groupId/contributions
/groups/:groupId/debts
/groups/:groupId/reports
/groups/:groupId/settings

/payment/:paymentId

/notifications

/profile
/settings
```

---

# 134. FLUTTER SCREENS

## Authentication

```text
Splash
Login
Register
Forgot Password
OTP
```

## Main

```text
Home
Groups
Notifications
Profile
```

## Group

```text
Group Dashboard
Members
Funds
Transactions
Contributions
Debts
Reports
Settings
```

## Payment

```text
Payment Confirmation
Payment Processing
Payment Success
Payment Failed
Payment Unknown
```

---

# 135. DESIGN SYSTEM

Flutter phải tạo design system riêng:

```text
AppColors
AppTypography
AppSpacing
AppRadius
AppShadows
AppButtonStyles
AppInputStyles
```

Không hardcode style ở mọi screen.

---

# 136. COMMON WIDGETS

Tạo reusable:

```text
MoneyText
MoneyInput
AmountCard
BalanceCard
MemberAvatar
MemberSelector
FundSelector
CategorySelector
TransactionTile
ContributionProgress
StatusBadge
EmptyState
ErrorState
LoadingState
ConfirmDialog
```

---

# 137. MONEY DISPLAY

Backend:

```text
500000
```

Flutter:

```text
500.000 ₫
```

Tạo:

```text
MoneyFormatter
```

dùng chung.

---

# 138. ERROR HANDLING FLUTTER

Map backend code:

```text
AUTH_REQUIRED
FORBIDDEN
GROUP_NOT_FOUND
FUND_NOT_FOUND
PAYMENT_FAILED
PAYMENT_PENDING
PAYMENT_UNKNOWN
NETWORK_ERROR
SERVER_ERROR
```

thành UI message.

---

# 139. MOBILE PERFORMANCE

Tránh:

```text
Unnecessary rebuild
Large JSON parsing on UI thread
Large image loading
Unbounded lists
```

Dùng:

```text
Pagination
Lazy loading
Cached images
Debounce search
```

---

# 140. MOBILE SECURITY

Không hardcode:

```text
MoMo Secret
Backend Secret
JWT Secret
Database Password
```

trong Flutter.

---

# 141. ENVIRONMENT

Backend:

```env
NODE_ENV=development
PORT=4000

DATABASE_URL=

REDIS_URL=

JWT_ACCESS_SECRET=
JWT_REFRESH_SECRET=

FRONTEND_URL=

MOMO_ENVIRONMENT=sandbox
MOMO_BASE_URL=
MOMO_PARTNER_CODE=
MOMO_ACCESS_KEY=
MOMO_SECRET_KEY=
MOMO_PUBLIC_KEY=
MOMO_REDIRECT_URL=
MOMO_IPN_URL=

STORAGE_ENDPOINT=
STORAGE_BUCKET=
STORAGE_ACCESS_KEY=
STORAGE_SECRET_KEY=
```

---

# 142. FLUTTER ENVIRONMENT

Không commit secret.

Có thể sử dụng:

```text
--dart-define
```

cho:

```text
API_BASE_URL
SENTRY_DSN
ENVIRONMENT
```

Nhưng không dùng để lưu server secrets.

---

# 143. DOCKER

Services:

```text
backend
postgres
redis
worker
nginx
```

Flutter không chạy trong production Docker server.

Flutter được build:

```text
APK
AAB
IPA
```

---

# 144. DOCKER COMPOSE

Development:

```text
docker compose up -d
```

Services:

```text
postgres
redis
backend
worker
```

Frontend Flutter chạy local/device.

---

# 145. PRODUCTION

Production:

```text
Cloudflare
 ↓
Nginx
 ↓
Node.js API
 ↓
PostgreSQL
Redis
Worker
```

Flutter app:

```text
Google Play
App Store
```

---

# 146. WORKER

Worker riêng:

```text
backend/src/worker.ts
```

Xử lý:

```text
Payment reconciliation
Notifications
Push
Email
Recurring contributions
Reports
```

Không để background jobs block Express API.

---

# 147. GRACEFUL SHUTDOWN

Backend phải xử lý:

```text
SIGTERM
SIGINT
```

để:

```text
Stop accepting requests
Finish current jobs
Close Redis
Close PostgreSQL
Close server
```

---

# 148. PAYMENT WEBHOOK AVAILABILITY

MoMo IPN endpoint phải:

```text
Public HTTPS
Stable
Fast
```

Không đặt sau authentication của Flutter.

---

# 149. WEBHOOK PROCESSING

Không thực hiện operation quá nặng trực tiếp trong HTTP callback nếu không cần.

Có thể:

```text
IPN
 ↓
Validate
 ↓
Save event
 ↓
Queue
 ↓
Worker
 ↓
Finalize payment
```

Nhưng payment processing phải có cơ chế đảm bảo callback không bị mất và duplicate được xử lý.

---

# 150. PAYMENT EVENT FLOW

```text
MoMo
 ↓
IPN
 ↓
Express
 ↓
Verify signature
 ↓
Save PaymentEvent
 ↓
Queue
 ↓
Payment Worker
 ↓
Finalize Payment
 ↓
PostgreSQL Transaction
```

---

# 151. PAYMENT WORKER IDEMPOTENCY

Worker nhận cùng event nhiều lần vẫn phải đảm bảo:

```text
Only one financial credit
```

---

# 152. PAYMENT FAILURE

Nếu MoMo trả failure:

```text
Payment = FAILED
```

Không tạo:

```text
Contribution PAID
Transaction COMPLETED
Ledger CREDIT
```

---

# 153. PAYMENT UNKNOWN

Nếu timeout:

```text
Payment = UNKNOWN
```

Không tự chuyển:

```text
FAILED
```

nếu chưa biết provider state.

Phải query lại.

---

# 154. PAYMENT RETRY

Retry tạo payment mới chỉ khi business rule cho phép.

Không tự động tạo nhiều payment đang pending cho cùng contribution.

---

# 155. CONTRIBUTION PARTIAL PAYMENT

Nếu cho phép partial payment:

```text
Required = 1.000.000
Paid = 500.000
Remaining = 500.000
```

Status:

```text
PARTIAL
```

Payment tiếp theo:

```text
500.000
```

Sau đó:

```text
PAID
```

MVP có thể tắt partial payment bằng:

```text
allowPartialPayment = false
```

---

# 156. GROUP SETTINGS

```text
requireExpenseApproval
allowMemberCreateExpense
allowMemberViewAllTransactions
allowMemberInvite
allowMomoPayment
allowDebt
allowSplitExpense
allowPartialPayment

defaultCurrency
timezone
```

---

# 157. REPORT EXPORT

Report nhỏ:

```text
Generate immediately
```

Report lớn:

```text
Create export job
 ↓
BullMQ
 ↓
Generate file
 ↓
Upload storage
 ↓
Notification
 ↓
Download signed URL
```

---

# 158. BACKUP

PostgreSQL phải có:

```text
Automated backup
Retention
Restore test
```

Financial database không được phụ thuộc vào một server duy nhất.

---

# 159. DISASTER RECOVERY

Documentation phải có:

```text
Restore PostgreSQL
Restore Redis if necessary
Redeploy API
Redeploy worker
Rotate secrets
Verify payment state
Reconcile funds
```

---

# 160. MONITORING

Production:

```text
Application Logs
Error Tracking
Metrics
Health Checks
Queue Monitoring
Payment Monitoring
Database Monitoring
```

---

# 161. SENTRY

Có thể tích hợp:

```text
Sentry
```

cho:

```text
Flutter errors
Backend errors
```

Không gửi secrets hoặc sensitive payment payloads vào error tracking.

---

# 162. ADMIN PANEL

Không bắt buộc trong MVP.

Phase sau:

```text
Admin Dashboard
Users
Groups
Payments
Payment Events
Failed Jobs
Audit Logs
System Metrics
```

---

# 163. SYSTEM ADMIN

Có quyền:

```text
View users
Block users
View groups
View payments
View payment events
Retry jobs
View audit logs
```

Không cho admin tùy tiện sửa ledger bằng UI.

---

# 164. FINANCIAL ADMIN ACTION

Nếu cần correction:

Không sửa:

```text
ledger.amount
```

trực tiếp.

Phải tạo:

```text
ADJUSTMENT
```

và audit.

---

# 165. DATA PRIVACY

Chỉ lưu thông tin cần thiết.

Sensitive fields phải được bảo vệ.

Không log:

```text
password
token
payment secret
```

---

# 166. API SECURITY

Validate:

```text
body
params
query
headers
```

Không cho raw SQL từ user input.

Prisma parameterization phải được ưu tiên.

---

# 167. SQL INJECTION

Không dùng raw SQL nếu không cần.

Nếu bắt buộc raw query:

```text
Parameterized query
```

Không nối string SQL trực tiếp từ user input.

---

# 168. CORS

Chỉ allow origin được cấu hình.

Không production:

```text
*
```

---

# 169. HTTPS

Production:

```text
HTTPS only
```

MoMo IPN phải dùng HTTPS public endpoint.

---

# 170. VERSIONING

Khi breaking API:

```text
/api/v2
```

Không âm thầm phá `/api/v1`.

---

# 171. API DOCUMENTATION

Sau mỗi feature:

```text
Update Swagger
Update API_SPEC.md
Update examples
```

---

# 172. IMPLEMENTATION PHASES

## PHASE 0 — INITIALIZATION

Implement:

```text
Repository
Flutter
Express
TypeScript
Prisma
PostgreSQL
Redis
Docker
Swagger
ESLint
Prettier
```

Acceptance:

```text
Flutter launches
Backend launches
PostgreSQL connects
Redis connects
Health check works
```

---

# 173. PHASE 1 — DATABASE

Implement:

```text
users
user_sessions
groups
group_members
funds
categories
```

Create migrations.

Seed development data.

---

# 174. PHASE 2 — AUTH

Implement:

```text
Register
Login
Logout
Refresh
Me
Forgot Password
Reset Password
```

Flutter:

```text
Splash
Login
Register
Session restore
Logout
```

---

# 175. PHASE 3 — GROUP

Implement:

```text
Create Group
Update Group
Delete Group
Invite Member
Remove Member
Roles
Permissions
```

---

# 176. PHASE 4 — FUND

Implement:

```text
Create Fund
Update Fund
Categories
Fund Dashboard
Balance
```

---

# 177. PHASE 5 — TRANSACTION

Implement:

```text
Income
Expense
Transfer
Adjustment
Approval
Reverse
Ledger
Balance
```

Acceptance:

```text
Concurrent transaction test passes
Ledger consistent
Balance correct
```

---

# 178. PHASE 6 — CONTRIBUTION

Implement:

```text
Campaign
Contribution
Recurring Contribution
Due Date
Overdue
Partial Payment
```

---

# 179. PHASE 7 — PAYMENT CORE

Implement:

```text
Payment
PaymentEvent
PaymentProvider
PaymentService
State Machine
Idempotency
Reconciliation
```

Chưa tích hợp MoMo thật.

---

# 180. PHASE 8 — MOMO

Implement:

```text
MoMoProvider
Create Payment
Signature
IPN
Query
Retry
Reconciliation
```

Acceptance:

```text
Sandbox create payment
Sandbox success
Sandbox failure
IPN
Duplicate IPN
Invalid signature
Amount mismatch
Query
```

---

# 181. PHASE 9 — FLUTTER PAYMENT

Implement:

```text
Contribution screen
Payment confirmation
Open MoMo
Return app
Processing
Success
Failed
Unknown
```

---

# 182. PHASE 10 — REALTIME

Implement:

```text
Socket.IO
Group rooms
User rooms
Payment events
Transaction events
Contribution events
Balance events
```

---

# 183. PHASE 11 — NOTIFICATION

Implement:

```text
In-app
FCM architecture
Push
Notification settings
```

---

# 184. PHASE 12 — DEBT

Implement:

```text
Debt
Split Expense
Settlement
```

---

# 185. PHASE 13 — BUDGET

Implement:

```text
Budget
Category limit
Usage
Warning
```

---

# 186. PHASE 14 — REPORT

Implement:

```text
Dashboard
Income report
Expense report
Contribution report
Member report
Category report
Debt report
Payment report
Export
```

---

# 187. PHASE 15 — SECURITY

Audit:

```text
Authentication
Authorization
Group isolation
Payment security
IPN security
Rate limiting
Input validation
Secret management
```

---

# 188. PHASE 16 — PRODUCTION

Implement:

```text
Docker
Nginx
HTTPS
PostgreSQL backup
Redis
Worker
Monitoring
Logging
Health check
```

---

# 189. PHASE 17 — RELEASE

Flutter:

```text
Android APK
Android AAB
iOS Archive
```

Production:

```text
API
Worker
PostgreSQL
Redis
Nginx
```

---

# 190. AGENT WORKFLOW

AI Agent phải làm:

```text
1. Read PROJECT_GUIDE.md
2. Analyze requirements
3. Inspect repository
4. Create/update architecture docs
5. Implement one phase
6. Run tests
7. Fix errors
8. Run lint
9. Run typecheck
10. Update documentation
11. Update implementation status
12. Proceed to next phase
```

---

# 191. KHÔNG ĐƯỢC CODE MÙ

Trước khi sửa code:

```text
Inspect existing files
Inspect dependencies
Inspect database
Inspect API
Inspect architecture
```

Không rewrite toàn bộ project nếu không cần.

---

# 192. KHÔNG TỰ Ý THAY ĐỔI STACK

Không tự ý đổi:

```text
Flutter
Express
PostgreSQL
Prisma
Redis
MoMo
```

sang framework khác nếu không có lý do kỹ thuật rõ ràng.

---

# 193. KHÔNG TỰ Ý THÊM DEPENDENCY

Trước khi thêm package:

```text
Check existing package
Check native compatibility
Check maintenance
Check license
Check necessity
```

---

# 194. DEFINITION OF DONE

Feature chỉ hoàn thành khi:

```text
[ ] Database
[ ] Migration
[ ] Backend service
[ ] API
[ ] Swagger
[ ] Authorization
[ ] Flutter UI
[ ] Loading state
[ ] Error state
[ ] Empty state
[ ] Tests
[ ] Lint
[ ] Typecheck
[ ] Documentation
```

---

# 195. PAYMENT DEFINITION OF DONE

Payment chỉ hoàn thành khi:

```text
[ ] Payment model
[ ] Payment event
[ ] Provider abstraction
[ ] MoMo provider
[ ] Signature
[ ] Create API
[ ] IPN
[ ] Query
[ ] Idempotency
[ ] Amount validation
[ ] State machine
[ ] Reconciliation
[ ] Retry
[ ] Audit
[ ] Unit tests
[ ] Integration tests
[ ] Sandbox test
```

---

# 196. FINAL PAYMENT FLOW

```text
                    Flutter
                       │
                       ▼
              Create Contribution
                       │
                       ▼
                Create Payment
                       │
                       ▼
                PaymentService
                       │
                       ▼
                  MoMoProvider
                       │
                       ▼
                    MoMo API
                       │
                       ▼
                User Payment
                       │
             ┌─────────┴─────────┐
             │                   │
             ▼                   ▼
          Redirect              IPN
             │                   │
             │                   ▼
             │            Verify Signature
             │                   │
             │                   ▼
             │             PaymentEvent
             │                   │
             │                   ▼
             │             Payment Worker
             │                   │
             │                   ▼
             │           PostgreSQL Transaction
             │                   │
             │       ┌───────────┼────────────┐
             │       │           │            │
             │       ▼           ▼            ▼
             │    Payment   Contribution   Transaction
             │                                  │
             │                                  ▼
             │                                Ledger
             │                                  │
             │                                  ▼
             │                                 Fund
             │
             ▼
       Flutter checks
       backend status
             │
             ▼
       SUCCESS / FAILED
```

---

# 197. FINAL FINANCIAL FLOW

```text
Payment
   ↓
Contribution
   ↓
Transaction
   ↓
Ledger
   ↓
Fund Balance
   ↓
Dashboard
   ↓
Notification
   ↓
Realtime
```

Không được bỏ qua Ledger.

---

# 198. FINAL DATABASE FLOW

```text
users
   │
   ▼
group_members
   │
   ▼
groups
   │
   ├───────────────┐
   ▼               ▼
funds          contribution_campaigns
   │               │
   ▼               ▼
categories    contributions
   │               │
   ▼               ▼
transactions     payments
   │               │
   ▼               ▼
ledger_entries payment_events
   │
   ▼
fund.currentBalance
```

---

# 199. FINAL ACCEPTANCE TEST

## Scenario

```text
User A
 ↓
Create Group
 ↓
Create Fund
 ↓
Invite B/C/D
 ↓
Create Contribution Campaign
 ↓
Contribution A = 500000
 ↓
A selects MoMo
 ↓
Backend creates Payment
 ↓
MoMo payment
 ↓
MoMo IPN
 ↓
Verify signature
 ↓
Payment SUCCESS
 ↓
Contribution PAID
 ↓
Transaction COMPLETED
 ↓
Ledger CREDIT 500000
 ↓
Fund Balance +500000
 ↓
Realtime event
 ↓
Notification
```

Expected:

```text
Payment = SUCCESS
Contribution = PAID
Transaction = COMPLETED
Ledger = +500000
Fund Balance = 500000
```

---

# 200. DUPLICATE IPN ACCEPTANCE

Gửi cùng IPN 3 lần.

Expected:

```text
Payment records = 1
Contribution update = 1
Transaction = 1
Ledger = 1
Fund credit = 500000
```

Không được:

```text
Fund = 1500000
```

---

# 201. CONCURRENT PAYMENT ACCEPTANCE

Hai thành viên đồng thời đóng:

```text
A = 500000
B = 500000
```

Expected:

```text
Fund += 1000000
```

Ledger:

```text
+500000
+500000
```

Balance cuối:

```text
1000000
```

---

# 202. INVALID PAYMENT ACCEPTANCE

Invalid signature:

```text
No fund credit
```

Amount mismatch:

```text
No fund credit
```

Unknown order:

```text
No fund credit
```

Duplicate IPN:

```text
No duplicate credit
```

---

# 203. AUTHORIZATION ACCEPTANCE

User A thuộc Group A.

User A truy cập:

```text
Group B
Fund B
Transaction B
Contribution B
Payment B
```

Expected:

```text
403 Forbidden
```

---

# 204. PRODUCTION SECURITY ACCEPTANCE

Không có secret trong:

```text
Git
Flutter APK
Flutter source
Docker image public
Logs
Swagger
API response
Error response
```

---

# 205. IMPLEMENTATION_STATUS

Agent phải tạo:

```text
docs/IMPLEMENTATION_STATUS.md
```

Ví dụ:

```text
# Implementation Status

## Phase 0
[x] Project setup
[x] Docker
[x] PostgreSQL
[x] Redis

## Phase 1
[x] Users
[x] Groups
[x] Members
[x] Funds

## Phase 2
[x] Authentication

## Phase 3
[ ] Transactions

## Phase 4
[ ] Contributions

## Phase 5
[ ] Payment Core

## Phase 6
[ ] MoMo

## Phase 7
[ ] Flutter Payment

## Phase 8
[ ] Realtime

## Phase 9
[ ] Notifications

## Phase 10
[ ] Reports
```

Agent phải cập nhật file này sau mỗi phase.

---

# 206. REQUIRED DOCUMENTATION

Agent phải tạo:

```text
docs/

PROJECT_GUIDE.md
ARCHITECTURE.md
DATABASE_DESIGN.md
API_SPEC.md
MOMO_INTEGRATION.md
SECURITY.md
DEPLOYMENT.md
IMPLEMENTATION_STATUS.md
```

---

# 207. ARCHITECTURE DOCUMENT

`ARCHITECTURE.md` phải mô tả:

```text
Flutter
Express
PostgreSQL
Prisma
Redis
BullMQ
Socket.IO
MoMo
Storage
Docker
```

và data flow.

---

# 208. DATABASE DOCUMENT

`DATABASE_DESIGN.md` phải chứa:

```text
Every table
Every column
Every enum
Every relation
Every foreign key
Every unique constraint
Every index
Every financial invariant
Every migration rule
```

---

# 209. API DOCUMENT

`API_SPEC.md` phải chứa:

```text
Endpoint
Method
Authentication
Permission
Request
Response
Validation
Error
Pagination
Example
```

---

# 210. MOMO DOCUMENT

`MOMO_INTEGRATION.md` phải chứa:

```text
Environment
Credentials
Create Payment
Signature
Order ID
Request ID
Redirect
IPN
Query
Idempotency
Payment State Machine
Retry
Reconciliation
Failure Handling
Sandbox Testing
Production Checklist
```

---

# 211. SECURITY DOCUMENT

`SECURITY.md` phải chứa:

```text
Authentication
Authorization
JWT
Refresh Token
Password
CORS
Rate Limit
Input Validation
SQL Injection
Payment Security
Webhook Security
Secret Management
Audit
Data Privacy
```

---

# 212. DEPLOYMENT DOCUMENT

`DEPLOYMENT.md` phải chứa:

```text
Server requirements
Docker
PostgreSQL
Redis
Nginx
HTTPS
Environment Variables
Migration
Backup
Restore
Monitoring
Logs
Rollback
```

---

# 213. AGENT FINAL RULES

AI Agent phải luôn nhớ:

```text
Backend is source of truth.

PostgreSQL is financial source of truth.

Flutter is client only.

Redis is not financial source of truth.

MoMo is external payment provider.

Never trust client financial state.

Never trust redirect as payment confirmation.

Always verify payment callback.

Always validate payment amount.

Always implement idempotency.

Always protect against concurrent updates.

Always use database transactions for financial operations.

Never delete completed financial history.

Use reversal/adjustment instead.

Always maintain audit logs.

Always check group membership.

Always check permissions.

Never expose secrets.

Never fake payment success.

Never claim a feature is complete without testing.
```

---

# 214. AGENT START INSTRUCTION

Khi nhận repository này, AI Agent phải làm đúng thứ tự:

```text
STEP 1
Read PROJECT_GUIDE.md completely.

STEP 2
Inspect repository.

STEP 3
Identify existing code.

STEP 4
Do not delete working code without reason.

STEP 5
Create architecture documentation.

STEP 6
Create PostgreSQL schema using Prisma.

STEP 7
Create migrations.

STEP 8
Create Express backend foundation.

STEP 9
Create Flutter application foundation.

STEP 10
Implement Phase 0.

STEP 11
Run tests.

STEP 12
Implement Phase 1.

STEP 13
Run tests.

STEP 14
Continue phase-by-phase.

STEP 15
After every phase:
- lint
- typecheck
- tests
- documentation
- implementation status

STEP 16
Do not proceed to the next major financial phase if the previous phase has failing tests.

STEP 17
Before implementing MoMo, complete Payment Core abstraction.

STEP 18
Before production deployment, run the full financial/security acceptance suite.
```

---

# 215. FINAL PRODUCT VISION

```text
                    GROUP FUND APP

                         USER
                          │
                          ▼
                        GROUP
                          │
          ┌───────────────┼────────────────┐
          │               │                │
       MEMBERS           FUNDS          SETTINGS
                          │
                 ┌────────┼─────────┐
                 │        │         │
                INCOME  EXPENSE  CONTRIBUTION
                 │        │         │
                 │        │        MoMo
                 │        │         │
                 └────────┼─────────┘
                          │
                        LEDGER
                          │
                     FUND BALANCE
                          │
          ┌───────────────┼────────────────┐
          │               │                │
       REPORTS        NOTIFICATION       AUDIT
```

Mục tiêu cuối cùng của hệ thống:

```text
Tạo nhóm
   ↓
Mời thành viên
   ↓
Tạo quỹ
   ↓
Tạo kỳ đóng quỹ
   ↓
Thành viên đóng tiền
   ↓
MoMo xử lý thanh toán
   ↓
Backend xác minh
   ↓
PostgreSQL transaction
   ↓
Ledger
   ↓
Fund balance
   ↓
Realtime
   ↓
Notification
   ↓
Report
```

# END OF PROJECT_GUIDE.md
