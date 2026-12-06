# WolfTech V32 — Manual Sales Profit & Date-Range Gross Profit

This update is based on **V31**. It does not change the database schema and preserves existing V31 sale records, roles, stock deductions, and order workflows.

## Record Sale (owner/manager)

- Displays **unit acquisition cost**, **estimated sales revenue**, **estimated cost of goods sold**, and **estimated gross profit** before recording a manual sale.
- Sales history displays the actual saved **total cost** and **gross profit** for every sale.
- Header cards show the count, units, revenue, cost of goods sold, and gross profit **for the applied date range**.
- New **From / To / Apply range / All dates** controls filter history server-side on the sale's `purchaseDate` (UTC date). An empty range shows all historical sales (same initial behavior as V31). The inclusive maximum filtered period is 366 days, ending no later than today's UTC date. Both endpoints must be provided for filtering.
- Search remains a *client-side text filter* on the date-filtered records. Summary cards summarize **all sales in the selected date range**, regardless of search text.
- Owner/manager access restrictions remain in place. A saved sale still deducts inventory exactly once and creates a stock movement.

### API extensions (backwards-compatible)

`GET /api/companies/{companyId}/manual-sales?from=YYYY-MM-DD&to=YYYY-MM-DD`

`GET` without `from` and `to` still returns all company manual sales. The manual-sale response now includes `totalCostPrice` and `grossProfit`; historical unit cost and unit selling price were already stored in V31.

**Manual sale profit** = `quantity × (saved unit selling price − saved unit acquisition cost)`.

## Dashboard — Revenue by date range

The existing `GET /api/companies/{companyId}/finance/date-range?from=...&to=...` response now includes:

- `directCosts`: saved acquisition costs on completed online orders and manual sales in the period, plus repair labor costs and parts costs for completed/delivered repairs in the period.
- `grossProfit`: product revenue plus repair revenue **minus directCosts**.

Delivery fees are included in `totalRevenue` but intentionally **excluded from gross profit** because the app does not track corresponding delivery costs. This follows the existing company overview gross profit convention. **Gross profit is not net profit**: it excludes operating expenses, platform/payment fees, and taxes. The report attributes completed online orders and repairs to their UTC completion dates and manual sales to their user-entered purchase dates.

## Files affected

- Backend: `sales/ManualSaleView.java`, `sales/ManualSaleController.java`, `sales/ManualSaleService.java`, `sales/ManualSaleRepository.java`, `finance/CompanyRevenueRangeService.java`, `finance/CompanyRevenueRangeView.java`.
- Frontend: `pages/manual-sales.page/*`, `pages/dashboard.page/dashboard.page.ts`, `pages/dashboard.page/dashboard.page.html`, `core/models/model.ts`, `core/services/store-language.service.ts`.
- Tests: `ManualSaleServiceTest.java`, `CompanyRevenueRangeServiceTest.java`.

## Deploy / verify

1. Back up the MySQL database as standard procedure. **No new SQL migration is required for V32.**
2. In the project root, build the backend with `mvn clean test` and the frontend with `cd frontend && npm ci && npm run build`.
3. Test a manual sale with quantity 2, saved selling price 60 and unit cost 25: revenue = 120, cost = 50, gross profit = 70.
4. Filter the Record Sale history by dates; verify the displayed summaries include only those sales, and the **All dates** button restores the full history.
5. Complete an online order and a repair, then verify the dashboard `directCosts` and `grossProfit` against their saved unit costs and labor/part costs. Verify delivery fees are not counted as gross profit.
6. Check that users without manager/owner company permissions cannot fetch confidential cost and profit records.
7. Test both English and Arabic UI and the mobile layout.

## Validation status

- Project and patch ZIP archives integrity-tested.
- Updated TypeScript sources checked for parse errors; translation keys checked for duplicates; templates checked for interpolation and tag balance.
- Java tests updated/added for sale snapshots, range validation and gross profit calculation.
- **Full Maven/JUnit and Angular builds were not run in this container** (Maven and project frontend dependencies are unavailable); these builds and integration tests are required before production deployment.
