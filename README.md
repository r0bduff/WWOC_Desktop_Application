# WWOC_Desktop_Application
This is the desktop application portion of the inventory management system for Wildcat Wells Oil Company

## Running locally

Requires Visual Studio 2022 (".NET desktop development" workload, which includes SQL Server LocalDB).

1. Create the database (drops and recreates `GROUP4` if it already exists):
   ```
   sqlcmd -S "(localdb)\MSSQLLocalDB" -i Database\GROUP4_schema.sql
   ```
2. Open `WWOC_Desktop_App/WWOC_Desktop_App.sln` and press F5.
3. Log in with one of the seeded accounts:

   | Username | Password | Access level |
   |----------|----------|--------------|
   | admin    | admin    | 2 - admin (manage tab, approve orders) |
   | buyer    | buyer    | 3 - create orders |
   | viewer   | viewer   | 1 - view only |

The connection string lives in `WWOC_Desktop_App/App.config`.
The schema was reconstructed from the typed DataSets and code, since the original database is gone.
