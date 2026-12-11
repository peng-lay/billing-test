# billing-edc

Tests the Billing-DEMO desktop app (EDC, process `Oone`) one scenario at a time. You type what to test, Claude plans the steps, you approve once, Claude drives the app and writes a report.

```
/billing-test Run Bill Sequence A101
/billing-test Create customer and run Instant Bill 2 times
```

It also learns:

```
/billing-test X-06                          run a case from the UAT plan
/billing-test LC-001                        run a case it learned before
/billing-test cases                         list the cases it knows
/billing-test learn Instant Bill is under Customers > Installation
/billing-test forget LC-001
```

- **New scenarios** are saved by themselves after a run as LC-001, LC-002, ... Running one again still asks for approval.
- **New UAT cases and defects** in `D:\Testing\UAT BILLING` are read on every run, so there is nothing to update.
- **Facts** are saved when you say "learn", or when you confirm one after a run. It never decides by itself that a failure is normal.
- It's all in `learned.md`, beside the `runs` folder. It stays on that PC; to share something with the team, add it to `app-knowledge.md` and push.

## Needs

- **The Claude desktop app, Code tab, local session.** Not Chat or Cowork: those only see the organization's plugin list, so `/billing-test` shows "isn't installed". Not the VS Code extension either: there, it stops with a message.
- **Computer use on** in the Code tab (Windows; Team/Enterprise: an Owner turns it on in Organization settings → Capabilities; desktop app v18.33141.0 or later).
- The Billing app open and signed in on the **Demo** server. Data-changing steps stop if the server isn't Demo.
- Keep the screen awake: the 7-minute screensaver stops a run.

## Install (team)

In Claude Code:
```
/plugin marketplace add <git URL of this repo>
/plugin install billing-edc@billing-edc-tools
```
Get updates with `claude plugin marketplace update billing-edc-tools`, then `claude plugin update billing-edc@billing-edc-tools`, and restart Claude. Whoever pushes a change must raise `version` in `plugin.json`, or nobody receives it. A private repo needs your own git access (sign in to git on your PC first).

For a one-off session from a local copy: `claude --plugin-dir "<repo>\billing-edc"`.

Screenshots copy the screen area of the Billing window, so Billing must be in front when one is taken. The skill does this, but it hasn't been tested yet with Billing behind another window.

## What a run makes

`D:\Testing\UAT BILLING\runs\<date>_<time>_<scenario>\` if that folder exists on your PC, otherwise in `%USERPROFILE%\billing-test\runs\`:
- `report.md`: each step, expected vs observed, Pass/Fail/Blocked, screenshots, test data created
- `errors.md`: only when something failed, in the DEF format, marked "DEF-xx reproduced" if it's a known defect
- `evidence\step-NN-*.png`

## Rules

- One approval per run. ✎ marks steps that change data, 💰 steps you do yourself (payments).
- Test data is named `UAT-*`. Demo is restored nightly.
- Customer and invoice numbers are masked in report text, not in screenshots.

## Updating

For the whole team: edit `skills/billing-test/app-knowledge.md`, raise the version and push. Just for you: `/billing-test learn ...`. **Instant Bill** steps are Blocked until it's told where that is.

## First-run checklist (in the desktop app)

1. `/billing-test Open Sequence A101 and check its details`: view only, no ✎ steps. Check that the report folder and screenshots appear.
2. `/billing-test test billing`: it should ask what to check, not guess.
3. Then a ✎ scenario on test data.
