# Issues to open in your fork (one per improvement)
Open them in your fork of `Data_Warehouse_IJCOPI` (Issues → New issue) **before** the commit that implements them, then link them in the README (Partial 2 and the Partial 3 table). Mention the issue in the commit message (`Closes #N`).

## M1 · Add domain constraints to the warehouse
**Limitation.** The warehouse accepts impossible values: negative consumption, month 13, bimester 9.
**Proposed change.** `CHECK` constraints on `fact_consumo_agua` (consumption columns ≥ 0) and `dim_tiempo` (month 1–12, bimester 1–6 and consistent with the month).
**How it will be verified.** Insert a fact with consumption −999 and a date with month 13. Before: both accepted. After: both rejected; the 70,886 existing facts are unchanged.

## M2 · Single-grain view for neighborhood-level analysis
**Limitation.** 70,886 fact rows but only 10,641 distinct (date, neighborhood, index) combinations, so counting rows does not count neighborhoods and a `UNIQUE` constraint on the grain fails.
**Proposed change.** View `v_consumo_colonia_bimestre` with one row per (date, neighborhood, index), summing the totals (averages are not summed).
**How it will be verified.** Compare `COUNT(*)` and `SUM(consumo_total)` on the table and on the view: rows 70,886 → 10,641; the total must be identical (120,357,145.33).

## M3 · Read-only role for consumers of the warehouse
**Limitation.** Anyone querying the warehouse uses a role that can also delete or modify facts.
**Proposed change.** Role `dw_lectura` with `SELECT` only.
**How it will be verified.** Before: the owner can `DELETE`. After: as `dw_lectura`, `SELECT` works and `DELETE`, `UPDATE`, `INSERT` fail with `permission denied`.
