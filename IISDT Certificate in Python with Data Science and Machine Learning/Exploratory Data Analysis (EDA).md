---
tags:
  - data-science
  - eda
  - statistics
  - course/iisdt-python-ds
aliases:
  - EDA
  - IISDT Data Science Module 4
source: "IISDT - Certificate in Python with Data Science and Machine Learning, Module 4"
module: 4
created: 2026-12-11
---

# Exploratory Data Analysis (EDA)

Getting to know a dataset before modelling it: summary statistics, distributions, outliers, relationships and correlation, categorical data, and the feature engineering and scaling that prepare data for machine learning. Every number below comes from a real EDA pass on the made-up canteen dataset.

**Previous:** [[Data Visualization with Matplotlib and Seaborn]] · **Next:** [[Introduction to Machine Learning with Scikit-Learn]]

> [!abstract] At a glance
> - EDA = look before you model: **shape and types → missing and duplicates → one variable at a time → pairs → many at once → features**.
> - Centre: **mean** (pulled by outliers) vs **median** (robust). Spread: **standard deviation**, **IQR**. Shape: **skewness**, **kurtosis**.
> - Outliers: the **IQR rule** (outside Q1 − 1.5·IQR … Q3 + 1.5·IQR) or **z-score** above 3. Investigate before deleting.
> - **Correlation ≠ causation**, and small groups produce differences that are pure chance.
> - Feature engineering (new columns, encoding, bins) and **scaling** (min-max, z-score) prepare the data for models; fit them on training data only.

```mermaid
flowchart LR
  U[Understand: shape, types, meaning]:::key --> C[Clean: missing, duplicates, errors]:::warn
  C --> UV[Univariate: one column]
  UV --> BV[Bivariate: pairs]
  BV --> MV[Multivariate: correlations, groups]
  MV --> FE[Feature engineering and scaling]
  FE --> R[Write down findings]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!example] Running example: CanteenGo's sales data (made up)
> The same 300 orders as [[Data Visualization with Matplotlib and Seaborn]], where the folded box has the generator code. The question: **what makes students wait, and does waiting hurt ratings?**

---

## What EDA is

> [!note] Standard definition
> "Exploratory Data Analysis (EDA) is an approach/philosophy for data analysis that employs a variety of techniques (mostly graphical) to maximize insight into a data set; uncover underlying structure; extract important variables; detect outliers and anomalies; test underlying assumptions; develop parsimonious models" ([NIST/SEMATECH e-Handbook: What is EDA?](https://www.itl.nist.gov/div898/handbook/eda/section1/eda11.htm))

> [!success] In simple words
> EDA is interviewing your data before you trust it. What's in it, what's broken, what's surprising, and which columns relate to the question you care about.

> [!warning] Common mistake: modelling first
> Training a model on unchecked data teaches it the errors too. The two wait times of 95 and 120 minutes below would drag a wait-time model's predictions upward.

## Step 1: Understand and clean

| Check | Code | CanteenGo result |
|---|---|---|
| Size | `df.shape` | 300 rows, 10 columns |
| Types | `df.dtypes` | 5 `int64`, 2 `float64`, 3 `str` (day, item, payment) |
| Missing | `df.isna().sum()` | `rating` missing in 24 rows (8%): students who didn't rate |
| Duplicates | `df["order_id"].duplicated().sum()` | 0 |
| Summary | `df.describe()` | `wait_min` max **120.0** vs 75th percentile 18.2 ⚠️ |

> [!tip] ✅ Read `describe()` like a detective
> Compare **max** with the **75%** value, and **mean** with the **median** (50%). For `wait_min`: mean 14.9, median 13.8, max 120. A max six times the 75th percentile is a red flag before you've drawn a single chart.

## Step 2: One variable at a time (univariate)

> [!note] Standard definitions (Wikipedia: [Median](https://en.wikipedia.org/wiki/Median), [Standard deviation](https://en.wikipedia.org/wiki/Standard_deviation), [Interquartile range](https://en.wikipedia.org/wiki/Interquartile_range), [Skewness](https://en.wikipedia.org/wiki/Skewness), [Kurtosis](https://en.wikipedia.org/wiki/Kurtosis))
> - **Median:** "the value separating the higher half from the lower half of a data sample"
> - **Standard deviation:** "a measure of the amount of variation of the values of a variable about its (arithmetic) average."
> - **Interquartile range:** "a measure of statistical dispersion, which is the spread of the data." (IQR = Q3 − Q1, the middle 50%.)
> - **Skewness:** "a measure of the asymmetry of the probability distribution of a real-valued random variable about its mean."
> - **Kurtosis:** "the degree of tailedness in the probability distribution"

| Measure | Answers | Robust to outliers? |
|---|---|---|
| Mean | Typical value | ❌ No |
| Median | Middle value | ✅ Yes |
| Mode | Most common value (also works for categories) | ✅ Yes |
| Standard deviation | Typical distance from the mean | ❌ No |
| IQR | Width of the middle 50% | ✅ Yes |
| Skewness | 0 = symmetric; > 0 = long right tail; < 0 = long left tail | ❌ No |
| Kurtosis | Heavy tails (> 0 in pandas) vs light tails (< 0) | ❌ No |

![[iisdt-ds-m4-eda.png]]
*Rendered from the made-up dataset (seaborn 0.13.2, pandas 3.1.2).*

> [!example] Tested: what two bad rows do to the statistics
> | `wait_min` | Mean | Median | Skewness |
> |---|---|---|---|
> | With the 2 entry errors | 14.9 | 13.8 | **6.62** |
> | Without them | 14.2 | 13.75 | **0.35** (slightly right-skewed) |
>
> Two rows out of 300 move the mean by 0.7 minutes and multiply the skewness 19×, while the median barely moves. That is why the median is "robust". The cleaned kurtosis is −0.5: slightly lighter tails than a normal curve.

**Categorical columns:** count them (`value_counts()`) and use bar charts. CanteenGo: dosa 81 orders, coffee 76, idli 67, sandwich 49, pav bhaji 27; payments UPI 78%, cash 15%, card 7%.

## Outliers

> [!note] Standard definition
> "In statistics, an outlier is a data point that differs significantly from other observations." ([Wikipedia: Outlier](https://en.wikipedia.org/wiki/Outlier))

| Method | Rule | CanteenGo `wait_min` |
|---|---|---|
| **IQR rule** | Outside Q1 − 1.5·IQR to Q3 + 1.5·IQR | Q1 = 9.9, Q3 = 18.2, IQR = 8.3 → fences −2.6 to 30.7 → flags **95.0, 120.0** |
| **z-score** | More than 3 standard deviations from the mean | Flags **95.0, 120.0** |
| Box plot | Dots beyond the whiskers (the IQR rule drawn) | Panel 1 in the chart above |

| What it is | What to do |
|---|---|
| Data-entry error (a 120-minute wait for idli) | Fix it if you can, otherwise remove it |
| Real but rare (a 30-minute wait on exam day) | **Keep it**; maybe use robust methods or cap it |
| A different population (bulk orders for a college fest) | Analyse it separately |

> [!warning] Common mistake: deleting every outlier
> Outliers are often the most important rows: fraud, failures, the VIP customer. Remove only what you can explain as an error, and write down what you removed and why.

> [!tip] ✅ The z-score's weakness
> The z-score uses the mean and standard deviation, which the outliers themselves inflate. With many outliers, the IQR rule (based on quartiles) is more reliable.

## Step 3: Relationships (bivariate and multivariate)

> [!note] Standard definitions (Wikipedia: [Pearson correlation coefficient](https://en.wikipedia.org/wiki/Pearson_correlation_coefficient), [Correlation does not imply causation](https://en.wikipedia.org/wiki/Correlation_does_not_imply_causation), [Multicollinearity](https://en.wikipedia.org/wiki/Multicollinearity))
> - **Pearson's r** "measures linear correlation between two sets of data", from −1 to +1.
> - "Correlation does not imply causation" refers to "the inability to legitimately deduce a cause-and-effect relationship between two events or variables solely on the basis of an observed association or correlation between them."
> - **Multicollinearity:** "a situation where the predictors in a regression model are linearly dependent."

| Pair of types | Look at | CanteenGo finding |
|---|---|---|
| Number × number | Scatter, correlation | queue length ↔ wait **0.87**; wait ↔ rating **−0.77** |
| Category × number | Box plot, `groupby().mean()` | Mean wait by hour: about 18 min at 9, 12 and 13; about 10 min otherwise (panel 3) |
| Category × category | `pd.crosstab`, stacked bar | Payment method × day |
| Many at once | Heatmap, `sns.pairplot` | Heatmap in [[Data Visualization with Matplotlib and Seaborn]] |

> [!example] Tested: a difference that is pure chance
> Mean rating by payment method: **cash 3.76**, UPI 3.40, card 3.10. It's tempting to conclude that cash customers are happier. But in this made-up dataset, payment is assigned **completely at random**: it cannot affect ratings. The gap comes from small groups (cash ≈ 45 orders, card ≈ 21). Before reporting a difference, ask how many rows are behind it, and whether it holds on new data.

> [!warning] Common mistake: correlation as cause
> Wait and rating correlate at −0.77. Here the cause really is the wait, because the data was generated that way. In real data, a third factor could drive both (exam days → longer queues *and* grumpier students). Correlation tells you where to look; an experiment (for example, adding a second counter at 1 pm) tells you what causes what.

> [!warning] Multicollinearity in practice
> `queue_len` and `wait_min` correlate at 0.87. Using both to explain ratings in a linear model makes their individual coefficients unstable, because the model can't tell them apart. Keep one, or combine them.

## Step 4: Feature engineering

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **One-hot encoding:** "Representing categorical data as a vector in which" one element is 1 and all others are 0.
> - **Bucketing:** "Converting a single feature into multiple binary features called buckets or bins, typically based on a value range."
> - **Feature cross:** "A synthetic feature formed by "crossing" categorical or bucketed features."

| Technique | Tested on CanteenGo |
|---|---|
| New column from a rule | `rush_hour = hour in {9, 12, 13}` |
| New column from maths | `revenue = price × qty` |
| Binning (`pd.cut`) | `wait_band`: short (≤ 10 min) 77 · medium (10–20) 165 · long (20–60) 56 |
| One-hot encoding (`pd.get_dummies(..., dtype=int)`) | `item_coffee`, `item_dosa`, `item_idli`, `item_pav bhaji`, `item_sandwich` |
| Date and time parts | From a timestamp: hour, weekday, is_exam_week |
| Feature cross | `item × rush_hour`: dosa at lunch behaves differently from dosa at 4 pm |

> [!warning] Common mistake: label-encoding categories for linear models
> Turning dosa/idli/coffee into 0/1/2 tells a linear model that coffee is "twice" idli. Use one-hot encoding for unordered categories; keep numeric codes for genuinely ordered ones (small < medium < large).

## Step 5: Scaling

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Normalization:** "the process of converting a variable's actual range of values into a standard range of values"
> - **Z-score normalization:** "A scaling technique that replaces a raw feature value with a floating-point value representing the number of standard deviations from that feature's mean."

| | Min-max scaling | Standardization (z-score) |
|---|---|---|
| Formula | (x − min) / (max − min) | (x − mean) / std |
| Result (tested on `queue_len`) | Range 0.0 to 1.0 | Mean 0.0, std 1.0 |
| Outliers | Squash everything else into a tiny range | Less affected |
| scikit-learn | `MinMaxScaler` | `StandardScaler` |
| Use for | Bounded inputs (neural networks, pixel values) | Most models: linear and logistic regression, SVM, k-NN, PCA |

> [!success] In simple words
> Scaling puts columns on the same footing. Without it, "price in rupees" (40–120) drowns out "quantity" (1–3) in any model that measures distances.

> [!danger] Data leakage
> Compute the min, max, mean and std from the **training set only**, then apply them to the test set. Scaling the whole dataset first leaks test information into training and makes test scores look better than real life. Pipelines in [[Introduction to Machine Learning with Scikit-Learn]] handle this automatically.

> [!tip] ✅ Extra: automated EDA reports
> **ydata-profiling** creates a full HTML report (types, missing values, distributions, correlations, warnings) from `ProfileReport(df)`. Its old name `pandas-profiling` is deprecated: PyPI calls it "Deprecated 'pandas-profiling' package, use 'ydata-profiling' instead" (checked Dec 2026). Use it as a first look, not a replacement for thinking.

## What CanteenGo learned

1. Two wait times (95 and 120 min) are entry errors: remove them and fix the input form.
2. The rush is at **9, 12 and 13**; waits nearly double then (about 10 → 18 minutes).
3. Waits follow queue length (r = 0.87), and ratings fall as waits grow (r = −0.77): **shorter queues → better ratings**.
4. Pav bhaji has the longest prep and wait; consider pre-cooking before 1 pm.
5. The payment-method rating gap is noise: don't act on it.

Next step: predict the wait time from the queue and the item, in [[Introduction to Machine Learning with Scikit-Learn]].

## Sources

- [NIST/SEMATECH e-Handbook: What is EDA?](https://www.itl.nist.gov/div898/handbook/eda/section1/eda11.htm)
- Wikipedia: [Median](https://en.wikipedia.org/wiki/Median), [Standard deviation](https://en.wikipedia.org/wiki/Standard_deviation), [Interquartile range](https://en.wikipedia.org/wiki/Interquartile_range), [Skewness](https://en.wikipedia.org/wiki/Skewness), [Kurtosis](https://en.wikipedia.org/wiki/Kurtosis), [Outlier](https://en.wikipedia.org/wiki/Outlier), [Pearson correlation coefficient](https://en.wikipedia.org/wiki/Pearson_correlation_coefficient), [Correlation does not imply causation](https://en.wikipedia.org/wiki/Correlation_does_not_imply_causation), [Multicollinearity](https://en.wikipedia.org/wiki/Multicollinearity)
- [Google Machine Learning Glossary](https://developers.google.com/machine-learning/glossary): one-hot encoding, bucketing, feature cross, normalization, Z-score normalization
- [PyPI: pandas-profiling](https://pypi.org/project/pandas-profiling/), [PyPI: ydata-profiling](https://pypi.org/project/ydata-profiling/)
- Numbers and chart: run locally on 2026-12-11 (pandas 3.1.2, seaborn 0.13.2)
