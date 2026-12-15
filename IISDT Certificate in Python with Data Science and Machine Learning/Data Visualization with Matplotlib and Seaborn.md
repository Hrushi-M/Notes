---
tags:
  - python
  - visualization
  - matplotlib
  - seaborn
  - course/iisdt-python-ds
aliases:
  - Matplotlib and Seaborn
  - IISDT Data Science Module 3
source: "IISDT - Certificate in Python with Data Science and Machine Learning, Module 3"
module: 3
created: 2026-12-11
---

# Data Visualization with Matplotlib and Seaborn

Why charts matter, how Matplotlib is built (Figure, Axes, Artists), the four basic chart types, customizing, and seaborn's statistical charts. The charts below are real, rendered from a made-up canteen dataset.

**Previous:** [[Data Manipulation with NumPy and Pandas]] · **Next:** [[Exploratory Data Analysis (EDA)]]

> [!abstract] At a glance
> - **Matplotlib** = full control, more code. **seaborn** = statistical charts in one line, built on Matplotlib.
> - Use the **object-oriented** style: `fig, ax = plt.subplots()`, then `ax.plot(...)`.
> - Pick the chart by the question: **trend** → line, **compare** → bar, **distribution** → histogram or box, **relationship** → scatter, **many correlations** → heatmap.
> - Outdated in the course: `sns.distplot` (→ `histplot`/`displot`), `palette=` without `hue=`, and `sns.set()` (→ `sns.set_theme()`).

```mermaid
flowchart TB
  Q{What is the question?}:::key --> T[Change over time] --> L[Line chart]:::ok
  Q --> C[Compare groups] --> B[Bar chart]:::ok
  Q --> D[How values are spread] --> H[Histogram, box plot]:::ok
  Q --> R[Do two things move together?] --> S[Scatter plot]:::ok
  Q --> M[Many pairs at once] --> HM[Heatmap, pair plot]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo's sales data (made up)
> 300 made-up orders with hour, item, price, quantity, queue length, wait time and rating. The generator code is in the folded box at the end of this note, so you can reproduce every chart.

---

## Why visualize

A table of 300 rows hides what one chart shows at a glance: the lunch rush, the slow item, the angry customers. Charts are used twice: **exploring** (for you, quick and rough, see [[Exploratory Data Analysis (EDA)]]) and **explaining** (for others, clean and labelled).

> [!question] Did you know?
> **Anscombe's quartet** (1973) is four small datasets with nearly identical means, variances and correlations that look completely different when plotted. It is the classic argument for always plotting your data before trusting summary numbers.

## Matplotlib

> [!note] Standard definitions ([matplotlib.org](https://matplotlib.org/), [Quick start guide](https://matplotlib.org/stable/users/explain/quick_start.html))
> - "Matplotlib is a comprehensive library for creating static, animated, and interactive visualizations in Python."
> - **Axes:** "an Artist attached to a Figure that contains a region for plotting data, and usually includes two (or three in the case of 3D) Axis objects"
> - "there are essentially two ways to use Matplotlib: Explicitly create Figures and Axes, and call methods on them (the "object-oriented (OO) style"). Rely on pyplot to implicitly create and manage the Figures and Axes, and use pyplot functions for plotting."

> [!success] In simple words
> The **Figure** is the whole canvas. An **Axes** is one chart on it (a figure can hold several). Everything drawn (lines, text, bars) is an **Artist**. **Axes** (a chart) and **Axis** (the x or y scale) are different things.

| | pyplot style | Object-oriented style ✅ |
|---|---|---|
| Code | `plt.plot(x, y)`, `plt.title("…")` | `fig, ax = plt.subplots()`, `ax.plot(x, y)`, `ax.set_title("…")` |
| Several charts | Confusing: which chart is "current"? | Clear: `ax[0, 1].bar(...)` |
| Use for | Quick one-off checks | Anything you keep, and functions that draw charts |

### The four basic charts

![[iisdt-ds-m3-matplotlib-basics.png]]
*Rendered with Matplotlib 3.11.2 from the made-up dataset. Two data-entry errors (waits of 95 and 120 minutes) are left out of the histogram and scatter.*

| Chart | Answers | What the CanteenGo chart shows |
|---|---|---|
| **Line** | How does it change over an ordered axis (time)? | Two rushes: 9 am (50 orders) and 1 pm (72) |
| **Bar** | Which group is bigger? | Dosa earns the most (₹7,020), then coffee (₹5,100) |
| **Histogram** | How are values spread? | Most waits are 8–22 minutes; the right tail is longer |
| **Scatter** | Do two numbers move together? | Longer queue → longer wait, almost a straight line |

```python
# The object-oriented pattern behind the figure above (shortened).
fig, ax = plt.subplots(2, 2, figsize=(10, 7), layout="constrained")
ax[0, 0].plot(per_hour.index, per_hour.values, marker="o")
ax[0, 0].set(title="Line: orders per hour", xlabel="Hour of day", ylabel="Orders")
ax[0, 1].barh(rev.index, rev.values)
ax[1, 0].hist(clean["wait_min"], bins=20, edgecolor="white")
ax[1, 1].scatter(clean["queue_len"], clean["wait_min"], s=14, alpha=0.6)
fig.savefig("charts.png", dpi=100)
```

> [!note] Standard definitions (Wikipedia: [Histogram](https://en.wikipedia.org/wiki/Histogram), [Scatter plot](https://en.wikipedia.org/wiki/Scatter_plot))
> - "A histogram is a visual representation of the distribution of quantitative data."
> - A scatter plot is "a type of plot or mathematical diagram using Cartesian coordinates to display values for typically two variables for a set of data."

> [!warning] Common mistakes
> - **Bar chart axis not starting at 0:** a 5% difference looks like 50%. Bars must start at zero (line charts may not need to).
> - **Pie charts with many slices:** people can't compare angles. Use a sorted horizontal bar chart (like the one above) instead.
> - **Too many or too few histogram bins:** the shape changes with the bin count. Try a few values.
> - **Overplotting:** thousands of scatter points become a blob. Use `alpha=0.3`, smaller markers, or a hexbin or 2D density plot.

### Customizing

| Change | Code |
|---|---|
| Size and layout | `plt.subplots(figsize=(10, 6), layout="constrained")` (no overlapping labels) |
| Labels | `ax.set(title=..., xlabel=..., ylabel=...)` |
| Colour, marker, line | `color="#2563eb"`, `marker="o"`, `linestyle="--"` |
| Legend | `ax.plot(..., label="Mon")`, then `ax.legend()` |
| Annotate a point | `ax.annotate("Lunch rush", xy=(13, 72), xytext=(14.5, 65), arrowprops={"arrowstyle": "->"})` |
| Style for every chart | `plt.style.use("seaborn-v0_8-whitegrid")` |
| Save | `fig.savefig("chart.png", dpi=150, bbox_inches="tight")` |

> [!warning] Common mistake: old style names
> `plt.style.use("seaborn")` raises an error on current Matplotlib (tested on 3.11.2). The old seaborn-look styles were renamed with a `seaborn-v0_8-` prefix, which is what the course uses. Good.

> [!tip] ✅ Accessibility
> About 1 in 12 men has some colour-vision deficiency (a common estimate; not checked here). Use a colour-blind-safe palette (`sns.set_theme(palette="colorblind")`), and don't rely on red vs green alone: add labels, markers or patterns.

## seaborn

> [!note] Standard definition
> "Seaborn is a Python data visualization library based on matplotlib. It provides a high-level interface for drawing attractive and informative statistical graphics." ([seaborn.pydata.org](https://seaborn.pydata.org/))

> [!success] In simple words
> seaborn takes a DataFrame and column names, and does the grouping, statistics, colours and legend for you. Since it draws Matplotlib objects, you can still adjust them with `ax.set(...)`.

![[iisdt-ds-m3-seaborn-stats.png]]
*Rendered with seaborn 0.13.2 from the same made-up dataset.*

> [!note] Standard definitions (Wikipedia: [Box plot](https://en.wikipedia.org/wiki/Box_plot), [Heat map](https://en.wikipedia.org/wiki/Heat_map))
> - A box plot is "a method for demonstrating graphically the locality, spread and skewness groups of numerical data through their quartiles."
> - "A heat map is a two-dimensional data visualization technique that represents the magnitude of individual values within a dataset as a color."

**Reading the box plot:** the box spans the middle 50% of orders (the 25th to 75th percentile), the line inside is the median, the whiskers reach the furthest points within 1.5 × box height, and dots beyond are possible outliers. Pav bhaji has the longest median wait (19.6 min) and idli the shortest (10.8 min).

**Reading the heatmap:** `wait_min` and `queue_len` move together strongly (0.87); `rating` falls as the wait grows (−0.77). That gives CanteenGo a clear target: shorter queues mean happier students. Correlation is not causation: see [[Exploratory Data Analysis (EDA)]].

| Function | Chart | Level |
|---|---|---|
| `histplot`, `kdeplot`, `ecdfplot` | Distribution of one variable | Axes-level |
| `boxplot`, `violinplot`, `stripplot` | Distribution per group | Axes-level |
| `barplot`, `pointplot`, `countplot` | Mean (with error bars) or count per group | Axes-level |
| `scatterplot`, `lineplot`, `regplot` | Relationship | Axes-level |
| `heatmap`, `clustermap` | Matrix (e.g. correlations) | Axes / figure |
| `displot`, `catplot`, `relplot`, `lmplot` | Same charts, split into a grid of panels with `col=` / `row=` | **Figure-level** |
| `pairplot`, `jointplot` | All pairs / one pair with its distributions | Figure-level |

**Axes-level** functions draw into one `ax` you give them (`ax=ax[0]`). **Figure-level** functions create their own figure and can split it into panels, for example `sns.displot(df, x="wait_min", col="day")` draws one histogram per day ([seaborn: function overview](https://seaborn.pydata.org/tutorial/function_overview.html)).

> [!warning] Common mistake: forgetting what `barplot` computes
> `sns.barplot` shows the **mean** of each group with an error bar (a 95% confidence interval by default), not the total. For totals, aggregate first with pandas (`df.groupby("item")["revenue"].sum()`), or use `estimator="sum"`.

### Outdated seaborn code in the course

> [!quote]- ⏭ Outdated, skip: `sns.distplot(...)`
> Tested on seaborn 0.13.2: "`distplot` is a deprecated function and will be removed in seaborn v0.14.0." Its docs say it "has been replaced by histplot() and displot()" ([seaborn: distplot](https://seaborn.pydata.org/generated/seaborn.distplot.html)).

> [!tip] ✅ Use today instead
> `sns.histplot(data=df, x="wait_min", kde=True)` inside one chart, or `sns.displot(data=df, x="wait_min", kde=True)` for a figure-level chart.

> [!quote]- ⏭ Outdated, skip: `sns.barplot(x=..., y=..., data=..., palette="pastel")` (palette without hue)
> The course passes `palette=` to `barplot`, `boxplot` and `violinplot` without `hue=`. Tested on seaborn 0.13.2: "Passing `palette` without assigning `hue` is deprecated and will be removed in v0.14.0. Assign the `x` variable to `hue` and set `legend=False` for the same effect."

> [!tip] ✅ Use today instead
> `sns.boxplot(data=df, x="item", y="wait_min", hue="item", palette="Set2", legend=False)`. This is exactly how the box plot above was drawn.

> [!quote]- ⏭ Outdated, skip: `sns.set(style="whitegrid")`
> seaborn's docstring for `set`: "Alias for set_theme, which is the preferred interface. This function may be removed in the future." (seaborn 0.13.2)

> [!tip] ✅ Use today instead
> `sns.set_theme(style="whitegrid", palette="colorblind")`, once at the top of the notebook.

> [!tip] ✅ Extra: interactive charts and the newer seaborn interface
> - **Plotly** (`plotly.express`): hover, zoom and filter in the browser; good for dashboards. The course mentions it briefly.
> - **`seaborn.objects`**: a newer, grammar-of-graphics style interface (`so.Plot(df, x=..., y=...).add(so.Dot())`), available in 0.13.2 (checked: `import seaborn.objects as so` works). Still experimental: "The objects interface is currently experimental and incomplete." ([seaborn: objects interface](https://seaborn.pydata.org/tutorial/objects_interface.html))

> [!example]- Dataset code: the made-up CanteenGo orders (used in Modules 3–6)
> ```python
> # Generates the made-up CanteenGo orders dataset used in the Data Science notes (fixed seed, reproducible).
> import numpy as np
> import pandas as pd
>
>
> def make_orders(n=300, seed=7):
>     """Return n made-up canteen orders with a lunch rush, wait times, ratings, gaps and two entry errors."""
>     rng = np.random.default_rng(seed)
>     menu = {"dosa": (60, 6), "idli": (40, 3), "coffee": (50, 2), "sandwich": (70, 5), "pav bhaji": (120, 8)}
>     hours = np.arange(8, 18)
>     hour_weights = np.array([4, 10, 5, 3, 9, 14, 6, 3, 4, 2], dtype=float)
>     hour = rng.choice(hours, size=n, p=hour_weights / hour_weights.sum())
>     item = rng.choice(list(menu), size=n, p=[0.3, 0.2, 0.25, 0.15, 0.1])
>     qty = rng.choice([1, 2, 3], size=n, p=[0.6, 0.3, 0.1])
>     busy = np.isin(hour, [9, 12, 13])
>     queue = rng.poisson(np.where(busy, 9, 3))
>     prep = np.array([menu[i][1] for i in item])                       # minutes to prepare each item
>     wait = np.round(2 + 1.2 * queue + prep + rng.normal(0, 2, n), 1).clip(1)
>     rating = np.round(5.2 - 0.12 * wait + rng.normal(0, 0.5, n)).clip(1, 5)
>     df = pd.DataFrame({
>         "order_id": np.arange(1001, 1001 + n),
>         "day": rng.choice(["Mon", "Tue", "Wed", "Thu", "Fri"], size=n),
>         "hour": hour, "item": item, "price": [menu[i][0] for i in item], "qty": qty,
>         "payment": rng.choice(["UPI", "cash", "card"], size=n, p=[0.7, 0.2, 0.1]),
>         "queue_len": queue, "wait_min": wait, "rating": rating,
>     })
>     df.loc[rng.choice(n, size=24, replace=False), "rating"] = np.nan   # 8% of ratings never given
>     df.loc[[17, 211], "wait_min"] = [95.0, 120.0]                      # two data-entry errors
>     return df
> ```

## Sources

- [matplotlib.org](https://matplotlib.org/), [Matplotlib Quick start guide](https://matplotlib.org/stable/users/explain/quick_start.html)
- [seaborn.pydata.org](https://seaborn.pydata.org/), [seaborn: function overview](https://seaborn.pydata.org/tutorial/function_overview.html), [seaborn: distplot](https://seaborn.pydata.org/generated/seaborn.distplot.html)
- Wikipedia: [Histogram](https://en.wikipedia.org/wiki/Histogram), [Scatter plot](https://en.wikipedia.org/wiki/Scatter_plot), [Box plot](https://en.wikipedia.org/wiki/Box_plot), [Heat map](https://en.wikipedia.org/wiki/Heat_map)
- Charts and warnings: run locally on 2026-12-11 (Matplotlib 3.11.2, seaborn 0.13.2, pandas 3.1.2)
