# Tasks

Two tasks, roughly 40 minutes in total. We would rather see task one finished and
reasoned through than both of them rushed.

Ground rules:

- Talk us through what you are doing. Ask about the domain whenever something is
  unclear — that is not a deduction.
- New helper models belong in `models/intermediate/`.
- Put your reasoning in the model as a comment when a decision was not obvious.
  We care as much about *why* as about the SQL.
- `dbt build --profiles-dir .` should be green when you are done.

---

## Task 1 — Fix the open pull request (~15 min)

A colleague opened a pull request called *"expose meter registers on the 55043
satellite"*. They wanted `int_wilken__sat_mn_55043` to carry the meter and the
OBIS registers that a process reported, so that consumers do not have to query
`stg_wilken__utlvzaehlwerk` themselves.

The intent is right and we do want that information on the satellite. But the
build is red since their commit.

Start by running:

```bash
dbt build --profiles-dir .
```

Work out what went wrong, then fix it so the register information is genuinely
available on the satellite.

**Constraints**

- `int_wilken__sat_mn_55043` is one row per `utlv_id`. That must hold before and
  after your change.
- No process may disappear from the satellite.
- Sanity-check what you produce against the raw table. Green tests are necessary,
  not sufficient.

---

## Task 2 — `int_wilken__sat_hlp_master_melo` (~20 min)

The satellite tells you *everything* a process reported. This model answers
*which one MeLo counts*, so that downstream consumers do not have to repeat the
logic.

Build `int_wilken__sat_hlp_master_melo` in `models/intermediate/`, reading from
`int_wilken__sat_mn_55043`, at one row per `utlv_id`.

A process can report several MeLos. `stg_wilken__utlvzaehlpunkt` has a master
flag that is supposed to single one out, and it reaches the satellite as
`agg_utzp_master_melo`. **The flag is not dependable.** Look at the data before
you trust it.

Produce the MeLo per process plus a column that says *how* you arrived at it, so
a consumer can tell a certain answer from a guess. The rules are your decision —
state them, and make them deterministic.

**Done when**

- The model is one row per `utlv_id`, with a `unique` and a `not_null` test on it.
- The column describing how the MeLo was derived has an `accepted_values` test
  listing the outcomes you defined.
- Someone reading the model can tell what happens in the awkward cases.
