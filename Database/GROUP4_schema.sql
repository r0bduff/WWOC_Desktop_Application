/* GROUP4 database - rebuilt for SQL Server LocalDB.
 *
 * The original schema was lost; this was reconstructed from the typed DataSets
 * (GROUP4DataSet*.xsd) and the SQL / stored-procedure calls in the C# code.
 *
 * Run with:
 *   sqlcmd -S "(localdb)\MSSQLLocalDB" -i Database\GROUP4_schema.sql
 *
 * WARNING: re-running drops and recreates the GROUP4 database (all data is lost).
 */
USE master;
GO
IF DB_ID('GROUP4') IS NOT NULL
BEGIN
    ALTER DATABASE GROUP4 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE GROUP4;
END
GO
CREATE DATABASE GROUP4;
GO
USE GROUP4;
GO

/* ---------- Tables ---------- */

/* accessLevel: 1 = view only, 2 = admin (manage tab, approve orders), 3 = can create orders */
CREATE TABLE dbo.Users (
    userID      INT IDENTITY(1,1) PRIMARY KEY,
    username    NVARCHAR(50)  NOT NULL UNIQUE,
    password    NVARCHAR(100) NOT NULL,          -- plain text, as in the original app
    name        NVARCHAR(30)  NOT NULL,
    accessLevel INT           NOT NULL,
    lockedOut   BIT           NOT NULL DEFAULT 0,
    counter     INT           NOT NULL DEFAULT 0 -- failed login attempts
);

CREATE TABLE dbo.Vendors (
    vendorID    INT IDENTITY(1,1) PRIMARY KEY,
    vendorName  NVARCHAR(MAX) NOT NULL,
    vendorEmail NVARCHAR(MAX) NOT NULL
);

CREATE TABLE dbo.Location (
    locationID INT IDENTITY(1,1) PRIMARY KEY,
    name       NVARCHAR(20) NULL,
    Street     NVARCHAR(20) NULL,
    City       NVARCHAR(10) NULL,
    State      NVARCHAR(10) NULL,
    ZIP        NVARCHAR(10) NULL,
    type       NVARCHAR(10) NULL
);

CREATE TABLE dbo.Parts (
    partID        INT IDENTITY(1,1) PRIMARY KEY,
    itemDesc      NVARCHAR(50) NULL,
    costUSD       FLOAT        NOT NULL,
    vendorID      INT          NOT NULL,
    qty           INT          NULL,
    reorderPoint  INT          NOT NULL,
    reorderAmount INT          NOT NULL,
    exptdLife     INT          NOT NULL,
    shipmentTime  NVARCHAR(10) NOT NULL,
    locationID    INT          NULL
);

CREATE TABLE dbo.Orders (
    orderID          INT IDENTITY(1,1) PRIMARY KEY,
    userID           INT           NOT NULL,
    poDate           DATETIME      NULL,
    shippingTime     DATETIME      NULL,
    terms            NVARCHAR(MAX) NULL,
    subtotal         FLOAT         NULL,
    salesTax         FLOAT         NULL,
    shippingHandling FLOAT         NULL,
    totalPrice       FLOAT         NULL,
    approved         BIT           NULL,
    received         BIT           NULL
);

/* No foreign keys: Order.cs deletes an order before its line items. */
CREATE TABLE dbo.Order_Line_Item (
    partID    INT   NOT NULL,
    orderID   INT   NOT NULL,
    qty       INT   NULL,
    unitPrice FLOAT NULL,
    PRIMARY KEY (partID, orderID)
);
GO

/* ---------- Stored procedures (used by Login.cs and user.cs) ---------- */

CREATE PROCEDURE dbo.isUsername @Username NVARCHAR(50) AS
    SELECT userID FROM dbo.Users WHERE username = @Username;
GO
CREATE PROCEDURE dbo.pullCounter @Username NVARCHAR(50) AS
    SELECT counter FROM dbo.Users WHERE username = @Username;
GO
CREATE PROCEDURE dbo.incrementCounter @Username NVARCHAR(50), @Counter INT AS
    UPDATE dbo.Users SET counter = @Counter WHERE username = @Username;
GO
CREATE PROCEDURE dbo.isLocked @Username NVARCHAR(50) AS
    SELECT lockedOut FROM dbo.Users WHERE username = @Username;
GO
CREATE PROCEDURE dbo.lockUser @Username NVARCHAR(50) AS
    UPDATE dbo.Users SET lockedOut = 1 WHERE username = @Username;
GO
CREATE PROCEDURE dbo.checkUsername @Username NVARCHAR(50), @Password NVARCHAR(100) AS
    SELECT userID AS userId FROM dbo.Users WHERE username = @Username AND password = @Password;
GO
CREATE PROCEDURE dbo.PullUser @UserId INT AS
    SELECT userID, username, password, name, accessLevel, lockedOut, counter
    FROM dbo.Users WHERE userID = @UserId;
GO
CREATE PROCEDURE dbo.UpdateUsers @UserId INT, @AccessLevel INT, @LockedOut BIT, @Counter INT AS
    UPDATE dbo.Users
    SET accessLevel = @AccessLevel, lockedOut = @LockedOut, counter = @Counter
    WHERE userID = @UserId;
GO

/* ---------- Seed data ---------- */
/* Login.cs passes the username and password unquoted, so they must be plain letters/digits
 * starting with a letter (no spaces or symbols). */

INSERT INTO dbo.Users (username, password, name, accessLevel) VALUES
    ('admin',   'admin',   'Admin User',   2),
    ('buyer',   'buyer',   'Buyer User',   3),
    ('viewer',  'viewer',  'Viewer User',  1);

/* Locations are placeholders (no real location data was available). */
INSERT INTO dbo.Location (name, Street, City, State, ZIP, type) VALUES
    ('Main Warehouse', '100 Main St', 'Midland', 'TX', '79701', 'Warehouse'),
    ('Field Site A',   '5 Ranch Rd',  'Odessa',  'TX', '79761', 'Field');

/* Parts and vendors below come from "MIS Capstone Inventory Data.xlsx" (sheet: Inventory).
 *  - Vendor emails were not in the spreadsheet: example.com placeholders.
 *  - reorderAmount was not in the spreadsheet: set to 2x the reorder threshold.
 *  - All parts are placed at location 1 (Main Warehouse).
 *  - "Item #" is kept as partID. */
INSERT INTO dbo.Vendors (vendorName, vendorEmail) VALUES
    ('Tillery Park',    'orders@tillerypark.example.com'),
    ('BPMMP',           'orders@bpmmp.example.com'),
    ('BJ',              'orders@bj.example.com'),
    ('VARCO',           'orders@varco.example.com'),
    ('Triplex',         'orders@triplex.example.com'),
    ('Baker Hughes',    'orders@bakerhughes.example.com'),
    ('Texas Oil Tools', 'orders@texasoiltools.example.com'),
    ('BOMCO',           'orders@bomco.example.com'),
    ('CNPS',            'orders@cnps.example.com'),
    ('Bentec',          'orders@bentec.example.com');

SET IDENTITY_INSERT dbo.Parts ON;
INSERT INTO dbo.Parts (partID, itemDesc, costUSD, vendorID, qty, reorderPoint, reorderAmount, exptdLife, shipmentTime, locationID)
SELECT p.partID, p.itemDesc, p.costUSD, v.vendorID, p.qty, p.reorderPoint, p.reorderPoint * 2, p.exptdLife, p.shipmentTime, 1
FROM (VALUES
    (456789087, 'Hydraulic Power Unit',     1500,   'Tillery Park',    3,  1,  90,   '7-10 days'),
    (456789088, 'Derrick',                  875000, 'BPMMP',           1,  1,  1825, '60-90 days'),
    (456789089, '750 Ton Dynaplex Hook',    1400,   'BJ',              8,  2,  30,   '7-10 days'),
    (456789090, 'Kelly',                    50000,  'VARCO',           4,  1,  45,   '7-10 days'),
    (456789091, 'Triplex Mud Pump',         45000,  'Triplex',         9,  2,  20,   '7-10 days'),
    (456789092, '6 3/4" Tooth Tricone Bit', 25000,  'Baker Hughes',    2,  1,  3,    '7-10 days'),
    (456789093, 'Blowout Preventer',        75000,  'Texas Oil Tools', 4,  2,  1825, '60-90 days'),
    (456789094, 'Shale Shaker',             22500,  'BOMCO',           6,  1,  150,  '7-10 days'),
    (456789095, 'API Drill String',         8000,   'CNPS',            50, 25, 3,    '7-10 days'),
    (456789096, 'MDS Racking Board',        3700,   'Bentec',          23, 10, 1,    '7-10 days')
) AS p (partID, itemDesc, costUSD, vendorName, qty, reorderPoint, exptdLife, shipmentTime)
JOIN dbo.Vendors v ON v.vendorName = p.vendorName;
SET IDENTITY_INSERT dbo.Parts OFF;
GO
