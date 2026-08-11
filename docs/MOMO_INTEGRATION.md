# MOMO PAYMENT INTEGRATION SPECIFICATION

> **Provider:** MoMo Payment Gateway (Collection Link & QR)  
> **API Version:** v2  
> **Currency:** VND  
> **Security Protocol:** HMAC-SHA256 Signature Verification  

---

## 1. ARCHITECTURE & PROVIDER ABSTRACTION

The payment architecture decouples business logic from external gateway APIs.

```text
  ContributionService / ExpenseService
                 │
                 ▼
          PaymentService
                 │
                 ▼
    ┌─────────────────────────┐
    │     PaymentProvider     │  <--- Interface
    └────────────┬────────────┘
                 │
                 ▼
         MoMoPaymentProvider     <--- Concrete Implementation
                 │
                 ▼
         MoMo Gateway REST API
```

### 1.1 Interface Definition (`PaymentProvider`)
```typescript
export interface PaymentProvider {
  createPayment(params: CreatePaymentInput): Promise<CreatePaymentOutput>;
  queryPayment(params: QueryPaymentInput): Promise<QueryPaymentOutput>;
  verifyWebhook(payload: Record<string, any>, signature: string): boolean;
  handleWebhook(payload: Record<string, any>): Promise<WebhookProcessResult>;
  refundPayment?(params: RefundPaymentInput): Promise<RefundPaymentOutput>;
}
```

---

## 2. ENVIRONMENT & CONFIGURATION

```env
# Backend Environment Configuration (.env)

MOMO_ENVIRONMENT=sandbox # sandbox | production
MOMO_BASE_URL=https://test-payment.momo.vn
MOMO_PARTNER_CODE=MOMOBK20180101
MOMO_ACCESS_KEY=eG1234567890
MOMO_SECRET_KEY=at1234567890abcdef
MOMO_PUBLIC_KEY=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQ...

MOMO_REDIRECT_URL=https://app.groupfund.vn/payments/callback
MOMO_IPN_URL=https://api.groupfund.vn/api/v1/payments/momo/ipn
```

> [!CAUTION]
> `MOMO_SECRET_KEY` **MUST NEVER** be embedded in the Flutter mobile application, committed to Git repositories, or exposed in API response payloads or server logs.

---

## 3. END-TO-END PAYMENT FLOW & SEQUENCE

```text
Flutter App              Backend API           MoMo Gateway          Payment Worker         PostgreSQL DB
    │                         │                     │                      │                     │
    │ 1. POST /payments/create│                     │                      │                     │
    ├────────────────────────>│                     │                      │                     │
    │                         │ 2. Create Payment   │                      │                     │
    │                         │    record (CREATED) │                      │                     │
    │                         ├─────────────────────────────────────────────────────────────────>│
    │                         │ 3. Sign Request     │                      │                     │
    │                         │    (HMAC-SHA256)    │                      │                     │
    │                         │ 4. Call MoMo API    │                      │                     │
    │                         ├────────────────────>│                      │                     │
    │ 5. Return Payment URLs  │                     │                      │                     │
    │<────────────────────────┤                     │                      │                     │
    │                         │                     │                      │                     │
    │ 6. Open App / Webview   │                     │                      │                     │
    ├──────────────────────────────────────────────>│                      │                     │
    │                         │                     │                      │                     │
    │                         │ 7. Send IPN Callback│                      │                     │
    │                         │<────────────────────┤                      │                     │
    │                         │ 8. Save PaymentEvent│                      │                     │
    │                         ├─────────────────────────────────────────────────────────────────>│
    │                         │ 9. Enqueue Worker   │                      │                     │
    │                         ├───────────────────────────────────────────>│                     │
    │                         │ 10. HTTP 200/204    │                      │                     │
    │                         ├────────────────────>│                      │                     │
    │                         │                     │                      │ 11. Finalize        │
    │                         │                     │                      │     Transaction     │
    │                         │                     │                      ├────────────────────>│
    │                         │                     │                      │     - Lock Payment  │
    │                         │                     │                      │     - Update Contrib│
    │                         │                     │                      │     - Add Ledger    │
    │                         │                     │                      │     - Credit Fund   │
    │ 12. Socket.IO Event     │                     │                      │                     │
    │<─────────────────────────────────────────────────────────────────────┤                     │
```

---

## 4. SIGNATURE ALGORITHM (HMAC-SHA256)

### 4.1 Create Payment Signature String Construction
Parameters must be concatenated in the **exact exact order** specified by MoMo:

```text
accessKey=$accessKey&amount=$amount&extraData=$extraData&ipnUrl=$ipnUrl&orderId=$orderId&orderInfo=$orderInfo&partnerCode=$partnerCode&redirectUrl=$redirectUrl&requestId=$requestId&requestType=$requestType
```

### 4.2 Code Implementation (Node.js / TypeScript)

```typescript
import crypto from 'crypto';

export class MoMoSignature {
  /**
   * Generates HMAC-SHA256 signature for Create Payment Request
   */
  public static generateCreateSignature(params: {
    accessKey: string;
    secretKey: string;
    amount: number | bigint;
    extraData: string;
    ipnUrl: string;
    orderId: string;
    orderInfo: string;
    partnerCode: string;
    redirectUrl: string;
    requestId: string;
    requestType: string;
  }): string {
    const rawSignature = 
      `accessKey=${params.accessKey}` +
      `&amount=${params.amount}` +
      `&extraData=${params.extraData}` +
      `&ipnUrl=${params.ipnUrl}` +
      `&orderId=${params.orderId}` +
      `&orderInfo=${params.orderInfo}` +
      `&partnerCode=${params.partnerCode}` +
      `&redirectUrl=${params.redirectUrl}` +
      `&requestId=${params.requestId}` +
      `&requestType=${params.requestType}`;

    return crypto
      .createHmac('sha256', params.secretKey)
      .update(rawSignature)
      .digest('hex');
  }

  /**
   * Verifies incoming Webhook IPN Signature from MoMo
   */
  public static verifyIpnSignature(
    payload: {
      accessKey: string;
      amount: number | bigint;
      extraData: string;
      message: string;
      orderId: string;
      orderInfo: string;
      orderType: string;
      partnerCode: string;
      payType: string;
      requestId: string;
      responseTime: number | bigint;
      resultCode: number;
      transId: number | bigint;
    },
    secretKey: string,
    expectedSignature: string
  ): boolean {
    const rawSignature = 
      `accessKey=${payload.accessKey}` +
      `&amount=${payload.amount}` +
      `&extraData=${payload.extraData}` +
      `&message=${payload.message}` +
      `&orderId=${payload.orderId}` +
      `&orderInfo=${payload.orderInfo}` +
      `&orderType=${payload.orderType}` +
      `&partnerCode=${payload.partnerCode}` +
      `&payType=${payload.payType}` +
      `&requestId=${payload.requestId}` +
      `&responseTime=${payload.responseTime}` +
      `&resultCode=${payload.resultCode}` +
      `&transId=${payload.transId}`;

    const calculatedSignature = crypto
      .createHmac('sha256', secretKey)
      .update(rawSignature)
      .digest('hex');

    return crypto.timingSafeEqual(
      Buffer.from(calculatedSignature),
      Buffer.from(expectedSignature)
    );
  }
}
```

---

## 5. ORDER ID & REQUEST ID FORMAT

- `providerOrderId`: Must be unique system-wide.
  - Format: `GF-{timestamp_ms}-{random_5_digits}` (e.g. `GF-1786450000-88192`)
- `providerRequestId`: Must be unique per API call.
  - Format: `REQ-GF-{timestamp_ms}-{random_5_digits}`

---

## 6. PAYMENT STATE MACHINE

```text
               ┌──────────┐
               │ CREATED  │
               └────┬─────┘
                    │
                    ▼
               ┌──────────┐
               │INITIATED │
               └────┬─────┘
                    │
                    ▼
               ┌──────────┐
         ┌────>│ PENDING  │<────┐
         │     └────┬─────┘     │
         │          │           │
   Reconcile        │      Reconcile
         │   ┌──────┴──────┐    │
         │   ▼             ▼    │
     ┌─────────┐       ┌────────┴┐
     │ SUCCESS │       │ FAILED  │
     └────┬────┘       └─────────┘
          │
          ▼
     ┌─────────┐
     │REFUNDED │
     └─────────┘
```

---

## 7. IPN HANDLING & IDEMPOTENCY ENGINE

### 7.1 Webhook Endpoint
`POST /api/v1/payments/momo/ipn`

### 7.2 Idempotent Payment Finalization Transaction

```typescript
public async finalizeSuccessfulPayment(providerOrderId: string, amount: bigint): Promise<void> {
  await prisma.$transaction(async (tx) => {
    // 1. Lock Payment record to prevent concurrent IPN execution
    const payment = await tx.$queryRaw<Payment[]>`
      SELECT * FROM payments 
      WHERE "providerOrderId" = ${providerOrderId} 
      FOR UPDATE
    `;

    if (!payment || payment.length === 0) {
      throw new Error(`Payment with orderId ${providerOrderId} not found`);
    }

    const currentPayment = payment[0];

    // Idempotency check: If already processed, exit silently without double-crediting
    if (currentPayment.status === 'SUCCESS') {
      return;
    }

    // 2. Validate payment amount against registered record amount
    if (BigInt(currentPayment.amount) !== amount) {
      await tx.payment.update({
        where: { id: currentPayment.id },
        data: { status: 'UNKNOWN' }
      });
      throw new Error(`Amount mismatch: expected ${currentPayment.amount}, got ${amount}`);
    }

    // 3. Lock associated Fund row
    const fund = await tx.$queryRaw<Fund[]>`
      SELECT * FROM funds WHERE id = ${currentPayment.fundId} FOR UPDATE
    `;

    const balanceBefore = BigInt(fund[0].currentBalance);
    const balanceAfter = balanceBefore + amount;

    // 4. Create Completed Financial Transaction
    const transaction = await tx.transaction.create({
      data: {
        groupId: currentPayment.groupId,
        fundId: currentPayment.fundId,
        categoryId: 'SYSTEM_CONTRIBUTION_CATEGORY_ID',
        createdBy: currentPayment.userId,
        type: 'INCOME',
        status: 'COMPLETED',
        amount: amount,
        description: `Thanh toán đóng quỹ qua MoMo (Order: ${providerOrderId})`,
        paymentMethod: 'MOMO',
        reference: providerOrderId
      }
    });

    // 5. Insert Immutable Double-Entry Ledger Record
    await tx.ledgerEntry.create({
      data: {
        groupId: currentPayment.groupId,
        fundId: currentPayment.fundId,
        transactionId: transaction.id,
        entryType: 'CREDIT',
        amount: amount,
        balanceBefore: balanceBefore,
        balanceAfter: balanceAfter,
        createdBy: currentPayment.userId
      }
    });

    // 6. Update Denormalized Fund Balance
    await tx.fund.update({
      where: { id: currentPayment.fundId },
      data: { currentBalance: balanceAfter }
    });

    // 7. Update Contribution Status
    if (currentPayment.contributionId) {
      const contrib = await tx.contribution.findUnique({
        where: { id: currentPayment.contributionId }
      });
      if (contrib) {
        const newPaid = BigInt(contrib.paidAmount) + amount;
        const newRemaining = BigInt(contrib.requiredAmount) - newPaid;
        const newStatus = newRemaining <= 0n ? 'PAID' : 'PARTIAL';

        await tx.contribution.update({
          where: { id: currentPayment.contributionId },
          data: {
            paidAmount: newPaid,
            remainingAmount: newRemaining < 0n ? 0n : newRemaining,
            status: newStatus
          }
        });
      }
    }

    // 8. Update Payment State to SUCCESS
    await tx.payment.update({
      where: { id: currentPayment.id },
      data: {
        status: 'SUCCESS',
        transactionId: transaction.id,
        paidAt: new Date()
      }
    });
  });
}
```

---

## 8. PAYMENT RECONCILIATION WORKER (BULLMQ)

The `PaymentReconciliationJob` runs on a cron schedule (every 5 minutes) to query pending payments.

```typescript
export async function processPaymentReconciliationJob() {
  const expiredThreshold = new Date(Date.now() - 15 * 60 * 1000); // 15 minutes ago

  const pendingPayments = await prisma.payment.findMany({
    where: {
      status: { in: ['PENDING', 'INITIATED'] },
      createdAt: { lt: expiredThreshold }
    }
  });

  for (const payment of pendingPayments) {
    try {
      const momoResult = await momoProvider.queryPayment({
        orderId: payment.providerOrderId,
        requestId: `REQ-QUERY-${payment.providerOrderId}`
      });

      if (momoResult.resultCode === 0) {
        await paymentService.finalizeSuccessfulPayment(payment.providerOrderId, payment.amount);
      } else if (momoResult.resultCode === 49 || momoResult.resultCode === 1006) {
        await prisma.payment.update({
          where: { id: payment.id },
          data: { status: 'EXPIRED', failedAt: new Date() }
        });
      }
    } catch (error) {
      logger.error(`Reconciliation failed for payment ${payment.id}:`, error);
    }
  }
}
```

---

## 9. SANDBOX TESTING CREDENTIALS & MOCK PAYLOADS

### 9.1 MoMo Sandbox Test App Credentials

| Field | Sandbox Value |
|---|---|
| Environment Base URL | `https://test-payment.momo.vn` |
| Partner Code | `MOMOBK20180101` |
| Access Key | `eG1234567890` |
| Test Phone Number | `0968238426` |
| Test OTP | `000000` |

### 9.2 Sample IPN Curl Trigger Command

```bash
curl -X POST https://api.groupfund.vn/api/v1/payments/momo/ipn \
  -H "Content-Type: application/json" \
  -d '{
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
    "signature": "CALCULATED_HMAC_SHA256_HERE"
  }'
```

---

## 10. PRODUCTION READINESS CHECKLIST

- [ ] `MOMO_ENVIRONMENT` set to `production`.
- [ ] Replace Sandbox `PARTNER_CODE`, `ACCESS_KEY`, and `SECRET_KEY` with production credentials.
- [ ] Public IPN URL verified over HTTPS (`https://api.groupfund.vn/api/v1/payments/momo/ipn`).
- [ ] MoMo IPN domain whitelisted in firewall if applicable.
- [ ] Signature generation and verification thoroughly covered by integration unit tests.
- [ ] Duplicate IPN idempotency tested under concurrent stress testing.
- [ ] Reconciliation worker enabled in production process manager (PM2 / Docker BullMQ worker).
- [ ] Error logging redaction confirmed for sensitive keys.
