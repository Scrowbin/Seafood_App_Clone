# Seafood Shop Management

A Windows desktop application for running a seafood shop: taking orders, applying vouchers and loyalty points, printing receipts, and tracking stock by import batch and expiry date. The interface is in Vietnamese.

Built by a team of two for a Software Engineering course, March to May 2025.

<!-- Add 2 or 3 screenshots to a docs/ folder and link them here, for example:
![Order screen](docs/order.png)
![Vouchers](docs/voucher.png)
-->

## Features

- **Orders:** choose products from a specific import batch, check the quantity against remaining stock, apply a voucher, use loyalty points and calculate change
- **Receipts:** preview and print a receipt for each order
- **Vouchers:** fixed-amount or percentage discounts, with a minimum order value, a discount cap and start/end dates
- **Stock:** record imports from suppliers and write off expired batches automatically when a user signs in
- **Customers:** contact details and loyalty points
- **Employees:** staff accounts with admin and sales roles
- **Reports:** revenue and best-selling product charts, with CSV export

## Tech stack

C#, .NET 8, Windows Forms, SQL Server (Microsoft.Data.SqlClient), WinForms.DataVisualization, NAudio

## Structure

The code has three layers. Forms call the business layer, which calls the data layer.

| Project (in `SourceCode_CNPM/`) | Role |
|---|---|
| `HaiSan/` | Windows Forms screens |
| `BUS/` | Business rules: order totals, discounts, points, validation |
| `DAL/` | SQL Server access with parameterised queries |
| `DTO/` | Data objects shared by the layers |
| `Infrastructure/` | Configuration and user session |

## Run it

You need Windows, the .NET 8 SDK and SQL Server with Windows authentication.

1. Run `database/haisan.sql` in SQL Server Management Studio. It creates the `haisan` database and sample data.
2. Start the app:

   ```
   dotnet run --project SourceCode_CNPM/HaiSan/GUI.csproj
   ```

3. On first start, enter your server name (for example `localhost` or `.\SQLEXPRESS`), enter `haisan` as the database, and tick the Windows authentication box.
4. Sign in with a demo account:

| Role | Username | Password |
|---|---|---|
| Admin | `demo_admin` | `Admin@123` |
| Sales | `demo_sale` | `Sale@123` |

New employees get the part of their email before the `@` as a username, and `ChangeMe@123` as a first password.

To play background music, add your own file at `SourceCode_CNPM/HaiSan/Images/bg.mp3` and rebuild.

## Who built what

- **[Scrowbin](https://github.com/Scrowbin):** order screen and order logic, vouchers and discounts, receipts, main window, first-run configuration
- **[Teammate, add name or GitHub link with their permission]:** products, imports, inventory and expired stock, employees, customers, reports, sign-in, and most of the data layer

## Known limitations

- Passwords are stored as unsalted SHA-256. A real deployment should use a salted password hash such as bcrypt.
- Saving an order updates points, the order and stock in separate steps, without one database transaction.
- The configuration screen accepts a SQL Server username and password, but the app currently connects only with Windows authentication.
- There are no automated tests.

All people, contacts and accounts in the sample data are made up.
