# API SPECIFICATION & PROTOCOL SPECIFICATION

> **Application:** Group Fund Management App  
> **Version:** 2.0.0  
> **Base URL:** `/api/v1`  
> **Format:** JSON (`Content-Type: application/json`)  
> **Authentication:** Bearer JWT Access Token (`Authorization: Bearer <token>`)  

---

## 1. REST PROTOCOL & STANDARD ENVELOPES

### 1.1 HTTP Response Envelope

#### Standard Success Response (`200 OK`, `201 Created`)
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Operation completed successfully",
  "data": {},
  "requestId": "req-9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d"
}
```

#### Standard Paginated Success Response (`200 OK`)
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Items fetched successfully",
  "data": {
    "items": [],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 150,
      "totalPages": 8
    }
  },
  "requestId": "req-9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d"
}
```

#### Standard Error Response (`400`, `401`, `403`, `404`, `409`, `422`, `500`)
```json
{
  "success": false,
  "code": "INSUFFICIENT_FUND_BALANCE",
  "message": "Fund balance is insufficient for this expense transaction",
  "data": null,
  "requestId": "req-9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d"
}
```

---

### 1.2 Common HTTP Status Codes & Error Codes

| Code | HTTP Status | Error Code Enum | Description |
|---|---|---|---|
| `200` | OK | `SUCCESS` | Request processed successfully |
| `201` | Created | `SUCCESS` | Resource successfully created |
| `400` | Bad Request | `INVALID_INPUT` | Malformed body, missing required fields, or validation error |
| `401` | Unauthorized | `UNAUTHORIZED` | Invalid, missing, or expired JWT Access token |
| `401` | Unauthorized | `TOKEN_EXPIRED` | Access Token has expired (triggers client refresh flow) |
| `403` | Forbidden | `FORBIDDEN` | Insufficient permissions or user does not belong to group |
| `404` | Not Found | `GROUP_NOT_FOUND` | Group UUID does not exist |
| `404` | Not Found | `FUND_NOT_FOUND` | Fund UUID does not exist |
| `404` | Not Found | `TRANSACTION_NOT_FOUND` | Transaction UUID does not exist |
| `409` | Conflict | `USER_ALREADY_EXISTS` | Email or phone number is already registered |
| `409` | Conflict | `MEMBER_ALREADY_IN_GROUP` | User is already a member of the group |
| `422` | Unprocessable | `INSUFFICIENT_FUND_BALANCE` | Fund balance cannot cover the expense |
| `422` | Unprocessable | `AMOUNT_MISMATCH` | Payment amount does not match contribution required amount |
| `429` | Too Many Requests | `RATE_LIMIT_EXCEEDED` | Rate limit threshold reached |
| `500` | Internal Error | `INTERNAL_SERVER_ERROR` | Server exception |

---

## 2. PERMISSION MATRIX

Permissions are enforced at the Group level. Permissions can also be overridden per member via `customPermissions`.

| Permission | OWNER | ADMIN | TREASURER | ACCOUNTANT | MODERATOR | MEMBER | VIEWER |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| `group.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `group.update` | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `group.delete` | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `member.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `member.invite` | ✅ | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ |
| `member.update` | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `member.remove` | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `fund.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `fund.create` | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| `fund.update` | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| `fund.delete` | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `category.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `category.create` | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |
| `category.update` | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |
| `category.delete` | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `transaction.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `transaction.create` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ |
| `transaction.approve` | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| `transaction.reject` | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| `transaction.reverse` | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| `contribution.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `contribution.create` | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |
| `contribution.update` | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |
| `payment.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `payment.create` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ |
| `payment.query` | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |
| `report.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `report.export` | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |
| `audit.view` | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |
| `settings.view` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `settings.update` | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |

---

## 3. COMPLETE ENDPOINT SPECIFICATION BY MODULE

---

### 3.1 AUTHENTICATION & SESSION MODULE (`/auth`)

#### 3.1.1 Register User
- **Endpoint:** `POST /api/v1/auth/register`
- **Auth:** Public
- **Request Body:**
```json
{
  "name": "Nguyễn Văn A",
  "email": "user@example.com",
  "phone": "0901234567",
  "password": "SecurePassword123!"
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "User registered successfully",
  "data": {
    "user": {
      "id": "e4a2e584-0b19-4d64-8b65-65d1d6a695cf",
      "name": "Nguyễn Văn A",
      "email": "user@example.com",
      "phone": "0901234567",
      "status": "ACTIVE"
    },
    "accessToken": "eyJhbGciOiJIUzI1NiIsIn...",
    "refreshToken": "d8a1f2b3c4e5..."
  },
  "requestId": "req-001"
}
```

#### 3.1.2 Login
- **Endpoint:** `POST /api/v1/auth/login`
- **Auth:** Public
- **Request Body:**
```json
{
  "emailOrPhone": "user@example.com",
  "password": "SecurePassword123!",
  "deviceId": "dev-unique-12345",
  "deviceName": "iPhone 15 Pro",
  "platform": "ios"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Login successful",
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsIn...",
    "refreshToken": "d8a1f2b3c4e5...",
    "expiresIn": 900,
    "user": {
      "id": "e4a2e584-0b19-4d64-8b65-65d1d6a695cf",
      "name": "Nguyễn Văn A",
      "email": "user@example.com"
    }
  },
  "requestId": "req-002"
}
```

#### 3.1.3 Refresh Access Token
- **Endpoint:** `POST /api/v1/auth/refresh`
- **Auth:** Public (Requires valid Refresh Token in body)
- **Request Body:**
```json
{
  "refreshToken": "d8a1f2b3c4e5...",
  "deviceId": "dev-unique-12345"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Token refreshed successfully",
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsIn...",
    "refreshToken": "e9b2f3c4d5e6...",
    "expiresIn": 900
  },
  "requestId": "req-003"
}
```

#### 3.1.4 Logout
- **Endpoint:** `POST /api/v1/auth/logout`
- **Auth:** Bearer Access Token
- **Request Body:**
```json
{
  "deviceId": "dev-unique-12345"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Logged out successfully",
  "data": null,
  "requestId": "req-004"
}
```

#### 3.1.5 Get Current User (`Me`)
- **Endpoint:** `GET /api/v1/auth/me`
- **Auth:** Bearer Access Token
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "User profile retrieved",
  "data": {
    "id": "e4a2e584-0b19-4d64-8b65-65d1d6a695cf",
    "name": "Nguyễn Văn A",
    "email": "user@example.com",
    "phone": "0901234567",
    "avatarUrl": "https://s3.amazonaws.com/bucket/avatar.png",
    "status": "ACTIVE",
    "emailVerified": true,
    "phoneVerified": true
  },
  "requestId": "req-005"
}
```

#### 3.1.6 Forgot Password
- **Endpoint:** `POST /api/v1/auth/forgot-password`
- **Auth:** Public
- **Request Body:**
```json
{
  "email": "user@example.com"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Password reset instructions sent to email",
  "data": null,
  "requestId": "req-006"
}
```

#### 3.1.7 Reset Password
- **Endpoint:** `POST /api/v1/auth/reset-password`
- **Auth:** Public
- **Request Body:**
```json
{
  "token": "reset-token-123456",
  "newPassword": "NewSecurePassword456!"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Password reset successfully",
  "data": null,
  "requestId": "req-007"
}
```

#### 3.1.8 List User Active Sessions
- **Endpoint:** `GET /api/v1/auth/sessions`
- **Auth:** Bearer Access Token
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Sessions retrieved",
  "data": [
    {
      "id": "session-1",
      "deviceId": "dev-unique-12345",
      "deviceName": "iPhone 15 Pro",
      "platform": "ios",
      "ipAddress": "14.226.12.5",
      "createdAt": "2026-08-11T08:00:00.000Z"
    }
  ],
  "requestId": "req-008"
}
```

#### 3.1.9 Revoke User Session
- **Endpoint:** `DELETE /api/v1/auth/sessions/:sessionId`
- **Auth:** Bearer Access Token
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Session revoked",
  "data": null,
  "requestId": "req-009"
}
```

---

### 3.2 USER PROFILE & DEVICE MODULE (`/users`)

#### 3.2.1 Update User Profile
- **Endpoint:** `PATCH /api/v1/users/me`
- **Auth:** Bearer Access Token
- **Request Body:**
```json
{
  "name": "Nguyễn Văn A (Updated)",
  "avatarUrl": "https://s3.amazonaws.com/bucket/new-avatar.png"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Profile updated",
  "data": {
    "id": "e4a2e584-0b19-4d64-8b65-65d1d6a695cf",
    "name": "Nguyễn Văn A (Updated)",
    "avatarUrl": "https://s3.amazonaws.com/bucket/new-avatar.png"
  },
  "requestId": "req-010"
}
```

#### 3.2.2 Register FCM Push Device Token
- **Endpoint:** `POST /api/v1/users/devices`
- **Auth:** Bearer Access Token
- **Request Body:**
```json
{
  "deviceId": "dev-unique-12345",
  "platform": "android",
  "pushToken": "fcm-token-string-here...",
  "appVersion": "2.0.0"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Push token registered",
  "data": null,
  "requestId": "req-011"
}
```

---

### 3.3 GROUP MODULE (`/groups`)

#### 3.3.1 Create Group
- **Endpoint:** `POST /api/v1/groups`
- **Auth:** Bearer Access Token
- **Request Body:**
```json
{
  "name": "Quỹ Lớp K65 CNTT",
  "description": "Quỹ duy trì hoạt động lớp K65",
  "type": "CLASS",
  "currency": "VND",
  "requireExpenseApproval": true,
  "allowMemberCreateExpense": true,
  "allowPartialPayment": true
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Group created",
  "data": {
    "id": "c1f7a4e2-9b21-4f81-a67b-12d8f99e011a",
    "name": "Quỹ Lớp K65 CNTT",
    "type": "CLASS",
    "ownerId": "e4a2e584-0b19-4d64-8b65-65d1d6a695cf",
    "currency": "VND",
    "requireExpenseApproval": true,
    "createdAt": "2026-08-11T12:00:00.000Z"
  },
  "requestId": "req-012"
}
```

#### 3.3.2 List User Groups
- **Endpoint:** `GET /api/v1/groups?page=1&limit=20&search=K65`
- **Auth:** Bearer Access Token
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Groups retrieved",
  "data": {
    "items": [
      {
        "id": "c1f7a4e2-9b21-4f81-a67b-12d8f99e011a",
        "name": "Quỹ Lớp K65 CNTT",
        "type": "CLASS",
        "myRole": "OWNER",
        "totalBalance": 15500000,
        "memberCount": 42
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 1,
      "totalPages": 1
    }
  },
  "requestId": "req-013"
}
```

#### 3.3.3 Get Group Details
- **Endpoint:** `GET /api/v1/groups/:groupId`
- **Auth:** Bearer Access Token (Permission: `group.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Group detail retrieved",
  "data": {
    "id": "c1f7a4e2-9b21-4f81-a67b-12d8f99e011a",
    "name": "Quỹ Lớp K65 CNTT",
    "description": "Quỹ duy trì hoạt động lớp K65",
    "avatarUrl": null,
    "type": "CLASS",
    "ownerId": "e4a2e584-0b19-4d64-8b65-65d1d6a695cf",
    "currency": "VND",
    "timezone": "Asia/Ho_Chi_Minh",
    "settings": {
      "requireExpenseApproval": true,
      "allowMemberCreateExpense": true,
      "allowPartialPayment": true
    },
    "myMembership": {
      "role": "OWNER",
      "permissions": ["*"]
    }
  },
  "requestId": "req-014"
}
```

#### 3.3.4 Update Group Settings
- **Endpoint:** `PATCH /api/v1/groups/:groupId`
- **Auth:** Bearer Access Token (Permission: `group.update`)
- **Request Body:**
```json
{
  "name": "Quỹ Lớp K65 CNTT - Updated",
  "requireExpenseApproval": false
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Group updated",
  "data": {
    "id": "c1f7a4e2-9b21-4f81-a67b-12d8f99e011a",
    "name": "Quỹ Lớp K65 CNTT - Updated",
    "requireExpenseApproval": false
  },
  "requestId": "req-015"
}
```

#### 3.3.5 Delete Group
- **Endpoint:** `DELETE /api/v1/groups/:groupId`
- **Auth:** Bearer Access Token (Permission: `group.delete`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Group deleted",
  "data": null,
  "requestId": "req-016"
}
```

---

### 3.4 GROUP MEMBERS & INVITATIONS MODULE (`/groups/:groupId/members` & `/invitations`)

#### 3.4.1 List Group Members
- **Endpoint:** `GET /api/v1/groups/:groupId/members?page=1&limit=50`
- **Auth:** Bearer Access Token (Permission: `member.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Members retrieved",
  "data": {
    "items": [
      {
        "id": "mem-11223344-5566",
        "userId": "e4a2e584-0b19-4d64-8b65-65d1d6a695cf",
        "name": "Nguyễn Văn A",
        "nickname": "A Lớp Trưởng",
        "role": "OWNER",
        "status": "ACTIVE",
        "joinedAt": "2026-08-11T12:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 50,
      "total": 1,
      "totalPages": 1
    }
  },
  "requestId": "req-017"
}
```

#### 3.4.2 Update Member Role & Custom Permissions
- **Endpoint:** `PATCH /api/v1/groups/:groupId/members/:memberId`
- **Auth:** Bearer Access Token (Permission: `member.update`)
- **Request Body:**
```json
{
  "role": "TREASURER",
  "nickname": "Thủ Quỹ A",
  "customPermissions": ["fund.create", "transaction.approve"]
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Member updated",
  "data": {
    "id": "mem-11223344-5566",
    "role": "TREASURER",
    "nickname": "Thủ Quỹ A",
    "customPermissions": ["fund.create", "transaction.approve"]
  },
  "requestId": "req-018"
}
```

#### 3.4.3 Remove Member from Group
- **Endpoint:** `DELETE /api/v1/groups/:groupId/members/:memberId`
- **Auth:** Bearer Access Token (Permission: `member.remove`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Member removed from group",
  "data": null,
  "requestId": "req-019"
}
```

#### 3.4.4 Create Group Invitation Link
- **Endpoint:** `POST /api/v1/groups/:groupId/invitations`
- **Auth:** Bearer Access Token (Permission: `member.invite`)
- **Request Body:**
```json
{
  "role": "MEMBER",
  "email": "invitee@example.com",
  "expiresInDays": 7
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Invitation created",
  "data": {
    "id": "inv-99001122",
    "inviteCode": "INV-K65-98213",
    "inviteUrl": "https://app.groupfund.vn/join/INV-K65-98213",
    "role": "MEMBER",
    "expiresAt": "2026-08-18T12:00:00.000Z"
  },
  "requestId": "req-020"
}
```

#### 3.4.5 Accept Group Invitation
- **Endpoint:** `POST /api/v1/invitations/accept`
- **Auth:** Bearer Access Token
- **Request Body:**
```json
{
  "inviteCode": "INV-K65-98213"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Joined group successfully",
  "data": {
    "groupId": "c1f7a4e2-9b21-4f81-a67b-12d8f99e011a",
    "groupName": "Quỹ Lớp K65 CNTT",
    "role": "MEMBER"
  },
  "requestId": "req-021"
}
```

---

### 3.5 FUND MODULE (`/groups/:groupId/funds`)

#### 3.5.1 Create Fund
- **Endpoint:** `POST /api/v1/groups/:groupId/funds`
- **Auth:** Bearer Access Token (Permission: `fund.create`)
- **Request Body:**
```json
{
  "name": "Quỹ Sự Kiện 20/11",
  "description": "Quỹ dùng cho ngày nhà giáo",
  "initialBalance": 0
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Fund created",
  "data": {
    "id": "f83b1c92-3a45-42d1-81e0-642918bc22ef",
    "groupId": "c1f7a4e2-9b21-4f81-a67b-12d8f99e011a",
    "name": "Quỹ Sự Kiện 20/11",
    "currency": "VND",
    "initialBalance": 0,
    "currentBalance": 0,
    "status": "ACTIVE"
  },
  "requestId": "req-022"
}
```

#### 3.5.2 List Funds in Group
- **Endpoint:** `GET /api/v1/groups/:groupId/funds`
- **Auth:** Bearer Access Token (Permission: `fund.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Funds retrieved",
  "data": [
    {
      "id": "f83b1c92-3a45-42d1-81e0-642918bc22ef",
      "name": "Quỹ Sự Kiện 20/11",
      "currentBalance": 5000000,
      "status": "ACTIVE"
    }
  ],
  "requestId": "req-023"
}
```

#### 3.5.3 Reconcile Fund Balance (Audit Check)
- **Endpoint:** `POST /api/v1/groups/:groupId/funds/:fundId/reconcile`
- **Auth:** Bearer Access Token (Permission: `fund.update`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Fund balance reconciled against ledger",
  "data": {
    "fundId": "f83b1c92-3a45-42d1-81e0-642918bc22ef",
    "currentBalance": 5000000,
    "ledgerCalculatedBalance": 5000000,
    "isConsistent": true
  },
  "requestId": "req-024"
}
```

---

### 3.6 CATEGORY MODULE (`/groups/:groupId/categories`)

#### 3.6.1 Create Category
- **Endpoint:** `POST /api/v1/groups/:groupId/categories`
- **Auth:** Bearer Access Token (Permission: `category.create`)
- **Request Body:**
```json
{
  "name": "Ăn Uống",
  "type": "EXPENSE",
  "icon": "utensils",
  "description": "Chi phí tiệc tùng"
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Category created",
  "data": {
    "id": "cat-77281a91-44b2-4d1a-82bc-991fbc6512aa",
    "name": "Ăn Uống",
    "type": "EXPENSE",
    "icon": "utensils"
  },
  "requestId": "req-025"
}
```

#### 3.6.2 List Categories in Group
- **Endpoint:** `GET /api/v1/groups/:groupId/categories?type=EXPENSE`
- **Auth:** Bearer Access Token (Permission: `category.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Categories retrieved",
  "data": [
    {
      "id": "cat-77281a91-44b2-4d1a-82bc-991fbc6512aa",
      "name": "Ăn Uống",
      "type": "EXPENSE",
      "icon": "utensils",
      "isSystem": false
    }
  ],
  "requestId": "req-026"
}
```

---

### 3.7 TRANSACTION & LEDGER MODULE (`/groups/:groupId/transactions` & `/ledger`)

#### 3.7.1 Create Income / Expense Transaction
- **Endpoint:** `POST /api/v1/groups/:groupId/transactions`
- **Auth:** Bearer Access Token (Permission: `transaction.create`)
- **Request Body:**
```json
{
  "fundId": "f83b1c92-3a45-42d1-81e0-642918bc22ef",
  "categoryId": "cat-77281a91-44b2-4d1a-82bc-991fbc6512aa",
  "type": "EXPENSE",
  "amount": 500000,
  "description": "Mua nước ngọt cho đại hội K65",
  "transactionDate": "2026-08-11T10:30:00.000Z",
  "paymentMethod": "CASH"
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Transaction created",
  "data": {
    "id": "tx-88192a00-1b2c-4d3e-8f9a-112233445566",
    "type": "EXPENSE",
    "status": "COMPLETED",
    "amount": 500000,
    "ledgerEntry": {
      "id": "led-11223344-5566-7788-9900-aabbccddeeff",
      "entryType": "DEBIT",
      "amount": 500000,
      "balanceBefore": 2000000,
      "balanceAfter": 1500000
    }
  },
  "requestId": "req-027"
}
```

#### 3.7.2 List Group Transactions
- **Endpoint:** `GET /api/v1/groups/:groupId/transactions?page=1&limit=20&type=EXPENSE&fundId=...`
- **Auth:** Bearer Access Token (Permission: `transaction.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Transactions retrieved",
  "data": {
    "items": [
      {
        "id": "tx-88192a00-1b2c-4d3e-8f9a-112233445566",
        "type": "EXPENSE",
        "status": "COMPLETED",
        "amount": 500000,
        "description": "Mua nước ngọt cho đại hội K65",
        "createdAt": "2026-08-11T10:30:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 1,
      "totalPages": 1
    }
  },
  "requestId": "req-028"
}
```

#### 3.7.3 Approve Expense Transaction
- **Endpoint:** `POST /api/v1/transactions/:transactionId/approve`
- **Auth:** Bearer Access Token (Permission: `transaction.approve`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Transaction approved",
  "data": {
    "id": "tx-88192a00-1b2c-4d3e-8f9a-112233445566",
    "status": "COMPLETED",
    "approvedBy": "e4a2e584-0b19-4d64-8b65-65d1d6a695cf"
  },
  "requestId": "req-029"
}
```

#### 3.7.4 Reverse Completed Transaction
- **Endpoint:** `POST /api/v1/transactions/:transactionId/reverse`
- **Auth:** Bearer Access Token (Permission: `transaction.reverse`)
- **Request Body:**
```json
{
  "reason": "Nhập sai chứng từ thu chi"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Transaction reversed",
  "data": {
    "originalTransactionId": "tx-88192a00-1b2c-4d3e-8f9a-112233445566",
    "reversalTransactionId": "tx-99203b11-2c3d-5e4f-9a0b-223344556677",
    "reversedAmount": 500000,
    "ledgerEntry": {
      "entryType": "CREDIT",
      "amount": 500000,
      "balanceBefore": 1500000,
      "balanceAfter": 2000000
    }
  },
  "requestId": "req-030"
}
```

#### 3.7.5 List Group Ledger Entries (Audit Log)
- **Endpoint:** `GET /api/v1/groups/:groupId/ledger?page=1&limit=50`
- **Auth:** Bearer Access Token (Permission: `audit.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Ledger retrieved",
  "data": {
    "items": [
      {
        "id": "led-11223344-5566-7788-9900-aabbccddeeff",
        "fundId": "f83b1c92-3a45-42d1-81e0-642918bc22ef",
        "entryType": "DEBIT",
        "amount": 500000,
        "balanceBefore": 2000000,
        "balanceAfter": 1500000,
        "createdAt": "2026-08-11T10:30:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 50,
      "total": 1,
      "totalPages": 1
    }
  },
  "requestId": "req-031"
}
```

---

### 3.8 CONTRIBUTION MODULE (`/groups/:groupId/campaigns` & `/contributions`)

#### 3.8.1 Create Contribution Campaign
- **Endpoint:** `POST /api/v1/groups/:groupId/campaigns`
- **Auth:** Bearer Access Token (Permission: `contribution.create`)
- **Request Body:**
```json
{
  "fundId": "f83b1c92-3a45-42d1-81e0-642918bc22ef",
  "name": "Đóng Quỹ Tháng 08/2026",
  "description": "500.000đ / thành viên",
  "amountType": "FIXED",
  "fixedAmount": 500000,
  "startDate": "2026-08-01T00:00:00.000Z",
  "dueDate": "2026-08-31T23:59:59.000Z"
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Campaign created",
  "data": {
    "id": "cmp-10293847",
    "name": "Đóng Quỹ Tháng 08/2026",
    "fixedAmount": 500000,
    "createdContributionsCount": 42
  },
  "requestId": "req-032"
}
```

#### 3.8.2 List Contributions in Group / Campaign
- **Endpoint:** `GET /api/v1/groups/:groupId/contributions?campaignId=cmp-10293847`
- **Auth:** Bearer Access Token (Permission: `contribution.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Contributions retrieved",
  "data": {
    "items": [
      {
        "id": "ctb-55112233",
        "memberName": "Nguyễn Văn A",
        "requiredAmount": 500000,
        "paidAmount": 500000,
        "remainingAmount": 0,
        "status": "PAID"
      }
    ]
  },
  "requestId": "req-033"
}
```

---

### 3.9 PAYMENT & MOMO MODULE (`/payments`)

#### 3.9.1 Create MoMo Payment Link
- **Endpoint:** `POST /api/v1/payments/momo/create`
- **Auth:** Bearer Access Token (Permission: `payment.create`)
- **Request Body:**
```json
{
  "groupId": "c1f7a4e2-9b21-4f81-a67b-12d8f99e011a",
  "fundId": "f83b1c92-3a45-42d1-81e0-642918bc22ef",
  "contributionId": "ctb-55112233",
  "amount": 500000
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Payment link generated",
  "data": {
    "paymentId": "pay-99887766-5544",
    "providerOrderId": "GF-1786450000-88192",
    "amount": 500000,
    "paymentUrl": "https://test-payment.momo.vn/v2/gateway/pay?s=...",
    "deeplink": "momo://app?action=pay&token=...",
    "qrCode": "https://api.qrserver.com/v1/create-qr-code/?data=...",
    "expiresAt": "2026-08-11T12:30:00.000Z"
  },
  "requestId": "req-034"
}
```

#### 3.9.2 MoMo Webhook IPN Callback
- **Endpoint:** `POST /api/v1/payments/momo/ipn`
- **Auth:** Public (Signature Verified)
- **Request Body:**
```json
{
  "partnerCode": "MOMOBK20180101",
  "orderId": "GF-1786450000-88192",
  "requestId": "req-gf-1786450000-88192",
  "amount": 500000,
  "orderInfo": "Dong quy K65",
  "orderType": "momo_wallet",
  "transId": 23098129381,
  "resultCode": 0,
  "message": "Successful.",
  "payType": "qr",
  "responseTime": 1786450015000,
  "extraData": "",
  "signature": "98a1f2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1"
}
```
- **Response (`204 No Content` / `200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "IPN processed",
  "data": null,
  "requestId": "req-ipn-001"
}
```

#### 3.9.3 Query MoMo Payment Status
- **Endpoint:** `POST /api/v1/payments/:paymentId/query`
- **Auth:** Bearer Access Token (Permission: `payment.query`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Payment status updated",
  "data": {
    "paymentId": "pay-99887766-5544",
    "status": "SUCCESS",
    "providerTransactionId": "23098129381",
    "paidAt": "2026-08-11T12:05:15.000Z"
  },
  "requestId": "req-035"
}
```

---

### 3.10 DEBTS, SPLITS & SETTLEMENTS MODULE (`/groups/:groupId/debts` & `/settlements`)

#### 3.10.1 List Group Debts
- **Endpoint:** `GET /api/v1/groups/:groupId/debts`
- **Auth:** Bearer Access Token (Permission: `transaction.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Debts retrieved",
  "data": [
    {
      "id": "debt-112233",
      "fromMember": "Nguyễn Văn B",
      "toMember": "Nguyễn Văn A",
      "amount": 300000,
      "paidAmount": 0,
      "remainingAmount": 300000,
      "reason": "Chia tiền tiệc Lớp K65",
      "status": "PENDING"
    }
  ],
  "requestId": "req-036"
}
```

#### 3.10.2 Settlement Payment (Pay Debt)
- **Endpoint:** `POST /api/v1/groups/:groupId/settlements`
- **Auth:** Bearer Access Token (Permission: `transaction.create`)
- **Request Body:**
```json
{
  "debtId": "debt-112233",
  "amount": 300000,
  "paymentMethod": "CASH",
  "reference": "Trả tiền mặt tiệc K65"
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Settlement recorded",
  "data": {
    "id": "stl-889900",
    "debtId": "debt-112233",
    "amount": 300000,
    "status": "COMPLETED"
  },
  "requestId": "req-037"
}
```

---

### 3.11 BUDGET MODULE (`/groups/:groupId/budgets`)

#### 3.11.1 Create Budget Limit
- **Endpoint:** `POST /api/v1/groups/:groupId/budgets`
- **Auth:** Bearer Access Token (Permission: `settings.update`)
- **Request Body:**
```json
{
  "categoryId": "cat-77281a91-44b2-4d1a-82bc-991fbc6512aa",
  "name": "Ngân Sách Ăn Uống Tháng 8",
  "amount": 3000000,
  "periodType": "MONTHLY",
  "startDate": "2026-08-01T00:00:00.000Z",
  "endDate": "2026-08-31T23:59:59.000Z"
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Budget created",
  "data": {
    "id": "bgt-11223344",
    "name": "Ngân Sách Ăn Uống Tháng 8",
    "amount": 3000000,
    "spentAmount": 500000,
    "usagePercentage": 16.67
  },
  "requestId": "req-038"
}
```

---

### 3.12 NOTIFICATION MODULE (`/notifications`)

#### 3.12.1 List Notifications
- **Endpoint:** `GET /api/v1/notifications?page=1&limit=20`
- **Auth:** Bearer Access Token
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Notifications retrieved",
  "data": {
    "items": [
      {
        "id": "notif-001",
        "type": "PAYMENT_SUCCESS",
        "title": "Thanh toán thành công",
        "message": "Bạn đã đóng 500.000đ vào Quỹ Lớp K65",
        "readAt": null,
        "createdAt": "2026-08-11T12:05:00.000Z"
      }
    ]
  },
  "requestId": "req-039"
}
```

#### 3.12.2 Mark Notification as Read
- **Endpoint:** `PATCH /api/v1/notifications/:notificationId/read`
- **Auth:** Bearer Access Token
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Notification marked as read",
  "data": null,
  "requestId": "req-040"
}
```

---

### 3.13 REPORTS & EXPORT MODULE (`/groups/:groupId/reports`)

#### 3.13.1 Get Group Financial Summary Dashboard
- **Endpoint:** `GET /api/v1/groups/:groupId/reports/summary`
- **Auth:** Bearer Access Token (Permission: `report.view`)
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Summary dashboard retrieved",
  "data": {
    "totalBalance": 15500000,
    "totalIncome": 20000000,
    "totalExpense": 4500000,
    "totalContributionsCollected": 18000000,
    "outstandingContributions": 2000000,
    "activeMemberCount": 42,
    "pendingExpenseApprovals": 1
  },
  "requestId": "req-041"
}
```

#### 3.13.2 Create Async Report Export Job
- **Endpoint:** `POST /api/v1/groups/:groupId/reports/export`
- **Auth:** Bearer Access Token (Permission: `report.export`)
- **Request Body:**
```json
{
  "reportType": "TRANSACTIONS",
  "format": "EXCEL",
  "startDate": "2026-08-01T00:00:00.000Z",
  "endDate": "2026-08-31T23:59:59.000Z"
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "Report export job queued",
  "data": {
    "jobId": "job-export-998877",
    "status": "QUEUED"
  },
  "requestId": "req-042"
}
```

---

### 3.14 FILE ATTACHMENT MODULE (`/files`)

#### 3.14.1 Upload File Asset (Receipt / Avatar)
- **Endpoint:** `POST /api/v1/files/upload`
- **Auth:** Bearer Access Token
- **Content-Type:** `multipart/form-data`
- **Form Data:**
  - `file`: Binary file
  - `groupId`: UUID (Optional)
- **Response (`201 Created`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "File uploaded successfully",
  "data": {
    "fileId": "file-11223344",
    "fileName": "receipt-20260811.jpg",
    "fileUrl": "https://s3.amazonaws.com/bucket/receipts/receipt-20260811.jpg",
    "mimeType": "image/jpeg",
    "fileSize": 245000
  },
  "requestId": "req-043"
}
```

---

### 3.15 HEALTH & SYSTEM MODULE (`/health`)

#### 3.15.1 System Health Status
- **Endpoint:** `GET /api/v1/health`
- **Auth:** Public
- **Response (`200 OK`):**
```json
{
  "success": true,
  "code": "SUCCESS",
  "message": "System operational",
  "data": {
    "status": "ok",
    "database": "ok",
    "redis": "ok",
    "queue": "ok",
    "timestamp": "2026-08-11T12:07:30.000Z"
  },
  "requestId": "req-health-001"
}
```
