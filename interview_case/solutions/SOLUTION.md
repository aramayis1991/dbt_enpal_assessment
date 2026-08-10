# Interviewer notes

Keep this folder out of the copy you hand over. `models/` is the only model path
in `dbt_project.yml`, so nothing in here is parsed until you copy it across.

## Verifying the reference solution

The solutions replace `int_wilken__sat_mn_55043.sql` (task 1 edits it), so back
that file up first.

PowerShell, from `interview_case`:

```powershell
Copy-Item models\intermediate\int_wilken__sat_mn_55043.sql "$env:TEMP\sat_43_candidate.sql"
Copy-Item solutions\models\int_wilken__sat_mn_55043.sql       models\intermediate\ -Force
Copy-Item solutions\models\int_wilken__hlp_zaehlwerk.sql      models\intermediate\
Copy-Item solutions\models\int_wilken__sat_hlp_master_melo.sql models\intermediate\
Copy-Item solutions\models\int_wilken__sat_hlp_malo_direction.sql models\intermediate\
Copy-Item solutions\models\_solution__models.yml             models\intermediate\
New-Item -ItemType Directory -Force -Path models\marts | Out-Null
Copy-Item solutions\models\mrt_wilken__new_malo_on_melo.sql  models\marts\
dbt build --profiles-dir .
```

That run is green: 13 models, 29 tests, no warnings. Restore afterwards by
copying `$env:TEMP\sat_43_candidate.sql` back over
`models\intermediate\int_wilken__sat_mn_55043.sql` and deleting the other five
copies.

## The data

14 processes. Two are noise: `utlv_id = 1007` is message type 55001, and one row
has `utlv_id = 'n/a'`. Both are filtered before the satellites, which leaves
**6 rows in `int_wilken__sat_mn_55043`** (1001-1006) and **6 rows in
`int_wilken__sat_mn_55173`** (2001-2006).

Codes are readable on purpose: MeLo *n* is `DE` + 31 digits ending in *n*, MaLo
*n* is `5` + 10 digits ending in *n*. Below they are written as `M1` and `A1`.

The order inside the lists is not deterministic, so do not read anything into it
(`[M5, M6]` and `[M6, M5]` are the same result). That is also why a tie-break in
task 2a has to sort rather than take the first element.

### 55043 processes

| utlv_id | type | melo_list | malo_list | notes |
| --- | --- | --- | --- | --- |
| 1001 | 55043 | M1 | A1 | M1 arrives twice in the raw metering points |
| 1002 | **11043** | M2, M3 | A2, A21 | both MeLos flagged master; A21 only exists in malodaten and has no direction |
| 1003 | 55043 | M4 | A3, A4 | no master flag at all; metering point type is NULL; A4 is feed-in |
| 1004 | 55043 | M5, M6 | A5 | M5 was typed into the MaLo field of malodaten; no registers |
| 1005 | 55043 | M1 | A1, A6 | second process on M1, adds A6 |
| 1006 | 55043 | (empty) | (empty) | no metering points, no malodaten, but it does have a register |

### 55173 processes

| utlv_id | type | melo_list | malo_list | expected verdict |
| --- | --- | --- | --- | --- |
| 2001 | 55173 | M1 | A1, A7 | **A7 is new on M1** |
| 2002 | **11173** | M2 | A2 | nothing new |
| 2003 | 55173 | M4 | A3, A8 | **A8 is new on M4** |
| 2004 | 55173 | M9 | A9 | M9 has no 55043 at all — judgement call |
| 2005 | 55173 | M5, M6 | A5 | nothing new |
| 2006 | 55173 | M1 | A6 | nothing new, *but only if you compare against every 55043 for M1* |

## Expected results

### Task 1

Still 6 rows, `utlv_id` still unique. Register information present for 1001,
1002, 1003, 1005, 1006 and NULL for 1004. Process 1003 must end up with **two**
distinct registers (`1-1:1.8.0`, `1-1:2.8.0`) although the raw table has three
rows for it.

The reference solution is `int_wilken__hlp_zaehlwerk` plus a `left join` in the
satellite.

### Task 2a — master MeLo

| utlv_id | melo | how |
| --- | --- | --- |
| 1001 | M1 | master flag |
| 1002 | M2 or M3 | two masters, any deterministic tie-break is fine |
| 1003 | M4 | no flag, but only one MeLo in the process |
| 1004 | M5 | master flag (M6 is flagged 0) |
| 1005 | M1 | master flag |
| 1006 | NULL | no MeLo reported |

The point of the task is that they notice the flag is not unique and expose *how*
the value was derived instead of quietly picking one.

### Task 2b — MaLo per direction

| utlv_id | entnahme (Z07) | einspeisung (Z06) | unclassified |
| --- | --- | --- | --- |
| 1001 | A1 | – | – |
| 1002 | A2 | – | A21 |
| 1003 | A3 | A4 | – |
| 1004 | A5 | – | – |
| 1005 | A1 | A6 | – |
| 1006 | – | – | – |

A5 is the interesting one: the malodaten row that carries M5 in the MaLo field
must not turn up as a MaLo.

### Task 3 — new MaLos

Exactly two rows:

| utlv_id | melo | new_malo |
| --- | --- | --- |
| 2001 | M1 | A7 |
| 2003 | M4 | A8 |

Excluding 2004 (M9) is the reference behaviour, because without a 55043 for that
MeLo there is no baseline to call anything new. Including it with an explicit flag
is an equally good answer as long as they say why. Silently including it as "new"
without noticing is not.

## What each trap tells you

| Trap | Where | Reveals |
| --- | --- | --- |
| Register table has several rows per process | Task 1 | whether grain is understood at all — a plain join turns 6 rows into 9 |
| Process 1004 has no registers | Task 1 | inner vs left join |
| Duplicate register rows on 1003 | Task 1 | deduplicating before aggregating |
| Two MeLos flagged master on 1002 | Task 2a | reading the data before trusting a flag |
| No master flag on 1003 | Task 2a | designing a fallback instead of returning NULL |
| Process 1006 has no children | Task 2a/2b | empty list vs NULL |
| A21 has no direction | Task 2b | not dropping rows that do not fit the two known cases |
| M5 sits in the MaLo field on 1004 | Task 2b | noticing that the staging filter left a struct with a NULL reference |
| A6 is known from 1005, not 1001 | Task 3 | comparing against every 55043 for the MeLo, not the nearest one |
| M9 has no 55043 | Task 3 | recognising an undefined case and making a call |
| Both `melo_list` and `malo_list` are lists | Task 3 | unnesting both in one `select` zips them instead of pairing them |
| 11043 / 11173 | throughout | it is pre-solved in the satellites, but ask about it — do they know why `11043` is in the filter? |

## Follow-up questions

Good for the walkthrough, and they work even if a task is unfinished:

- Your satellite is one row per process. What would you change if we needed one
  row per process *and* validity period?
- Task 3 compares against every 55043 regardless of date. When would that be
  wrong, and what would you need to fix it?
- We add a message type that reports MaLos in a third table. Where does that
  land, and what breaks?
- Which of your models would you snapshot, and why?
- The `hlp_` models return arrays. What is that costing us, and when would you
  rather have a long table?
