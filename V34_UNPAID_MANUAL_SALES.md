# V34 — Record sales as paid or unpaid

## Behavior

- In **Record a sale** (company owners/managers only), choose an explicit payment status: **Paid** or **Unpaid — pay later**.
- Both types record a sale and deduct stock exactly once, with the purchase date and historical selling/cost-price snapshots.
- **Unpaid** sales are shown as outstanding, can be found in sales history, and have an **Mark as paid** action. That action only changes payment status and stamps the UTC collection time; it does not re-deduct inventory, re-book sales revenue, or create a second sale.
- A second payment confirmation is rejected with HTTP **409 Conflict**.
- Sales entered before V34 did not capture whether money was received. The migration labels them **UNKNOWN / Payment not recorded** instead of assuming they were paid. Staff can use **Mark as paid** on verified legacy payments.
- Paid/unpaid/unknown totals on **Record a Sale** and in **Revenue by date range** use the sale's **purchase date** for filtering. They are **not a cash-receipts-by-payment-date report**.
- **Gross profit** and recognized revenue include both paid and unpaid sales because the merchandise was delivered/sold; these values are **not the same as cash received**.
- The company finance overview now adds **paid manual sales** to its preexisting **Collected (including tax)** figure, and displays **Unpaid manual sales** and **Manual sales with unconfirmed payment** separately from unpaid issued invoices. The manual-sale path still does not generate an invoice or record tax.
- English and Arabic UI labels are included.

## API (existing authorization enforced)

- `POST /api/companies/{companyId}/manual-sales`

  ```json
  {
    "customerName": "Walk-in customer",
    "customerUserId": null,
    "itemId": 33,
    "quantity": 2,
    "purchaseDate": null,
    "paymentStatus": "UNPAID"
  }
  ```

  For a registered customer set `customerName` to null and send their eligible `customerUserId`.

- `POST /api/companies/{companyId}/manual-sales/{saleId}/mark-paid`: records full payment once; returns updated sale including `paymentStatus: "PAID"` and `paidAt`.
- `GET /api/companies/{companyId}/manual-sales`: each sale includes `paymentStatus` and `paidAt`; date filters are unchanged.

## Database

- Apply **Flyway V22__manual_sales_payment_status.sql** to a backed-up database. Do not edit V20 or V21 migrations that were already applied.
- Columns: `payment_status` (`PAID`, `UNPAID`, `UNKNOWN`) and nullable UTC `paid_at`.
- New frontend form requires a choice; older API clients omitting `paymentStatus` safely record `UNKNOWN`, not falsely paid.

## Deployment/QA checklist

1. Back up MySQL and deploy the backend and Angular frontend together.
2. Let Flyway apply V22 (verify `flyway_schema_history`).
3. Record a new **UNPAID** sale: inventory decreases once, the customer and sale remain visible, **Amount due** appears, no cash is collected.
4. Use **Mark as paid**: amount moves from unpaid to paid, `paidAt` is populated, inventory and gross-profit totals do not change.
5. Retry the action: verify HTTP 409 (cannot be counted twice).
6. Test both **registered** and **unregistered** customer sales; verify staff/clients cannot use protected endpoints.
7. Check company summary cash and date-range totals, plus Arabic translations/mobile layout.
8. Verify historical V33 records show **Payment not recorded** and are excluded from cash collected until confirmed.

### Limits

This V34 implementation tracks **full settlement only**, not partial payments, installments, payment methods, due dates, credit limits, or refunds. These should be designed separately if required.

### Build verification

TypeScript syntax transpilation, duplicate translation-key checks, and ZIP integrity checks can run in this environment. Full Maven/Angular compilation and end-to-end database integration tests must be run locally or in CI before production deployment.
