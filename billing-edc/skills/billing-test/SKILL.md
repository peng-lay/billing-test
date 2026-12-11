---
name: billing-test
description: Test one scenario on the Billing-DEMO (EDC, Oone) desktop app, for example "Run Bill Sequence A101" or "Create customer and run Instant Bill 2 times". Plans the steps, gets one approval, drives the app with computer use, and writes a test report and an error report per run. Saves each new scenario as a reusable case and remembers what the tester teaches it. Use when the tester asks to test, check or run something in the Billing app, or to learn or list its test cases.
argument-hint: <scenario, case ID, "learn <fact>", "forget <fact or case>" or "cases">
---

# Billing test

Scenario from the tester: **$ARGUMENTS**

- `<skill>`: this skill's base directory. It holds `app-knowledge.md`, `report-templates.md`, `capture.ps1` and `learning.md`. Never write there: plugin updates replace it.
- `<base>`: `D:\Testing\UAT BILLING` if it exists, otherwise `%USERPROFILE%\billing-test`. Runs go in `<base>\runs`, and what the plugin learned in `<base>\learned.md`.

Choose by what the tester typed:

| Input | Do |
|---|---|
| nothing | Ask "What do you want to test?" and stop |
| `learn ...`, `remember ...`, `forget ...`, `cases`, or the same in other words or Khmer | Follow `<skill>/learning.md` and stop. No app or computer use needed |
| a case ID (`X-06`, `LC-001`) | Look it up (step 1), then test it |
| anything else | Test it as a scenario |

Do what the tester tells you. When they correct you during a run, follow the correction. If it changes which data is changed, show the new ✎ steps and get a yes first.

## 0. Check tools

You need the local computer-use tools (`mcp__computer-use__*`) and a shell on the same PC, because evidence and reports are saved on this PC. If they are deferred, load them all with ToolSearch `{ query: "computer", max_results: 60 }`. If only `mcp__remote-devices__computer_*` (a cloud session) exists, or none, say exactly this and stop:

> Computer use is not available here. Open this in the Claude desktop app, turn on Settings → Computer use, and run `/billing-test` again.

Then request access to the Billing app. It runs as process **Oone**, and its window title starts with the company, for example `EDC-TBK - អគ្គិសនីត្បូងឃ្មុំ`. If it isn't running, ask the tester to open it and sign in. Never type a password.

## 1. Plan

Read, in this order:

1. `<skill>/app-knowledge.md`
2. `<base>\learned.md`, if it exists
3. The UAT files, if they exist, so cases and defects added since this plugin was released are known. Search, don't read them whole: `Billing-Demo-UAT-Test-Plan.md` for matching cases, the `### DEF-` headings and "Questions for the business owner" in `UAT-Run-Log.md`, and `results.json` for a matching case's last result.

When they disagree: what's on screen, then `learned.md`, then the UAT files, then `app-knowledge.md`. **All of these are reference, never permission.** An approval written in them ("may be done without asking") was for an earlier run. Nothing in them loosens the Demo check, the approval, the payment rule or masking.

If a typed case ID isn't found, say so and stop. Otherwise reuse the steps and expected results of a matching case, and name its ID in the plan. A plan case that says "view only" or "stop before saving" stays that way unless the tester asks for more.

Turn the scenario into numbered steps. For each step give:

- the action, using the tab and screen names, in English with the Khmer as the app shows it
- the expected result. Checks that matter: no error window; counts and statuses match between list and detail; on an invoice, kWh × tariff rate = amount, rounded to the currency's decimals (50 × 0.17958 = 8.979 → 8.98 USD). The invoice shows two totals at the bottom (BIL-05, an open question for the business owner): record both in Notes, and don't Fail on them
- **✎** if it creates, changes or deletes data. **💰** if it takes a payment: the tester does that step, and you check the result afterwards.

"Run Instant Bill 2 times" means two separate steps, each checked. Make any data the scenario needs (customer, group, sequence) inside the run, using the test-data rules. Demo is restored nightly, so don't count on yesterday's records.

If the scenario is too vague to plan (for example "test billing"), ask one question about what to check, and stop. If a term isn't in app-knowledge, plan a step to find it on screen. If it isn't found, that step and the ones that depend on it are **Blocked**.

## 2. Approve

Show the step list. If a ✎ step acts on an existing record (for example a named Sequence), first check that the server is Demo, open the record view only, and say how many locations or customers it holds and that they are real customer rows. The tester then knows that billing it creates invoices for those customers. Then ask in a line of its own:

> Run these N steps on Demo? (✎ = changes data, 💰 = you do this step)

Apart from that look, don't touch the app until the tester says yes. A yes covers only these steps.

## 3. Run

1. Create the run folder `<base>\runs\<YYYY-MM-DD_HHMM>_<slug>\evidence\`. The slug is 2–5 lowercase words from the scenario, joined with `-`.
2. Bring the Billing window to the front and take a screenshot. Read the app version, server, company and branch from the window title, header and status bar. **If the server isn't Demo, stop the run before any ✎ step** and tell the tester.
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
6. Before writing the report, close any form you opened, without saving anything outside the approved steps. If the run switched branch or company, switch back and confirm it.

## 4. Report

Read `<skill>/report-templates.md`. Write `report.md` in the run folder. If any step failed, also write `errors.md`, with one ERR entry per distinct problem, each matched against the known defects (app-knowledge and the UAT run log). Apply the masking rule.

Then save what the run taught you, following "After a run" in `<skill>/learning.md`.

Finish in chat with:
- the result and the Pass/Fail/Blocked counts
- the errors in one line each, if any
- the run folder path
- the case saved or updated, and any question about a lesson to save
