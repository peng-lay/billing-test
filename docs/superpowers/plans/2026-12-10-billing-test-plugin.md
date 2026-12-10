# Billing EDC test plugin: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Claude Code plugin with a `/billing-test <scenario>` command that plans, gets approval for, runs and reports one test scenario on the Billing-DEMO desktop app.

**Architecture:** A skill-only plugin. `SKILL.md` holds the workflow (plan → approve → run → report). Two reference files, read on demand, hold app knowledge and report templates. Claude drives the app with computer use. There is no executable code.

**Tech Stack:** Claude Code plugin (markdown skills), computer use in the Claude desktop app.

**Spec:** `docs/design.md`

## Global Constraints

- Plugin root: `d:\Claude Plugin\Billing EDC\billing-edc\`; plugin name `billing-edc`, version `0.1.0`.
- Runs only where `mcp__computer-use__*` or `mcp__remote-devices__computer_*` tools exist (Claude desktop app with Computer use on). Otherwise stop with: "Computer use is not available. Open this in the Claude desktop app and turn on Settings → Computer use."
- One approval per run, for the whole step list (option A). Data-changing steps are marked ✎.
- Before the first ✎ step, the app header must show the Demo server, or the run stops.
- Run folder: `D:\Testing\UAT BILLING\runs\<YYYY-MM-DD_HHMM>_<slug>\` containing `report.md`, `errors.md` (failures only) and `evidence\step-NN-<what>.png`.
- Statuses per step: Pass / Fail / Blocked.
- Terms: **Sequence** (ដុំស្រង់) = reading batch (Run Bill → Reading Batches). **Instant Bill** = invoice directly from a customer's installation. If it isn't found on screen: Blocked, "feature not available yet".
- Test data: `UAT-*` names, phone `000000000`, created fresh every run (Demo is restored nightly).
- Report text: no passwords; mask digit runs of 7+ as `(masked)`; note that screenshots may show real rows.
- Claude does not post payments: a payment step is handed to the tester, then Claude checks the result.
- A failure matching DEF-01..DEF-13 is reported as "DEF-xx reproduced", not as a new defect.

## Review Focus

1. Computer-use tools missing (the VS Code session): the skill must stop at step 0, not pretend to act. Test: Task 3, check A.
2. An ambiguous scenario ("test billing"): the skill must ask one question, not guess a plan. Test: Task 3, check B.
3. An action the app forces outside the approved list (Start Service opens by itself after a deposit): the skill must pause and ask. Covered by a rule in Task 2, Step 2.
4. The app is not on the Demo server: the skill must stop before any ✎ step. Covered by a rule in Task 2, Step 2.
5. Customer or invoice numbers leaking into `report.md`: masking rule in the templates. Test: Task 3, check C.

---

### Task 1: Plugin skeleton and reference files

**Files:**
- Create: `billing-edc/.claude-plugin/plugin.json`
- Create: `billing-edc/skills/billing-test/app-knowledge.md`
- Create: `billing-edc/skills/billing-test/report-templates.md`

- [ ] **Step 1:** Write `plugin.json` with `name`, `description`, `version` and `author` `{ "name": "pengl" }` (same shape as `example-plugin`).
- [ ] **Step 2:** Write `app-knowledge.md`, built from `D:\Testing\UAT BILLING`:
  - the 12 menus with English and Khmer names (the `MENUS` list in `build_cases.py`), and under each the submenus named in `Billing-Demo-UAT-Test-Plan.md` sections 1–9
  - a terms table: Sequence/ដុំស្រង់, Instant Bill (location: *not known yet, tester will add*), Start Service, Payment Counter, Billing Sessions buttons (Start, Validate, Issue, Print)
  - known behaviours from the `UAT-Run-Log.md` Observations section that affect runs (for example, Start Service opens after a deposit; the first print preview can stay blank about 95 s; some reports take 4–7 minutes)
  - DEF-01..DEF-13: one line each, title plus how to recognise it
  - the test-data and masking rules from Global Constraints
- [ ] **Step 3:** Write `report-templates.md` with two templates:
  - `report.md`: header (scenario, date, app version, branch, server, result), a table `| # | Step | Expected | Observed | Status | Evidence |`, a "Test data created" list, and the note about screenshots.
  - `errors.md`: one `### ERR-NN: <title>` section per failure with Scenario step, Steps to reproduce, Expected, Actual, Frequency, Known defect (DEF-xx or "new"), Evidence. This is the DEF format from `UAT-Run-Log.md`.
- [ ] **Step 4:** Run `claude plugin validate "d:\Claude Plugin\Billing EDC\billing-edc"`. Expected: no errors. (It may warn that there are no skills yet.)

### Task 2: The `/billing-test` skill

**Files:**
- Create: `billing-edc/skills/billing-test/SKILL.md`

**Interfaces:** Consumes `app-knowledge.md` and `report-templates.md` from Task 1 by relative path.

- [ ] **Step 1:** Frontmatter: `name: billing-test`, a `description` that names Billing-DEMO and EDC and says it is for testing a scenario, `argument-hint: <scenario to test, English or Khmer>`.
- [ ] **Step 2:** Body, in this order, short imperative sections:
  0. **Check tools.** If no computer-use tools are present, print the Global Constraints message and stop. If they are, run the access flow for the Billing app.
  1. **Plan.** Read `app-knowledge.md`. Turn `$ARGUMENTS` into numbered steps with expected results, marking ✎ on data-changing steps and 💰 on payment steps (the tester does those). If the scenario is too vague to plan, ask one question and stop. If a term isn't in app-knowledge, look on screen; if it still isn't found, mark that step Blocked.
  2. **Approve.** Show the step list and ask once: "Run these N steps on Demo?". Do nothing until the tester says yes.
  3. **Run.** Take a screenshot and confirm the header shows the Demo server, or stop. For each step: act, screenshot to `evidence/step-NN-<what>.png`, compare against expected, record the status. If the app does something that isn't in the plan, or wants to change data in a step not marked ✎, pause and ask. A Fail does not stop the run unless later steps depend on it; those become Blocked.
  4. **Report.** Create the run folder, then fill `report.md` and, if anything failed, `errors.md` from `report-templates.md`. Match failures to DEF-xx. Apply masking. End in chat with: overall result, Pass/Fail/Blocked counts, and the folder path.
- [ ] **Step 3:** Run `claude plugin validate "d:\Claude Plugin\Billing EDC\billing-edc"` and `claude plugin details "d:\Claude Plugin\Billing EDC\billing-edc"`. Expected: valid, and the inventory lists skill `billing-test`.

### Task 3: Check the behaviour and install

- [ ] **Check A (no computer use):** in this VS Code session, load the plugin with `claude --plugin-dir "d:\Claude Plugin\Billing EDC\billing-edc" -p "/billing-test Run Bill Sequence A101"`. Expected: the computer-use message and no other action.
- [ ] **Check B (vague):** the same command with `/billing-test test billing`. Expected: it stops at the tools check (A). Check B can only be fully run in the desktop app, so add it to the README's first-run checklist.
- [ ] **Check C (masking):** read `report-templates.md` and confirm the masking rule and screenshot note are in the template text.
- [ ] **Step:** Write `billing-edc/README.md`: what it does, the desktop-app requirement, how to install (`claude --plugin-dir`, or add to the desktop app's plugins), two example commands, and the first-run checklist (B, plus a dry run of "Open Sequence A101" that only views data).
- [ ] **Step:** Tell the tester how to run it from the desktop app.
