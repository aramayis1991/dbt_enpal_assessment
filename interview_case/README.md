# Analytics Engineering Case Study

A small dbt project on top of German energy market messages. It runs locally on
DuckDB, no database or credentials needed.

Your assignment is in [TASKS.md](TASKS.md). Read this file first for the domain
and the setup.

## Setup

```bash
pip install "dbt-duckdb>=1.10"
cd interview_case
dbt deps
dbt build --profiles-dir .
```

`dbt build` runs the seeds, the models and the tests. Everything should be green
before you start. The warehouse is a single file, `metrify_case.duckdb`, that you
can query with any DuckDB client:

```bash
python -c "import duckdb; print(duckdb.connect('metrify_case.duckdb').sql('select * from int_wilken__sat_mn_55043'))"
```

Handy commands while working:

```bash
dbt build --profiles-dir . --select int_wilken__sat_mn_55043      # one model + its tests
dbt build --profiles-dir . --select +int_wilken__sat_mn_55043     # and everything it depends on
dbt show  --profiles-dir . --select int_wilken__sat_mn_55043      # peek at the result
```

## The domain in five minutes

We receive **UTILMD** messages from market partners. They carry master data
about metering points and are the reason this project exists.

| Term | What it is |
| --- | --- |
| **Nachricht** (`utl_id`) | One message. Holds sender, recipient, timestamps. |
| **Vorgang** (`utlv_id`) | One process inside a message. **This is the grain of the satellites.** |
| **MeLo** (Messlokation) | Where energy is physically measured. 33 characters, starts with `DE`. |
| **MaLo** (Marktlokation) | Where energy is commercially booked. Exactly 11 digits. |
| **Zaehlpunkt** | A metering point reported by a process. Both MeLos and MaLos arrive in this one table. |
| **Zaehlwerk** | A register (OBIS code) of a physical meter. |
| **Pruefidentifikator** (`utlv_type`) | The message type. `55043` and `55173` are the two we care about. `11xxx` and `55xxx` are the same type, so `11043` must be treated exactly like `55043`. |

A MeLo can be connected to several MaLos, and that connection changes over time.
Detecting those changes is what the last task is about.

The data is small (14 processes) and deliberately messy in the same ways the real
export is: duplicate rows, unreliable type columns, German date strings, MeLos
that were typed into a MaLo field, and processes with no children at all.

## Layout

```
seeds/       raw CSV extracts, everything is text
macros/      four small helpers
models/
  staging/       one model per raw table: rename, cast, label
  intermediate/
    int_wilken__hlp_*      collapse a 1:N relation into one row per utlv_id
    int_wilken__sat_mn_*   the satellites, one row per utlv_id
  marts/         empty, for anything you want to expose to a consumer
```

The rule that holds the whole thing together: **a satellite is one row per
`utlv_id`**. Anything with several rows per process is aggregated into an array
or an array of structs in a `hlp_` model *before* it gets joined.

`int_wilken__hlp_malodaten` shows the pattern:

```sql
select
    utlv_id
    , array_agg(struct_pack(utmad_refmalo := utmad_refmalo, ...)) as malo_information
from ...
group by 1
```

## Working with lists in DuckDB

The satellites store lists, which you may not use every day:

```sql
len(my_list)                                  -- number of elements
my_list[1]                                    -- first element, 1-based
list_distinct(my_list)                        -- deduplicate, also drops NULLs
list_sort(my_list)
list_filter(my_list, x -> x is not null)
list_transform(structs, x -> x.some_field)    -- pull one field out of a struct list
unnest(my_list)                               -- one row per element
array_agg(col) filter (where col is not null) -- build a list
```

Note that `unnest()` on two list columns in the same `select` walks them in
parallel rather than producing every combination.

## What we are looking at

Correctness first, then the things that make a model survive contact with real
data: does the grain hold, are duplicates and NULLs handled on purpose, is the
SQL readable, are your assumptions written down, and did you add tests that would
catch the mistake you just avoided.
