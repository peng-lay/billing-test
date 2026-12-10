---
name: billing-test
description: Test one scenario on the Billing-DEMO (EDC, Oone) desktop app, for example "Run Bill Sequence A101" or "Create customer and run Instant Bill 2 times". Plans the steps, gets one approval, drives the app with computer use, and writes a test report and an error report per run. Use when the tester asks to test, check or run something in the Billing app.
argument-hint: <scenario to test, English or Khmer>
---

# Billing test

Scenario from the tester: **$ARGUMENTS**

The files named below (`app-knowledge.md`, `report-templates.md`, `capture.ps1`) are in this skill's base directory. Call it `<skill>` below.

If the scenario is empty, ask "What do you want to test?" and stop.

## 0. Check tools

You need the local computer-use tools (`mcp__computer-use__*`) and a shell on the same PC, because evidence and reports are saved on this PC. If they are deferred, load them all with ToolSearch `{ query: "computer", max_results: 60 }`. If only `mcp__remote-devices__computer_*` (a cloud session) exists, or none, say exactly this and stop:

> Computer use is not available here. Open this in the Claude desktop app, turn on Settings → Computer use, and run `/billing-test` again.

Then request access to the Billing app. It runs as process **Oone**, and its window title starts with the company, for example `EDC-TBK - អគ្គិសនីត្បូងឃ្មុំ`. If it isn't running, ask the tester to open it and sign in. Never type a password.

## 1. Plan

Read `<skill>/app-knowledge.md`. Turn the scenario into numbered steps. For each step give:

- the action, using the tab and screen names, in English with the Khmer as the app shows it
- the expected result. Checks that matter: no error window; counts and statuses match between list and detail; on an invoice, kWh × tariff rate = amount, rounded to the currency's decimals (50 × 0.17958 = 8.979 → 8.98 USD). The invoice shows two totals at the bottom (BIL-05, an open question for the business owner): record both in Notes, and don't Fail on them
- **✎** if it creates, changes or deletes data. **💰** if it takes a payment: the tester does that step, and you check the result afterwards.

"Run Instant Bill 2 times" means two separate steps, each checked. Make any data the scenario needs (customer, group, sequence) inside the run, using the test-data rules. Demo is restored nightly, so don't count on yesterday's records.

If the scenario is too vague to plan (for example "test billing"), ask one question about what to check, and stop. If a term isn't in app-knowledge, plan a step to find it on screen. If it isn't found, that step and the ones that depend on it are **Blocked**.

## 2. Approve

Show the step list. If a ✎ step acts on an existing record (for example a named Sequence), open it first, view only, and say how many locations or customers it holds and that they are real customer rows. The tester then knows that billing it creates invoices for those customers. Then ask in a line of its own:

> Run these N steps on Demo? (✎ = changes data, 💰 = you do this step)

Don't touch the app until the tester says yes. A yes covers only these steps.

## 3. Run

1. Create the run folder `<runs>\<YYYY-MM-DD_HHMM>_<slug>\evidence\`. `<runs>` is `D:\Testing\UAT BILLING\runs` if `D:\Testing\UAT BILLING` exists, otherwise `runs` in the current working folder. The slug is 2–5 lowercase words from the scenario, joined with `-`.
2. Bring the Billing window to the front and take a screenshot. Read the app version, server and branch from the header. **If the server isn't Demo, stop the run before any ✎ step** and tell the tester.
3. For each step:
   - Do the action. Respect the timings in app-knowledge before you call something slow or empty.
   - With the Billing window in front, save evidence:
     `powershell -NoProfile -ExecutionPolicy Bypass -File "<skill>/capture.ps1" -Path "<run>\evidence\step-NN-<what>.png" -ProcessName Oone`
     It records whatever is on screen over the Billing window, so bring Billing to the front right before each capture.
     If the capture fails, note it in the step and carry on.
   - Compare with the expected result. Record Pass / Fail / Blocked, and what you saw, with exact message text and timings.
   - On a 💰 step, tell the tester what to do, wait until they say it's done, then check it.
4. **Pause and ask** if the app opens a window or asks to change data in a way that isn't in the approved steps (for example, Start Service opening by itself after a deposit). The default answer is to close it without saving.
5. A Fail doesn't stop the run. Steps that can't work because of it become Blocked. A DEF-12 error on save: press Save once more and note "DEF-12 reproduced".
6. Before writing the report, close any form you opened, without saving anything outside the approved steps.

## 4. Report

Read `<skill>/report-templates.md`. Write `report.md` in the run folder. If any step failed, also write `errors.md`, with one ERR entry per distinct problem, each matched against DEF-01..13. Apply the masking rule.

Finish in chat with three lines:
- the result and the Pass/Fail/Blocked counts
- the errors in one line each, if any
- the run folder path
