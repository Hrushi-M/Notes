---
tags:
  - python
  - numpy
  - pandas
  - data-science
  - course/iisdt-python-ds
aliases:
  - NumPy and Pandas
  - IISDT Data Science Module 2
source: "IISDT - Certificate in Python with Data Science and Machine Learning, Module 2"
module: 2
created: 2026-12-11
---

# Data Manipulation with NumPy and Pandas

NumPy arrays (shapes, broadcasting, vectorized maths) and pandas tables (Series, DataFrame), then the everyday cleaning and reshaping work: missing values, duplicates, group-by, pivot tables, merge, join and concat. Includes the pandas 3.0 changes (January 2026) that the course predates.

**Previous:** [[Introduction to Python for Data Science]] · **Next:** [[Data Visualization with Matplotlib and Seaborn]]

> [!abstract] At a glance
> - **NumPy** `ndarray`: one type, fixed size, fast maths on whole arrays. **Broadcasting** lets arrays of different shapes combine.
> - **pandas** `Series` (one labelled column) and `DataFrame` (a table of them).
> - Cleaning: `isna` → `dropna`/`fillna`, `drop_duplicates`. Analysis: **group-by** (split → apply → combine), `pivot_table`.
> - Combine tables: **`merge`** (on columns, like SQL joins), **`join`** (on the index), **`pd.concat`** (stack them).
> - pandas 3.0 changed the rules: `df.append()` is gone, `inplace=True` on a column and chained assignment silently do nothing, and text columns get the new `str` type.

```mermaid
flowchart LR
  R[Raw CSV]:::key --> L[Load: pd.read_csv]
  L --> I[Inspect: shape, dtypes, isna]
  I --> C[Clean: duplicates, missing, types]:::warn
  C --> E[Enrich: merge, new columns]
  E --> A[Analyse: groupby, pivot_table]
  A --> O[Output: chart, report, model input]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!example] Running example: CanteenGo's sales data (made up)
> Two days of orders as a NumPy array, then an orders table with a duplicated order and missing ratings, cleaned and analysed in pandas. All outputs below come from one tested script (pandas 3.1.2, NumPy 2.5.5).

---

## NumPy

> [!note] Standard definitions ([NumPy: What is NumPy?](https://numpy.org/doc/stable/user/whatisnumpy.html), [Broadcasting](https://numpy.org/doc/stable/user/basics.broadcasting.html))
> - "NumPy is the fundamental package for scientific computing in Python."
> - **Vectorization:** "describes the absence of any explicit looping, indexing, etc., in the code"
> - **Broadcasting:** "The term broadcasting describes how NumPy treats arrays with different shapes during arithmetic operations."

> [!success] In simple words
> A NumPy array is a grid of numbers of one type. You write `a * b` and NumPy does the loop in fast compiled code. Broadcasting stretches a smaller array to fit a bigger one, so one row of prices can multiply every day's quantities.

| List vs array | Python list | NumPy array |
|---|---|---|
| Types | Mixed allowed | One type (`int64`, `float64`…) |
| `[1, 2] * 2` | `[1, 2, 1, 2]` (repeats) | `[2, 4]` (maths) |
| Speed on numbers | Slow | Fast (about 57× in [[Introduction to Python for Data Science]]) |
| Memory | Each item a full Python object | Packed raw values |

> [!example] Tested: broadcasting and masks
> ```python
> # Revenue per day and item; prices broadcast across both days.
> import numpy as np
> prices = np.array([60, 40, 50, 120])          # dosa, idli, coffee, pav bhaji
> qty = np.array([[2, 1, 3, 1],                 # Monday
>                 [1, 4, 2, 2]])                # Tuesday
> qty * prices                                  # shape (2, 4) * (4,) -> (2, 4)
> ```
> | Expression | Result |
> |---|---|
> | `qty.shape` | `(2, 4)`: 2 days × 4 items |
> | `qty * prices` | `[[120, 40, 150, 120], [60, 160, 100, 240]]` |
> | `(qty * prices).sum(axis=1)` | `[430, 560]`: total per day (`axis=1` = across columns) |
> | `prices[prices > 50]` | `[60, 120]`: a **boolean mask** keeps only the True positions |
> | `np.where(prices > 50, "premium", "regular")` | `['premium', 'regular', 'regular', 'premium']` |

```mermaid
flowchart LR
  A["qty: shape (2, 4)"]:::key --> M((×))
  B["prices: shape (4,)"]:::key --> S["stretched to (2, 4): same row repeated"]
  S --> M
  M --> R["result: shape (2, 4)"]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

**Broadcasting rule:** compare shapes from the right; each pair of sizes must be equal or one of them must be 1. `(2, 4)` with `(4,)` works; `(2, 4)` with `(2,)` fails. Reshape to `(2, 1)` to work along rows.

| Task | NumPy |
|---|---|
| Create | `np.array`, `np.zeros((3, 4))`, `np.arange(0, 10, 2)`, `np.linspace(0, 1, 5)` |
| Shape | `.shape`, `.reshape(4, 2)`, `.T` (transpose) |
| Statistics | `.sum()`, `.mean()`, `.std()`, `np.median`, `axis=0` (down columns) or `axis=1` (across rows) |
| Missing | `np.nan`; `np.isnan(a)`, `np.nanmean(a)` (ignores NaN) |
| Random (current API) | `rng = np.random.default_rng(42)`, then `rng.integers(...)`, `rng.normal(...)` |

> [!tip] ✅ Better alternative: the `Generator` random API
> Older tutorials use `np.random.seed(42)` with `np.random.rand(...)`. NumPy now recommends `rng = np.random.default_rng(42)`: separate, reproducible generators instead of one hidden global state ([NumPy: Random sampling](https://numpy.org/doc/stable/reference/random/index.html): "users will create a Generator instance with default_rng"; the old `RandomState` is filed under "Legacy Generator").

## pandas: Series and DataFrame

> [!note] Standard definitions
> - **Series:** "One-dimensional ndarray with axis labels (including time series)." ([pandas.Series](https://pandas.pydata.org/docs/reference/api/pandas.Series.html))
> - **DataFrame:** "Two-dimensional, size-mutable, potentially heterogeneous tabular data. Data structure also contains labeled axes (rows and columns)." ([pandas.DataFrame](https://pandas.pydata.org/docs/reference/api/pandas.DataFrame.html))

> [!success] In simple words
> A **DataFrame** is a spreadsheet in Python; each column is a **Series**. The **index** is the row labels.

| Task | Code |
|---|---|
| Load / save | `pd.read_csv("orders.csv")`, `df.to_csv("clean.csv", index=False)` |
| Look | `df.head()`, `df.shape`, `df.dtypes`, `df.info()`, `df.describe()` |
| Pick columns | `df["item"]`, `df[["item", "qty"]]` |
| Pick rows by label / position | `df.loc[5, "item"]` / `df.iloc[0:3]` |
| Filter | `df[df["qty"] >= 2]`, `df.query("qty >= 2 and hour == 13")` |
| New column | `df["revenue"] = df["price"] * df["qty"]` |
| Sort | `df.sort_values("revenue", ascending=False)` |

## Cleaning: missing values and duplicates

| Technique | Code | Use when |
|---|---|---|
| Find | `df.isna().sum()` | Always do this first |
| Drop rows | `df.dropna(subset=["item"])` | The value is essential and rarely missing |
| Fill with a constant | `df["notes"] = df["notes"].fillna("")` | "Missing" has an obvious meaning |
| Fill with median / mode | `df["rating"] = df["rating"].fillna(df["rating"].median())` | Numbers with outliers / categories |
| Fill forward | `df["price"] = df["price"].ffill()` | Time series: the last known value still holds |
| Flag it | `df["rating_missing"] = df["rating"].isna()` | Missingness itself may mean something |
| Duplicates | `df.drop_duplicates()`, or `subset=["order_id"]` | Double logging, re-imports |

> [!example] Tested: cleaning CanteenGo orders
> The orders table starts with shape `(8, 5)`, `rating` missing in 2 rows, and order 104 logged twice.
> ```python
> # Clean, enrich and summarise the orders (pandas 3.1.2).
> orders = orders.drop_duplicates()
> orders["rating"] = orders["rating"].fillna(orders["rating"].median())   # median of the known ratings = 4
> df = orders.merge(menu, on="item", how="left")                         # adds price and category
> df["revenue"] = df["price"] * df["qty"]
> summary = (df.groupby("item")
>              .agg(orders=("order_id", "count"), revenue=("revenue", "sum"), avg_rating=("rating", "mean"))
>              .sort_values("revenue", ascending=False))
> ```
> | item | orders | revenue | avg_rating |
> |---|---|---|---|
> | dosa | 3 | 300 | 4.33 |
> | coffee | 1 | 150 | 3.00 |
> | idli | 2 | 120 | 4.00 |
> | pav bhaji | 1 | 120 | 5.00 |

> [!warning] Common mistake: filling before splitting
> Filling missing values with the mean of the *whole* dataset, then splitting into training and test sets, leaks test information into training. In machine learning, compute fill values from the training set only. [[Introduction to Machine Learning with Scikit-Learn]] shows how pipelines do this for you.

## Grouping and reshaping

> [!note] Standard definition
> "By "group by" we are referring to a process involving one or more of the following steps: Splitting the data into groups based on some criteria. Applying a function to each group independently. Combining the results into a data structure." ([pandas user guide: Group by](https://pandas.pydata.org/docs/user_guide/groupby.html))

```mermaid
flowchart LR
  T[All orders]:::key --> S1[dosa rows]
  T --> S2[idli rows]
  T --> S3[coffee rows]
  S1 --> A1[sum revenue: 300]
  S2 --> A2[sum revenue: 120]
  S3 --> A3[sum revenue: 150]
  A1 --> C[Combined table]:::ok
  A2 --> C
  A3 --> C
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Tested: a pivot table (revenue by hour and category)
> `pd.pivot_table(df, index="hour", columns="category", values="revenue", aggfunc="sum", fill_value=0)`
>
> | hour | drink | meal |
> |---|---|---|
> | 9 | 150 | 80 |
> | 12 | 0 | 160 |
> | 13 | 0 | 300 |
>
> The answer to "when is the rush?": meals peak at 1 pm, and drinks sell only in the morning.

| Reshape | Turns | Code |
|---|---|---|
| `pivot_table` | Long → wide, with aggregation | As above |
| `melt` | Wide → long | `df.melt(id_vars="hour", var_name="category", value_name="revenue")` |
| `stack` / `unstack` | Moves column labels to the index and back | For multi-level indexes |

## Combining tables

> [!note] Standard definitions ([pandas.merge](https://pandas.pydata.org/docs/reference/api/pandas.merge.html), [pandas.concat](https://pandas.pydata.org/docs/reference/api/pandas.concat.html))
> - **merge:** "Merge DataFrame or named Series objects with a database-style join."
> - **concat:** "Concatenate pandas objects along a particular axis."

| Tool | Matches on | CanteenGo |
|---|---|---|
| `orders.merge(menu, on="item", how=...)` | Column values | Add price and category to each order |
| `df.join(other)` | The index | Add a per-item stats table indexed by item |
| `pd.concat([mon, tue])` | Nothing: stacks rows (or columns with `axis=1`) | Combine days into one table |

| `how=` | Keeps | If an order's item isn't on the menu |
|---|---|---|
| `inner` | Only matches | The order disappears ⚠️ |
| `left` | All left rows | The order stays, price is `NaN` |
| `right` | All right rows | Menu items with no orders appear |
| `outer` | Everything | Both of the above |

> [!warning] Common mistake: a silent row explosion
> If the menu accidentally lists "dosa" twice, every dosa order is duplicated by the merge. Check `len()` before and after, or pass `validate="many_to_one"` so pandas raises an error instead.

## What changed in pandas 2 and 3

pandas 3.0.0 was released on **21 January 2026** ([What's new in 3.0.0](https://pandas.pydata.org/docs/whatsnew/v3.0.0.html)), after this course was written (July 2025).

> [!quote]- ⏭ Outdated, skip: `df.append()` to add rows
> The course lists `append()` as a way to add rows. pandas 2.0 "Removed deprecated Series.append(), DataFrame.append(), use concat() instead" ([What's new in 2.0.0](https://pandas.pydata.org/docs/whatsnew/v2.0.0.html)). Tested on pandas 3.1.2: `DataFrame.append` doesn't exist.

> [!tip] ✅ Use today instead
> `df = pd.concat([df, new_rows], ignore_index=True)`. To add many rows, collect them in a list and concat once; concatenating inside a loop is slow.

> [!warning] Course mistake: `df.concat()`
> The course writes `df.concat()`. `concat` is a **top-level function**, `pd.concat([df1, df2])`, not a DataFrame method. Tested: `hasattr(pd.DataFrame, "concat")` is `False`.

> [!quote]- ⏭ Outdated, skip: `df["col"].fillna(0, inplace=True)` and `df["col"][i] = x`
> pandas 3.0 made Copy-on-Write the default: "every single indexing step now behaves as a copy, this also means that "chained assignment" (updating a DataFrame with multiple setitem steps) will stop working." ([What's new in 3.0.0](https://pandas.pydata.org/docs/whatsnew/v3.0.0.html)). Tested on 3.1.2: both lines leave `df` **unchanged** and only emit a `ChainedAssignmentError` warning, so the bug is easy to miss.

> [!tip] ✅ Use today instead
> | Old (silently does nothing in pandas 3) | Works |
> |---|---|
> | `df["rating"].fillna(0, inplace=True)` | `df["rating"] = df["rating"].fillna(0)` |
> | `df["rating"][1] = 5` | `df.loc[1, "rating"] = 5` |
>
> Rule: assign the result back, and use **one** `.loc[row, col]` for writing values.

> [!question] Did you know?
> In pandas 3.0, "a dedicated string data type is enabled by default" ([What's new in 3.0.0](https://pandas.pydata.org/docs/whatsnew/v3.0.0.html)). Text columns now show dtype `str` instead of `object`, as the tested example in [[Introduction to Python for Data Science]] shows. Tutorials that say "strings are stored as `object`" describe pandas 2.

> [!tip] ✅ Extra: Polars
> **Polars** is a DataFrame library written in Rust ("Extremely fast Query Engine for DataFrames", [pola-rs/polars](https://github.com/pola-rs/polars), active Dec 2026). It is often much faster on large data (not benchmarked here). Learn pandas first, since most tutorials and job tests use it, then try Polars when your data outgrows pandas.

## Sources

- NumPy: [What is NumPy?](https://numpy.org/doc/stable/user/whatisnumpy.html), [Broadcasting](https://numpy.org/doc/stable/user/basics.broadcasting.html), [Random sampling](https://numpy.org/doc/stable/reference/random/index.html)
- pandas: [DataFrame](https://pandas.pydata.org/docs/reference/api/pandas.DataFrame.html), [Series](https://pandas.pydata.org/docs/reference/api/pandas.Series.html), [Group by](https://pandas.pydata.org/docs/user_guide/groupby.html), [merge](https://pandas.pydata.org/docs/reference/api/pandas.merge.html), [concat](https://pandas.pydata.org/docs/reference/api/pandas.concat.html), [What's new in 2.0.0](https://pandas.pydata.org/docs/whatsnew/v2.0.0.html), [What's new in 3.0.0](https://pandas.pydata.org/docs/whatsnew/v3.0.0.html)
- [pola-rs/polars](https://github.com/pola-rs/polars)
- Code outputs: run locally on 2026-12-11 (pandas 3.1.2, NumPy 2.5.5)
