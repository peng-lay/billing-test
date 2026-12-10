# Report templates

Write in plain English. Keep Khmer screen names next to the English, as the app shows them.

**Masking (all report text):** no passwords. Replace any run of 7 or more digits (customer, IN, account, invoice and receipt numbers) with `(masked)`, except numbers of records this run created, which are test data. Screenshots are not masked. Keep the screenshot note below in every report.

## report.md

```markdown
# Test run: <scenario as the tester typed it>

**Result:** Pass | Fail | Blocked  ·  Pass: N, Fail: N, Blocked: N
**Date:** DD/MM/YYYY HH:MM  ·  **App version:** <from header>  ·  **Server:** <from header>  ·  **Branch:** <from header>
**Approved by tester:** DD/MM/YYYY HH:MM

## Steps

| # | Step | Expected | Observed | Status | Evidence |
|---|---|---|---|---|---|
| 1 | <action> ✎ if it changed data | <expected> | <what happened, with timings if slow> | Pass | [step-01-<what>.png](evidence/step-01-<what>.png) |

## Errors

<"None." or one line per failure: "ERR-01: <title> (DEF-xx reproduced | new). See errors.md.">

## Test data created

- <record type> <name/number>: <what was done to it>
- <or "None.">

## Notes

- <anything the tester should know: unexpected windows, steps paused, where the app differed from app-knowledge.md>
- Screenshots are not masked and may show real customer rows. Check before sharing them.
```

## errors.md (only when a step failed)

One section per problem, in the DEF format from the UAT run log:

```markdown
# Errors: <scenario>

### ERR-01: <short title of what went wrong>

- **Run step:** <#>
- **Known defect:** DEF-xx reproduced | New
- **Severity:** High | Medium | Low (suggested)
- **Steps to reproduce:**
  1. <exact screen and action, with Khmer labels>
  2. ...
- **Expected:** <what should happen>
- **Actual:** <what happened, with the exact message text>
- **Frequency:** <e.g. 1 of 1 tries; retried once: same result>
- **Evidence:** [step-NN-<what>.png](evidence/step-NN-<what>.png)
```

Severity guide: High = wrong money, invoice or data, or data lost. Medium = a feature fails with no workaround. Low = display, wording or a workaround exists.
