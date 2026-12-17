---
tags:
  - python
  - data-science
  - course/iisdt-python-ds
aliases:
  - Python for Data Science
  - IISDT Data Science Module 1
source: "IISDT - Certificate in Python with Data Science and Machine Learning, Module 1"
module: 1
created: 2026-12-11
---

# Introduction to Python for Data Science

Why Python is the language of data science, how to set up a working environment, and the Python basics every later module uses: data types and structures, conditions and loops, functions and lambdas, and reading and writing files.

**Next:** [[Data Manipulation with NumPy and Pandas]]

> [!abstract] At a glance
> - **Data science** = getting knowledge out of data with statistics, code and domain sense. Python wins because of its libraries: NumPy, pandas, Matplotlib, seaborn, scikit-learn.
> - Set up with **Google Colab** (nothing to install) or a local environment (**JupyterLab** or VS Code, with `uv`/`venv` or Miniforge). Anaconda's installer now needs a paid licence at organizations with more than 200 people.
> - Four built-in collections: **list** (ordered, changeable), **tuple** (fixed), **dict** (key → value), **set** (unique items).
> - Loops are fine for logic, but for number crunching use **vectorized** NumPy/pandas operations: about 57× faster in the test below.
> - Always open text files with `encoding="utf-8"` unless you are sure every machine runs Python 3.15 or later.

```mermaid
flowchart LR
  Q[Ask a question]:::key --> C[Collect data] --> CL[Clean] --> E[Explore and visualize] --> M[Model] --> CO[Communicate] --> A[Act]:::ok
  A -. new questions .-> Q
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo's sales data (made up)
> The college canteen app from [[2. The Software Development Lifecycle]] now records every order: item, price, quantity, time, wait time and rating. This course uses that data to answer real questions. *Which items make the most money? When is the rush? Can we predict the wait time?*

---

## Data science and Python

> [!note] Standard definition
> "Data science is an interdisciplinary academic field that uses statistics, scientific computing, scientific methods, processing, scientific visualization, algorithms, coding, and systems to extract or extrapolate knowledge from potentially noisy, structured, or unstructured data." ([Wikipedia: Data science](https://en.wikipedia.org/wiki/Data_science))
>
> "Python is an easy to learn, powerful programming language. It has efficient high-level data structures and a simple but effective approach to object-oriented programming." ([Python Tutorial](https://docs.python.org/3/tutorial/index.html))

> [!success] In simple words
> Data science is turning messy records into answers you can act on. Python is the glue: easy to read, and it has a ready-made library for every step.

| Step | Library | CanteenGo use | Note |
|---|---|---|---|
| Fast arrays and maths | **NumPy** | Price × quantity for 1 million orders | [[Data Manipulation with NumPy and Pandas]] |
| Tables | **pandas** | Load `orders.csv`, group by item | Same note |
| Charts | **Matplotlib**, **seaborn** | Sales per hour chart | [[Data Visualization with Matplotlib and Seaborn]] |
| Explore | pandas + charts | Find the lunch rush, odd values | [[Exploratory Data Analysis (EDA)]] |
| Machine learning | **scikit-learn** | Predict wait time | [[Introduction to Machine Learning with Scikit-Learn]] |
| Stronger models | XGBoost, LightGBM | Better predictions on big tables | [[Supervised Learning Techniques]] |
| Deep learning | PyTorch, TensorFlow/Keras | Image or text models | Beyond this course |
| Text | NLTK, spaCy, transformers | Analyse reviews | [[Fundamentals of Natural Language Processing (NLP)]] |

**Where it's used:** healthcare (predict readmissions), retail (recommendations), agriculture (crop-yield forecasts), finance (fraud detection), sports (player analytics).

## Setting up

| Option | Install? | Works offline | Best for |
|---|---|---|---|
| **Google Colab** | No, runs in the browser | No | Starting today; free GPU for practice |
| **JupyterLab / Jupyter Notebook** | Yes | Yes | Local analysis |
| **VS Code + Python extension** | Yes | Yes | Notebooks *and* real projects in one editor |
| Anaconda | Yes (large) | Yes | See the outdated box below |

> [!note] Standard definition
> "The Jupyter Notebook is the original web application for creating and sharing computational documents." ([jupyter.org](https://jupyter.org/)) A **notebook** mixes code, its output, charts and notes in one file (`.ipynb`). **JupyterLab** is the newer, fuller interface.

> [!quote]- ⏭ Outdated, skip: "Anaconda is a free, open-source distribution… download the Individual Edition"
> Anaconda's terms changed to a commercial model on 30 April 2020. Its FAQ: "The Anaconda Distribution Installer is a separate piece of software and does require a commercial license for organizations over 200 employees/contractors" ([anaconda.com/legal](https://www.anaconda.com/legal), checked Dec 2026). There is no "Individual Edition" any more; it is now "Anaconda Distribution". It is still free for a student on a personal laptop, but many companies and universities block it.

> [!tip] ✅ Use today instead
> - **Miniforge**: conda with the free community `conda-forge` channel only ([conda-forge/miniforge](https://github.com/conda-forge/miniforge)).
> - **`uv`** or Python's built-in **`venv` + pip**: one environment per project, for example `uv venv && uv pip install pandas jupyterlab`.
> - **Colab** when you don't want to install anything.

> [!warning] Common mistake: one global environment for everything
> Installing every library into one Python breaks projects when versions clash. Make one virtual environment per project, and record versions in `requirements.txt` or `pyproject.toml`.

## Python basics in one table

| Concept | Example | Note |
|---|---|---|
| Variable | `price = 60` | No type declaration needed |
| Types | `int` 60, `float` 4.5, `str` "dosa", `bool` True, `None` | `type(x)` tells you |
| Arithmetic | `60 * 2`, `7 / 2` = 3.5, `7 // 2` = 3, `7 % 2` = 1 | `/` always gives a float |
| Comparison | `==`, `!=`, `<`, `>=` | `=` assigns, `==` compares |
| Logic | `and`, `or`, `not` | |
| f-string | `f"{item}: ₹{price}"` | The cleanest way to format text |
| Indentation | 4 spaces define a block | No `{}` braces |

## Data types and structures

> [!note] Standard definitions ([Python Tutorial](https://docs.python.org/3/tutorial/datastructures.html), [Glossary](https://docs.python.org/3/glossary.html))
> - **List:** "The most versatile is the list, which can be written as a list of comma-separated values (items) between square brackets." ([Python Tutorial: Lists](https://docs.python.org/3/tutorial/introduction.html#lists))
> - **Tuple:** "A tuple consists of a number of values separated by commas"
> - **Set:** "A set is an unordered collection with no duplicate elements."
> - **Dictionary:** "think of a dictionary as a set of key: value pairs, with the requirement that the keys are unique (within one dictionary)."
> - **Mutable:** "An object with state that is allowed to change during the course of the program." **Immutable:** "An object with a fixed value."

| | List `[]` | Tuple `()` | Dict `{k: v}` | Set `{}` |
|---|---|---|---|---|
| Ordered | Yes | Yes | Yes (insertion order) | No |
| Changeable | Yes | **No** | Yes | Yes |
| Duplicates | Allowed | Allowed | Keys unique | **No** |
| Look up by | Position `[0]` | Position | Key `["dosa"]` | Membership `in` |
| CanteenGo | Today's orders | One order `("dosa", 60, 2)` | Menu `{"dosa": 60}` | Unique items sold |

> [!example] Tested (Python 3.14)
> ```python
> # Built-in structures on made-up canteen orders.
> orders = [("dosa", 60, 2), ("idli", 40, 1), ("coffee", 50, 3), ("dosa", 60, 1)]  # list of (item, price, qty) tuples
> menu = {"dosa": 60, "idli": 40, "coffee": 50}                                     # dict: item -> price
> items_sold = {item for item, _, _ in orders}                                      # set: unique items
> revenue = sum(price * qty for _, price, qty in orders)                            # generator expression
> big = [o for o in orders if o[1] * o[2] >= 100]                                   # list comprehension
> top = sorted(orders, key=lambda o: o[1] * o[2], reverse=True)[0]                  # lambda as a sort key
> ```
> | Expression | Result |
> |---|---|
> | `sorted(items_sold)` | `['coffee', 'dosa', 'idli']` (the duplicate dosa is gone) |
> | `revenue` | `370` |
> | `big` | `[('dosa', 60, 2), ('coffee', 50, 3)]` |
> | `top` | `('coffee', 50, 3)` (₹150) |

> [!question] Did you know?
> Dictionaries are *guaranteed* to keep insertion order only since Python 3.7: "Dictionary order is guaranteed to be insertion order" ([Python docs: dict](https://docs.python.org/3/library/stdtypes.html#dict)). Older tutorials that say "dicts are unordered" are out of date.

> [!warning] Common mistake: a mutable default argument
> `def add(item, basket=[]):` creates **one** list shared by every call, so items pile up across calls. Use `basket=None`, then `if basket is None: basket = []` inside the function.

## Conditions and loops

| Tool | Use | Example |
|---|---|---|
| `if / elif / else` | Choose a path | `if wait > 15: flag = "slow"` |
| `for` | Go through items | `for item, price, qty in orders:` |
| `while` | Repeat until a condition changes | Retry an API call up to 3 times |
| `break` / `continue` | Stop the loop / skip one item | Stop at the first invalid row |
| Comprehension | Build a list in one line | `[p * 1.05 for p in prices]` |

> [!example] Tested: loop vs built-in vs NumPy (sum of 1,000,000 made-up prices; Python 3.14, NumPy 2.5.5)
> | Method | Time |
> |---|---|
> | `for` loop adding one by one | 54.0 ms |
> | `sum(prices)` | 6.0 ms |
> | `np.array(prices).sum()` | **0.94 ms** |
>
> All three give the same answer. NumPy is about 57× faster than the loop because it runs one compiled operation over the whole array; this is called **vectorization**. Exact times differ by machine; the gap is what matters.

> [!tip] ✅ Rule of thumb
> Use loops for control logic (retries, files, branching). For calculations on columns of numbers, use NumPy or pandas operations, never a Python loop over rows.

## Functions and lambdas

> [!note] Standard definition
> "Small anonymous functions can be created with the lambda keyword." ([Python Tutorial: Lambda Expressions](https://docs.python.org/3/tutorial/controlflow.html#lambda-expressions))

| | `def` function | `lambda` |
|---|---|---|
| Name | Yes | No (anonymous) |
| Body | Many statements, docstring | One expression |
| Use | Reusable logic: `clean_price(text)` | Short throwaway: `key=lambda o: o[1]`, `df["price"].apply(lambda p: p * 1.05)` |

> [!warning] Common mistake: naming a lambda
> PEP 8, Python's style guide: "Always use a def statement instead of an assignment statement that binds a lambda expression directly to an identifier" ([PEP 8](https://peps.python.org/pep-0008/)). `f = lambda x: 2*x` is wrong style; write `def f(x): return 2*x`.

## Working with files

> [!note] Standard definition
> "The so-called CSV (Comma Separated Values) format is the most common import and export format for spreadsheets and databases." ([Python docs: csv](https://docs.python.org/3/library/csv.html))

| Format | Read with | Notes |
|---|---|---|
| CSV | `pd.read_csv`, `csv` module | Plain text; every value is text until parsed |
| Excel (`.xlsx`) | `pd.read_excel` (needs `openpyxl`) | Several sheets; formatting is lost |
| JSON | `json.load`, `pd.read_json` | Nested data, API responses |
| Parquet | `pd.read_parquet` (needs `pyarrow`) | Column-based, compressed, keeps types: best for big data (an extra beyond the course) |
| Pickle | `pd.read_pickle` | Python only; see the danger box below |

> [!example] Tested: CSV with the `csv` module vs pandas (pandas 3.1.2)
> ```python
> # Write orders to CSV, then read them back two ways.
> import csv, pandas as pd
> with open("orders.csv", "w", newline="", encoding="utf-8") as f:   # `with` closes the file even on errors
>     w = csv.writer(f)
>     w.writerow(["item", "price", "qty"])
>     w.writerows(orders)
> with open("orders.csv", encoding="utf-8") as f:
>     rows = list(csv.DictReader(f))
> df = pd.read_csv("orders.csv")
> ```
> - `rows[0]` → `{'item': 'dosa', 'price': '60', 'qty': '2'}`: **every value is a string**, so you must convert it yourself.
> - `df.dtypes` → item `str`, price `int64`, qty `int64`: pandas detects the types. `df["qty"].sum()` → `7`.

> [!warning] Common mistake: no `encoding=`
> On Python 3.14 and earlier, `open()` without `encoding` uses the computer's locale setting. On many Windows machines that isn't UTF-8, so "₹" or Hindi text breaks. Python 3.15 changed this: "UTF-8 is now the default encoding, instead of the platform-dependent locale encoding (PEP 686)" ([Python docs: open](https://docs.python.org/3/library/functions.html#open)). Write `encoding="utf-8"` anyway, so the code works on every version.

> [!danger] Security risk: loading pickle files
> Python's docs: "The pickle module is not secure." Loading a pickle can run any code hidden inside it ([Python docs: pickle](https://docs.python.org/3/library/pickle.html)). Never load `.pkl` files, including saved models, from people or sites you don't trust. Share data as CSV or Parquet.

**Best practices:** use `with open(...)`; use `pathlib.Path` for paths that work on every OS; never overwrite the raw data file (save cleaned data under a new name); keep large data files out of git.

## Sources

- [Wikipedia: Data science](https://en.wikipedia.org/wiki/Data_science)
- Python docs: [Tutorial](https://docs.python.org/3/tutorial/index.html), [Data Structures](https://docs.python.org/3/tutorial/datastructures.html), [Lambda Expressions](https://docs.python.org/3/tutorial/controlflow.html#lambda-expressions), [Glossary](https://docs.python.org/3/glossary.html), [dict](https://docs.python.org/3/library/stdtypes.html#dict), [open()](https://docs.python.org/3/library/functions.html#open), [csv](https://docs.python.org/3/library/csv.html), [pickle](https://docs.python.org/3/library/pickle.html); [PEP 8](https://peps.python.org/pep-0008/)
- [jupyter.org](https://jupyter.org/), [Anaconda legal FAQ](https://www.anaconda.com/legal), [conda-forge/miniforge](https://github.com/conda-forge/miniforge)
- Code outputs: run locally on 2026-12-11 (Python 3.14.10, NumPy 2.5.5, pandas 3.1.2)
