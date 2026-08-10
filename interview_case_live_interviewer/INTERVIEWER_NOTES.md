# Live case — interviewer notes

40-minute pair-programming session. **Keep this folder away from the candidate.**
Hand over `interview_case_live/` only, and hand over `TASKS.md` at the start of
the call rather than with the setup mail.

## Before the call

Send the candidate `interview_case_live/` **without `TASKS.md`** 24 hours ahead,
and ask them to confirm that `dbt seed --profiles-dir .` finishes with `PASS=5`.
The README tells them not to run `dbt build` — that is deliberate, because task 1
opens with a red build and we do not want them debugging it alone the night
before.

Setup takes about two minutes. Do not spend session time on it. If their
environment is broken at minute zero, share your screen and let them drive
verbally.

## Running order

| Minutes | What |
| --- | --- |
| 0-5 | Domain intro: Nachricht / Vorgang / MeLo / MaLo / Zaehlwerk. Walk the DAG on screen and point at `int_wilken__hlp_malodaten` as the house pattern. |
| 5-20 | Task 1 |
| 20-38 | Task 2 |
| 38-40 | Wrap, tell them what happens next |

If task 1 runs long, cut task 2 down to a verbal design question rather than
letting both go half-finished. A candidate who nails task 1 and talks well about
task 2 is a stronger signal than one who half-does both.

## The data

8 processes. Two are noise: `utlv_id = 1007` is message type 55001, and one row
has `utlv_id = 'n/a'`. Both are filtered before the satellite, which leaves
**6 rows in `int_wilken__sat_mn_55043`** (1001-1006).

Codes are readable on purpose: MeLo *n* is `DE` + 31 digits ending in *n*, MaLo
*n* is `5` + 10 digits ending in *n*. Below they are written as `M1` and `A1`.

List order is not deterministic, so `[M5, M6]` and `[M6, M5]` are the same
result. That is why the tie-break in task 2 has to sort rather than take the
first element.

| utlv_id | type | melo_list | registers | notes |
| --- | --- | --- | --- | --- |
| 1001 | 55043 | M1 | 2 | M1 arrives twice in the raw metering points |
| 1002 | **11043** | M2, M3 | 1 | both MeLos flagged master |
| 1003 | 55043 | M4 | 3 rows, 2 distinct | no master flag at all; metering point type is NULL |
| 1004 | 55043 | M5, M6 | **none** | M6 is flagged master = 0 |
| 1005 | 55043 | M1 | 2 | |
| 1006 | 55043 | (empty) | 1 | no metering points and no malodaten, but it does have a register |

## Task 1 — what is planted and what it reveals

The shipped `int_wilken__sat_mn_55043` joins `stg_wilken__utlvzaehlwerk`
directly. Three defects in one commit:

| Defect | Effect | Reveals |
| --- | --- | --- |
| Register table has several rows per process | 6 rows become 9 | whether grain is understood at all |
| The join is `inner` | `1004` disappears silently | inner vs left join instinct |
| Raw duplicate register row on `1003` | `1003` carries `1-1:1.8.0` twice | deduplicating before aggregating |

Only the first one is caught by a test (`unique` on `utlv_id`, "Got 3 results").
**The other two are invisible to the test suite.** That is the whole point of the
task, and it is why `TASKS.md` says green tests are necessary but not sufficient.

Watch for the cheap fix: `qualify row_number() over (partition by utlv_id) = 1`
or a `select distinct` on the satellite turns the build green while still losing
`1004` and still throwing away all but one register. If they do that and move on,
that is your strongest negative signal of the session. Ask "how many processes
were in the satellite before your change, and how many now?" and see if they
check.

### Expected end state

Still 6 rows, `utlv_id` still unique, register information present for 1001,
1002, 1003, 1005, 1006 and NULL for 1004. Process 1003 must end up with **two**
distinct registers (`1-1:1.8.0`, `1-1:2.8.0`) although the raw table has three
rows for it.

Reference: `int_wilken__hlp_zaehlwerk` plus a `left join` in the satellite. A
candidate who inlines the aggregation as a CTE instead of creating a `hlp_` model
is fine — ask them when they would promote it to its own model.

## Task 2 — expected behaviour

| utlv_id | melo | how |
| --- | --- | --- |
| 1001 | M1 | master flag |
| 1002 | M2 or M3 | two masters, any deterministic tie-break is fine |
| 1003 | M4 | no flag, but only one MeLo in the process |
| 1004 | M5 | master flag (M6 is flagged 0) |
| 1005 | M1 | master flag |
| 1006 | NULL | no MeLo reported |

The point is that they notice the flag is not unique and expose *how* the value
was derived instead of quietly picking one. The exact rule set does not matter.

Good signs: they look at the data before writing logic; they distinguish "no MeLo
at all" from "could not decide"; the tie-break is sorted rather than positional;
they can say what a consumer should do with each resolution value.

Weak signs: `max(melo)` with no comment; returning NULL for 1003 because the flag
was missing, without noticing there is only one candidate; an `accepted_values`
test that does not actually match the values the model can emit.

## Follow-up questions

Use these to recover signal when a task is unfinished, or to fill time if they
finish early.

- Your satellite is one row per process. What would you change if we needed one
  row per process *and* validity period?
- We want to flag MaLos arriving on a later message that no earlier message ever
  reported for the same MeLo. How would you build that, and what would you be
  careful about? *(This is the cut task 3. The answer you are listening for is
  "compare against every prior message for that MeLo, not just the most recent
  one", and "decide explicitly what to do with a MeLo that has no history".)*
- The `hlp_` models return arrays. What is that costing us, and when would you
  rather have a long table?
- Which of these models would you snapshot, and why?
- `11043` is in the satellite filter next to `55043`. Why?

## Verifying the reference solution

From a scratch copy of `interview_case_live`, copy the four files in
`models/` here into `models/intermediate/` and run
`dbt build --profiles-dir .`. That run is green: 5 seeds, 10 models and 23
tests, no warnings. Verified on dbt-core 1.12 with dbt-duckdb 1.10.1.

For reference, the state the candidate starts from is 5 seeds, 8 models and 18
tests, with exactly one failure: `unique_int_wilken__sat_mn_55043_utlv_id`,
"Got 3 results, configured to fail if != 0".
