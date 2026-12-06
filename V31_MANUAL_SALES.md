# Wolf Tech Repair — V31: Manual / in-person item sales

This release extends V30.1. It records an owner/manager's in-person sales without using customer online checkout.

## Owner / manager workflow

1. Sign in as an active member with company role OWNER or MANAGER.
2. Choose the company in **My workspace**.
3. Open **Commerce → Record a sale** (`/manual-sales`).
4. Enter **Client name**, select the **Product sold**, enter **Quantity sold**, and optionally choose **Purchase date**.
5. Leave purchase date empty to use the backend's current **UTC date**.
6. Click **Record sale and deduct stock**. The sale is saved and stock is reduced in a single database transaction.
7. View sale history with client name, item, date, quantity, and sale total. Search history by customer, product name, SKU, or sale number.

## Behavior and limits

- Only active company OWNER and MANAGER memberships can view/create manual sales. The server checks current membership; changing a JWT cannot grant access.
- Every sale is tied to exactly one existing active item in the selected company. It cannot consume more units than are in stock.
- Uses the same pessimistic item lock as customer checkout so concurrent sales/orders don't silently oversell.
- A SALE stock movement is created with a negative quantity and a matching sale record ID.
- The price, cost, product name/SKU, and currency are captured at the time of recording for historical accuracy.
- Manual sales now contribute to the **company finance overview** product revenue, direct product costs, and gross profit, and to **date-range product revenue** based on purchase date.
- Manual sale history **does not** create a customer account, website order, invoice, payment record, or a tax receipt. It does not automatically increase the *cash collected from invoices* figure; that remains based on confirmed invoice payments.
- There is no edit/delete/return workflow for manual sales in V31. Check entries before saving and follow your accounting process for refunds or corrections.
- Customer names are stored in company-controlled sales history; restrict access appropriately.

## API

Authenticated requests (JWT) for the selected company:

```
GET  /api/companies/{companyId}/manual-sales
POST /api/companies/{companyId}/manual-sales
Content-Type: application/json
{
  "customerName": "Client Name",
  "itemId": 42,
  "quantity": 3,
  "purchaseDate": null
}
```

`purchaseDate` may be `YYYY-MM-DD`, null, or omitted. Quantity must be a positive integer. Future dates and insufficient stock are rejected. Prices come from the current product selling price/active offer and aren't supplied by the browser.

## Database migration / deployment

- Back up your VPS MySQL database before deployment.
- Flyway runs `src/main/resources/db/migration/V20__manual_sales.sql` on backend startup, creating `manual_sales`. Existing tables aren't rewritten.
- Deploy **backend and frontend together**; the new UI requires the new API.
- Recommended backend check: `mvn -B -ntp clean test` and then `mvn -B -ntp clean package`.
- Recommended frontend check: `cd frontend && npm ci && npm run build`.
- If your Docker Compose services are named `backend` and `frontend`, use your usual deployment procedure to rebuild both services and confirm Flyway V20 was applied.

## QA status

- New/modified Java source passed Java compiler **syntax-only parsing** (11 files, zero syntax errors).
- Changed TypeScript files passed TypeScript parser **syntax-only parsing** (three files, zero syntax errors).
- Angular template HTML tags were checked for balanced structure.
- Full Maven JUnit suite, live MySQL Flyway validation, full Angular compiler build, and browser tests **have not been run** in this runtime (required Maven/Angular dependencies unavailable).
