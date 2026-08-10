# Tasks

Three tasks, building on each other. Budget roughly 2 to 3 hours. Getting one and
two right and thought through beats rushing all three.

Ground rules for all of them:

- Add new models, do not rewrite the staging layer. New helper models belong in
  `models/intermediate/`, a reporting model in `models/marts/`.
- Put your reasoning in the model as a comment when a decision was not obvious.
  We care as much about *why* as about the SQL.
- Add tests for the guarantees you claim.
- `dbt build --profiles-dir .` must be green when you hand over.

---

## Task 1 — Attach meter registers to the 55043 satellite

`stg_wilken__utlvzaehlwerk` holds the registers (OBIS codes) of the physical
meters that a process reports. Nothing reads it yet.

Make the register information available on `int_wilken__sat_mn_55043`: for a given
process we want to see which meter and which registers it reported, without
leaving the model to query another table.

**Constraints**

- The grain must not change. `int_wilken__sat_mn_55043` has 6 rows and one row per
  `utlv_id` before your change, and must still have that afterwards.
- Processes that report no registers must not disappear.
- The register table contains duplicate rows. Do not let them through.

**Done when** `dbt build` is green including the existing `unique` and `not_null`
tests on `utlv_id`, and the row count is unchanged.

---

## Task 2 — Two helper models that pin down one value each

Both of these read from `int_wilken__sat_mn_55043` and both are one row per
`utlv_id`. A satellite tells you *everything* a process reported; these models
answer *which one value counts*, so that downstream consumers do not have to
repeat the logic.

### 2a — `int_wilken__sat_hlp_master_melo`

Identify the single MeLo that a 55043 process is about.

A process can report several MeLos. `stg_wilken__utlvzaehlpunkt` has a master flag
that is supposed to single one out, and it reaches the satellite as
`agg_utzp_master_melo`. The flag is not dependable: some processes flag more than
one MeLo, some flag none, and some report no metering points at all.

Produce the MeLo per process plus a column that says how you arrived at it, so a
consumer can tell a certain answer from a guess. Your rules are your decision —
state them and make them deterministic.

### 2b — `int_wilken__sat_hlp_malo_direction`

Identify the MaLo per delivery direction.

Every MaLo of a process has a delivery direction in `malo_information`:
`Z07` / `entnahme` is consumption, `Z06` / `einspeisung` is feed-in. A process can
report a MaLo for each direction, and some MaLos have no direction at all.

Produce the consumption MaLo and the feed-in MaLo per process. Handle the cases
where a direction has no MaLo, more than one, or where the direction is missing —
without silently dropping anything.

**Done when** both models are one row per `utlv_id` (tested), and someone reading
them can tell what happens in the awkward cases.

---

## Task 3 — Find MaLos that a 55173 introduces for a known MeLo

The relationship between a MeLo and its MaLos changes over time, and we want to
notice when it does.

Build a model that reports, for each 55173 process, every MaLo it carries that no
55043 process ever reported for the same MeLo. In other words: which MaLos are new
on a MeLo we already know?

**Things to get right**

- `melo_list` and `malo_list` are lists. A process can carry several of each.
- "Already known" means known from **any** 55043 for that MeLo, not from one
  particular message. There is a 55173 in the data that looks like a new MaLo if
  you only compare against a single 55043.
- Some 55173 processes report a MeLo that no 55043 ever mentioned. Decide what
  should happen with those and say why in the model.
- State the grain of your output and test it.

**Done when** the model returns exactly the genuinely new MaLo per MeLo, with
enough context (which process, which message, which date) that someone could act
on a row.
