WOLFTECH V34.1 - Maven test fix

Fixes:
  PlatformRoleV22Test.adminMayEditOwnerRoleButNotGrantSuperAdmin
  IllegalArgumentException: Invalid public account type

Extract at the repository root, e.g.:
  D:\techApp\repairAndEcommerce\

Only one test source file is replaced:
  src/test/java/com/repairmanagement/repairproject/user/PlatformRoleV22Test.java

The test creates an initial CLIENT account, then verifies it can be promoted to OWNER and not SUPER_ADMIN.
This preserves existing production account-registration restrictions.

After extracting, verify line 23 contains PlatformRole.CLIENT, then run:
  mvn -Dtest=PlatformRoleV22Test test
  mvn clean test

If the same error persists, please share line 23 from your local source and the User constructor; do not bypass Maven tests.

This patch has not undergone a Maven run in this environment.
