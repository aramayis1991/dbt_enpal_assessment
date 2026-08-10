# Analytics Engineering Live Case

A small dbt project on top of German energy market messages. It runs locally on
DuckDB, no database or credentials needed.

You will get the assignment (`TASKS.md`) at the start of the session, together
with a short walkthrough of the domain. Nothing to prepare beyond the setup
below.

## Setup — please do this before the session

```bash
pip install -r requirements.txt
dbt deps
dbt seed --profiles-dir .
```

`dbt seed` loads the five CSV extracts into `metrify_case.duckdb`. If it finishes
with `PASS=5`, your environment is ready and there is nothing else to do.

Please **do not run `dbt build` yet** — we will start there together on the call.

Handy commands for the session itself:

```bash
dbt build --profiles-dir .                                   # seeds, models and tests
dbt build --profiles-dir . --select int_wilken__sat_mn_55043 # one model plus its tests
dbt show  --profiles-dir . --select int_wilken__sat_mn_55043 # peek at the result
```

You can also query the warehouse file directly with any DuckDB client:

```bash
python -c "import duckdb; print(duckdb.connect('metrify_case.duckdb').sql('select * from int_wilken__sat_mn_55043').df())"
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
| **Pruefidentifikator** (`utlv_type`) | The message type. `55043` is the one we care about. `11xxx` and `55xxx` are the same type, so `11043` must be treated exactly like `55043`. |

The data is small (8 processes) and deliberately messy in the same ways the real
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
    int_wilken__sat_mn_*   the satellite, one row per utlv_id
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

The satellite stores lists, which you may not use every day:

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

You are not expected to know these by heart. Ask, or copy from this list.

## What we are looking at

Correctness first, then the things that make a model survive contact with real
data: does the grain hold, are duplicates and NULLs handled on purpose, is the
SQL readable, are your assumptions written down, and did you add tests that would
catch the mistake you just avoided.

Think out loud. We are more interested in how you reason about the data than in
how much of it you finish.
