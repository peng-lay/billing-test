# Billing EDC test plugin: design

**Date:** 10/12/2026 · **Status:** approved 10/12/2026

## Intent

A Claude Code plugin to test the Billing-DEMO desktop app (EDC-TBK), one scenario at a time. The tester describes in plain words (English or Khmer) what to test, for example:

```
/billing-test Run Bill sequence (ដុំស្រង់) A101
/billing-test Create customer, then run Instant Bill 2 times
```

The plugin drives the app, checks each step, and writes a test report and, if anything fails, an error report.

**Goals:** any scenario typed by the tester; repeatable; reports in the same style as the existing UAT (`D:\Testing\UAT BILLING`).
**Non-goals:** re-running all 170 plan cases in one go; updating `results.json` or the UAT folder.
**Anti-goals:** changing data the tester did not approve; touching anything but the Demo server; leaking passwords or customer numbers in report text.

## Approaches

1. **Skill-only plugin, Claude drives the app with computer use. Chosen by the tester.** Instructions plus app knowledge, almost no code. Handles any sentence, but each step is slow.
2. Skill plus a Python UI Automation helper (pywinauto). Faster and more exact, but it is code to maintain and still needs vision on custom screens. Can be added later if 1 is too slow.
3. Recorded scripts per scenario. Dropped: they can't handle free text.

## Runtime requirement

Computer use only works in the **Claude desktop app** with Computer use turned on (Settings → Computer use). It does not work in the VS Code extension. The skill's first step checks for the computer-use tools and stops with that message if they are missing.

## How a run works

1. **Plan:** turn the sentence into numbered steps, each with its expected result. Mark every step that changes data (✎). Map the tester's words to app screens using the app-knowledge file. If a screen or term isn't known (for example Instant Bill), find it on screen. If it still can't be found, ask before planning.
2. **Approve (option A):** show the step list. The tester says yes once for the whole run.
3. **Run:** check that the app header shows the Demo server, or stop. Then do each step, take a screenshot, and compare against the expected result. If the app forces an action that isn't on the approved list (for example Start Service opening by itself after a deposit), pause and ask.
4. **Report:** write the run folder (below), then give a short summary in chat.

## Output: one folder per run

`D:\Testing\UAT BILLING\runs\<YYYY-MM-DD_HHMM>_<slug>\` (location still to confirm, see below):

- `report.md`: scenario, date, app version, branch, the approved steps, and for each step Pass/Fail/Blocked with what was observed and a link to its screenshot. Ends with the overall result and a list of the test data that was created.
- `errors.md`: only when something failed. One entry per problem in the DEF format: steps, expected, actual, frequency, evidence. If it matches a known defect (DEF-01 to DEF-13), it says "DEF-xx reproduced" instead of filing a new one.
- `evidence/*.png`: screenshots, `step-NN-<what>.png`.

## Learning (v0.2, 11/12/2026)

Asked for by the tester: learn new test cases by itself and do what the tester says.

- UAT plan and run log are searched on every run, so new cases and defects need no release.
- New scenarios are saved automatically as LC-NNN in `learned.md`, outside the plugin folder because updates replace it.
- Facts need the tester's word. Otherwise a wrong one could hide a real defect.
- Learned content is never approval and can't loosen the Demo, approval, payment or masking rules.

## Plugin layout

```
billing-edc/
  .claude-plugin/plugin.json
  skills/billing-test/SKILL.md          the /billing-test command: plan → approve → run → report
  skills/billing-test/app-knowledge.md  menus (EN + Khmer), known screens and terms, DEF-01..13, test-data rules
  skills/billing-test/report-templates.md
```

The app-knowledge file is built from what the UAT project already has: the `MENUS` list in `build_cases.py`, the test plan, and the defects and observations in `UAT-Run-Log.md`. Terms confirmed by the tester:
- **Sequence** (ដុំស្រង់) = reading batch (Run Bill → Reading Batches, for example A140).
- **Instant Bill** = create an invoice directly from a customer's installation. It may not be in the app yet. If it can't be found on screen, that step is **Blocked: feature not available yet**, not Fail. The tester will add its location to app-knowledge later.

## Rules carried from the UAT plan

- Test data is created fresh and named `UAT-*`, with the made-up phone `000000000`. Demo is restored every night, so a run never depends on yesterday's records.
- Report text: no passwords, and customer and invoice numbers (7+ digits) are masked. Screenshots may still show real rows. The report says so.
- Money: Claude does not post payments itself. A step that takes a payment is handed to the tester to do, then Claude checks the result.

## Left to the builder / open items

- Install: as a local plugin, steps in the plan.
- Runs folder location (default above, change if wanted).
