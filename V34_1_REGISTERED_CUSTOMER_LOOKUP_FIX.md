# WolfTech V34.1 — Manual sales registered-customer lookup

## Symptom

The Angular `Record a sale` page displays **Could not search registered customers** and DevTools shows HTTP **500** for `GET /api/companies/{companyId}/manual-sales/registered-clients?q=...`. Other manual-sales requests can still succeed.

## Change

- `UserRepository.findEligibleManualSaleClients(term)` now uses a *parameterized, MySQL-native, 20-row limited* lookup instead of this screen's shared JPQL search. This isolates the sales screen from JPQL string-function/pagination translation issues. The `users` table already uses a case-insensitive MySQL collation (`utf8mb4_0900_ai_ci`). This is a defensive compatibility fix, **not a confirmed diagnosis** of the original 500 (the backend exception was not provided).
- Search is still limited to **active `CLIENT` accounts** with **no active company membership**, matching the original security rules.
- Existing repair-client lookup remains unchanged.
- The `ManualSaleServiceTest` mock and invalid-search check were updated.
- No database changes or Flyway migration required.

## Install on Windows

Extract this ZIP and replace files under the same paths in `D:\techApp\repairAndEcommerce`, then restart Spring Boot.

```powershell
cd D:\techApp\repairAndEcommerce
mvn clean test
mvn spring-boot:run
```

Open `/manual-sales`, select **Registered account**, and search a name or email. If the searched email is not in `users`, a successful response should be HTTP 200 with an empty JSON array (`[]`)—not 500.

## If HTTP 500 persists

The browser screenshot does not show the backend exception. Copy the **first `Caused by:`** error and related `SQLState` / SQL message from the terminal running Spring Boot. Also check these non-destructive queries:

```sql
USE repair_management;
SHOW COLUMNS FROM users;
SHOW COLUMNS FROM company_members;
SELECT id, full_name, email, platform_role, active
FROM users
WHERE platform_role = 'CLIENT'
LIMIT 20;
```

Never drop or reimport your database simply to fix this endpoint. No changes to existing sales or inventory are required.

## Validation status

ZIP contents and source references were checked; Maven tests were **not executed** because Maven and a test MySQL database are unavailable in the packaging environment. This is not a verified end-to-end fix until retested on your machine.
