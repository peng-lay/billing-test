# Billing-DEMO app knowledge

Taken from the UAT at `D:\Testing\UAT BILLING` (07–11/12/2026, app v12.3.3.820 → v12.4.4.120). If what's on screen differs from this file, trust the screen and say so in the report.

## Environment

- Windows desktop app, Demo server, company EDC-TBK. Branches: TBK-HQ (company default), TBK-MM, TBK-PK, TBK-CK.
- The sign-in window also offers other servers, including Production. This plugin runs on **Demo only**: Demo1, SIT, UAT and the rest don't count.
- The header and status bar show the user, branch, server and version. The window title shows the company. **The server must read Demo before any step that changes data.**
- Demo is restored every night. Records from earlier days are gone, so make what you need in the run.
- The window may be hidden by the PC screensaver after 7 minutes. Long runs need the screen kept awake.

## Tabs (top menus) and their screens

| # | Tab | Khmer | Screens |
|---|---|---|---|
| 1 | Run Bill | ការចេញវិក្កយបត្រ | Billing Sessions (buttons: Start Billing, Validate Reading, Issue Invoice, Print), Reading Schedule, Reading Batches (= **Sequence**), Reading Groups, Invoice Issue History, Batch Reading History, Automatic Readings, Timed Readings (OMMD), Trial Invoices, Tariff Table, Fixed Charges, Deposit Table, Failed Transmissions, Invoice Model |
| 2 | Payments | ការទទួលប្រាក់ | Payment Counter (Open/Close/Reopen Counter), Receive Payment, Verify Receipts, Other Receipts, Payment Reports, Offline Payment List, Download Payment List, Convert Payment Data, Bank Payments, Verify Bank Payments, Pending Customer Transmissions, Other Payment Operations; setup: Cash Denominations, Payment Methods, Counter Types, Counters, Payment Priorities, Bank Payment Setup |
| 3 | EDC APP | EDC APP | Requests, Company Setup, Social Account Users, Banks, General Settings, Attachments, Deposit/Invoice/Connection Transactions, app reports |
| 4 | Customer Service | សេវាកម្មអតិថិជន | Service Requests, EDC App Requests Without Branch, Branch Transfer History, Notifications, Other Numbering, Activity by Section Report, Inbound/Outbound Documents |
| 5 | Customers | អតិថិជន | Customers (add/edit), Start Service, Customers Awaiting Connection, Notifications, Social Accounts, Social Account Groups, Debt Review, Exempt Customers, Current Usage Location Status Report |
| 6 | Energy | ថាមពល | Areas, Cabins, Service Doors, Cabin Branch Transfer History, Meters, Meter Types, Energy Units, Reading Devices |
| 7 | Company | ក្រុមហ៊ុន | Companies, Branches, Roles/Functions, Employees, Data Operations |
| 8 | Settings | ការកំណត់ | Customer, billing, account, energy, notification and other setup (classes, connection types, reading periods, due-date and debt conditions, accounts, currencies, exchange rates, templates, number sequences, holidays, villages) |
| 9 | Reports | របាយការណ៍ | Billing, deposit, payment, customer, debt, energy, GL, consolidated and audit reports |
| 10 | Quarterly Reports | របាយការណ៍ត្រីមាស | Quarterly report tables |
| 11 | System Security | សុវត្ថិភាពប្រព័ន្ធ | Users, Roles, Usage Validation, Usage History, System Configuration |

The General checks (login, navigation) cover the whole app, not one tab.

## Terms the tester uses

| Term | Meaning in the app |
|---|---|
| **Sequence** / ដុំស្រង់ | A reading batch: Run Bill → Reading Batches (for example A140, D821). It has a group, location count, status and reading dates. |
| **Instant Bill** | Create an invoice directly from a customer's installation. **Location not known yet, and it may not exist in this version.** Look on screen (Customers tab, the customer's record or installation). If it can't be found, the step is **Blocked: feature not available yet**. The tester will add its location here later. |
| Run bill / billing run | Billing Sessions: Start Billing → Validate Reading → Issue Invoice. |
| Start service | Customers → Start Service: needs reading batch, line, meter place, start date and a meter. Asks for a deposit first. |
| Counter | Payments → Payment Counter. Deposits need a **Bond** counter; a Normal counter greys the deposit out with no message. |
| IN | Customer installation number (8 digits). |

## Switching branch or company (X-06, X-07)

- Use the picker in the status bar. The app restarts by itself with no new sign-in, and the status bar (and the window title, for a company) shows the new one.
- The picker offers only what Security > Users gives the account.
- **Limited to the session branch:** Billing Sessions, schedules, batches and groups, issue history, counters and payments, customer lists such as Awaiting Connection, Energy lists, and the billing, deposit, payment, customer, energy and GL reports (these have their own branch filter). Rows from another branch there are a question for the tester, not a Fail.
- **Covers the whole company:** customer search. Each company has its own customer number prefix.
- **Shared by everyone:** Automatic Readings, reading devices, settings.
- The same group code (for example 009) can exist on two branches with different batches. Say which branch.
- Lists with a company filter start on the session's company.

## Expected timings (so slow is not reported as broken)

- Start Billing: about 75 s for one location. Issue Invoice: up to about 5 min.
- First invoice print preview can stay blank for about 95 s. The second loads in about 20 s.
- Saving a new customer location: about 80 s. Bank Payments: up to 90 s.
- Saving an Other Operation: over a minute.
- Some reports take 4–7 minutes. The server connection error after about 5 minutes is DEF-02.
- Lists may show "no data" while still loading. Wait, or reopen, before calling a list empty.

Report a wait beyond these as a Fail, with the time.

## Known behaviours (not defects unless the tester says so)

- Saving a deposit opens Start Service by itself.
- Enter on a single customer search match opens Edit customer directly.
- Date boxes: ticking fills in today. When typing, click each part (day, month, year) first.
- A tab left open overnight keeps yesterday's date range. Reset the range before checking new records.
- The branch matters: some lists are empty on TBK-HQ and full on TBK-MM.
- Saving a payment prints a receipt to Microsoft Print to PDF and leaves a 0-byte file in Documents.

- Receive Payment fills in the amount rounded down to 100 riel, so a 50 KHR balance starts at 0.
- Other Payment Operations saves without asking for confirmation. Open, Close and Reopen Counter do ask.
- Start Billing with nothing selected is refused. Validate stops on a missing reading. Issue shows what it will act on first.
- Typing in Cabin Branch Transfer's note is cut to 50 characters. Adding the same meter twice in Start Service is ignored with no message.

## Open questions: note them, don't Fail on them

Waiting for the business owner. The UAT run log may have newer answers.

- Invoice: two totals at the bottom (BIL-05).
- Deposit, Invoice and Connection Transactions shows other companies' rows (M-EDC-07).
- Reports: billing dates inside the period listed as not billed (RPT-BIL-04); Other Receipts missing from its list (RPT-PAY-04); penalty interest compounds daily (RPT-PAY-07); consolidated GL and receipt totals differ (RPT-CON-01/04); negative net deposit (RPT-CON-05).
- EDC App users listed twice (M-EDC-09). A newly linked social account is refused as not linked (M-CUS-06).

## Known defects: report a match as "DEF-xx reproduced"

| ID | Where | How to recognise it |
|---|---|---|
| DEF-01 | Billing Sessions | Switching status Invoiced → Not yet invoiced → All changes the chosen date, and the list goes empty |
| DEF-02 | Offline Payment List, Pending Customer Transmissions, Data Operations and slow reports | Server connection error window (តំណរភ្ជាប់ទៅកាន់ម៉ាស៊ីនមេ មានបញ្ហា!) appears later, over another screen |
| DEF-03 | Pending Customer Transmissions | Opens with all rows ticked, and the button says Resend (all) |
| DEF-04 | Status change report | Staff name wraps and the second line is cut off |
| DEF-05 | Credit Control | Old debt does not go down after a payment (not followed up) |
| DEF-06 | Customers Awaiting Connection | The same location is listed several times |
| DEF-07 | Receive Payment (USD deposit) | "Object reference not set to an instance of an object." and nothing saved (not seen since v12.4.4.120) |
| DEF-08 | Trial Invoices | Issuing a trial invoice shows the server connection error, and the batch goes back to Validated |
| DEF-09 | EDC APP searches | A raw database error with internal names. After it, View does nothing |
| DEF-10 | EDC APP → Banks | Search finds nothing |
| DEF-11 | Villages/Communes | Change history: "the link for this request was not found" |
| DEF-12 | Any first save | "Violation of PRIMARY KEY constraint 'PK_AuditTrail'…". Nothing saved. A second Save works |
| DEF-13 | Exchange Rates | No rows on Demo |

If a DEF-12 error appears on a save, press Save once more, record it as "DEF-12 reproduced", and go on.

## Test data rules

- Names start with `UAT-` (for example UAT-CUST-1210, UAT-GRP, UAT-B1). The phone is `000000000`. No real people's details.
- Only act on records this run created, or a record the tester named in the scenario.
- List every record the run created in the report's "Test data created" section.
- Never post a payment yourself: hand that step to the tester, then check the result.
- Don't resend, reverse, disconnect, send messages to customers, or change settings, tariffs or access unless the scenario asks for it and the tester approved it.
