# WolfTech V35 — Manual Sale and Repair Invoice Discounts

Based on V34.1. Adds a transaction-level discount at creation time to **Record Sale** and **Repair Invoice**. Existing product offer percentages still apply before the manual-sale discount. No discount is added to online order invoices.

## Features

- Owner/managers choose **No discount**, **Percentage (%)** (0–100), or **Fixed amount** (up to pre-tax subtotal).
- Live preview shows subtotal, discount, new total, cost, and gross profit in Record Sale. Sales history stores and displays the discount and net selling total.
- Repair Invoice draft creation has the same options. The customer view and printable invoice show a separate discount line. Manager-only cost/profit view uses the discounted pre-tax revenue.
- Net revenue is used in manual sales paid/unpaid accounting, company overview, dated revenue reporting, and repair summary. Cost snapshots are not changed by discounts.
- Values are validated and calculated again by the Spring Boot backend using `BigDecimal` and half-up cent rounding. Discount cannot exceed subtotal. An invoice with zero final total is still rejected by existing invoice rules.
- Old transactions have no discount. An existing invoice cannot have its discount edited after creation; voiding and reissuing is subject to existing rules and source constraints.

**Calculation:** `discountAmount = subtotal * percentage / 100` (rounded to 2 decimal places) or a fixed amount; `netTotal = subtotal - discountAmount` for manual sales; `invoiceTotal = subtotal - discountAmount + providedTaxAmount` for repair invoices. Tax amount is entered manually as before; it is *not* automatically recalculated.

## Database migration

`src/main/resources/db/migration/V23__sale_and_repair_invoice_discounts.sql`

Adds discount type/value/amount columns to `manual_sales` and `invoices`. Flyway applies automatically on backend startup, following V22. Existing rows default to `NONE`, `0.00`, `0.00`.

## Ubuntu / Docker upgrade (preserve data and your .env)

The full ZIP is source code; it does **not** include your Ubuntu `.env` or database/image volumes. Make a backup of the *running MySQL database* first:

```bash
cd ~/repairAndEcommerce
mkdir -p ~/wolftech-backups
sudo docker compose exec -T db sh -c 'exec mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --single-transaction --routines --triggers repair_management' > ~/wolftech-backups/before_v35.sql
ls -lh ~/wolftech-backups/before_v35.sql
```

Then copy the changed files from the V35 CHANGED_FILES ZIP over the files in `~/repairAndEcommerce` (not a nested extra directory). `unzip -o` from the project root is sufficient **if** your current source matches V34.1. Do NOT replace `.env`. Build and start:

```bash
cd ~/repairAndEcommerce
sudo docker compose up -d --build backend frontend
sudo docker compose logs --tail=100 backend
sudo docker compose ps
```

Verify the log prints `Successfully validated ... migrations`, `Current version ... 23`, and `Started RepairProjectApplication`, then test both flows in the UI. Flyway schema migrations on MySQL may not be transactional; preserve backups and **never** delete Docker volumes for this upgrade.

## API

`POST /api/companies/{companyId}/manual-sales` accepts `discountType` and `discountValue`, alongside existing fields. `POST /api/companies/{companyId}/invoices` accepts the same fields for repair invoices (`repairId`, `taxAmount`). Accepted `discountType`: `NONE`, `PERCENT`, `FIXED`. Both fields optional and default to zero discount. Responses include `discountType`, `discountValue`, and `discountAmount`. Manual-sale response additionally includes `subtotalBeforeDiscount`.

## Tests

New Java unit tests cover discount rounding, input limits, sale profit, and invoice profit. Tests still need to run in a full Maven environment (`mvn test`), and frontend needs an Angular build (`npm ci && npm run build`) before production rollout.
