---
tags:
  - machine-learning
  - scikit-learn
  - data-science
  - course/iisdt-python-ds
aliases:
  - Intro to ML with scikit-learn
  - IISDT Data Science Module 5
source: "IISDT - Certificate in Python with Data Science and Machine Learning, Module 5"
module: 5
created: 2026-12-11
---

# Introduction to Machine Learning with Scikit-Learn

What machine learning is, how scikit-learn's consistent API works (`fit`, `predict`, `transform`), the standard workflow from split to evaluation, regression vs classification, how to measure each, and a first real model that predicts canteen wait times.

**Previous:** [[Exploratory Data Analysis (EDA)]] · **Next:** [[Supervised Learning Techniques]]

> [!abstract] At a glance
> - ML learns patterns from examples instead of hand-written rules. Three kinds: **supervised** (with labels), **unsupervised** (without), **reinforcement** (rewards).
> - scikit-learn: every model is an **estimator** with `fit()`, then `predict()`; preprocessors are **transformers** with `transform()`.
> - Workflow: **split → preprocess → fit → predict → evaluate → improve**. Always compare against a **baseline**.
> - **Regression** predicts a number (MAE, RMSE, R²). **Classification** predicts a category (accuracy, precision, recall, F1, ROC-AUC).
> - Put preprocessing and model in one **Pipeline**, so test data never leaks into training.

```mermaid
flowchart LR
  D[Clean data from EDA]:::key --> S[train_test_split]
  S --> TR[Training set]
  S --> TE[Test set: locked away]:::warn
  TR --> P[Pipeline.fit: scale, encode, model]
  P --> PR[predict on test set]
  TE --> PR
  PR --> E[Evaluate vs baseline]
  E -. tune and retry .-> P
  E --> DEP[Use on new data]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!example] Running example: CanteenGo's sales data (made up)
> After [[Exploratory Data Analysis (EDA)]], CanteenGo wants to tell students "your order will take about 14 minutes" at checkout. That is a **regression** problem: predict `wait_min` from the queue, the item and the time.

---

## Machine learning in one page

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Machine learning:** "A program or system that trains a model from input data. The trained model can make useful predictions from new (never-before-seen) data drawn from the same distribution as the one used to train the model."
> - **Feature:** "An input variable to a machine learning model." **Label:** "In supervised machine learning, the "answer" or "result" portion of an example."
> - **Generalization:** "A model's ability to make correct predictions on new, previously unseen data."

| Type | Data | CanteenGo example | scikit-learn |
|---|---|---|---|
| Supervised: regression | Features + numeric label | Predict wait minutes | `LinearRegression`, `RandomForestRegressor` |
| Supervised: classification | Features + category label | Will this order get a low rating? | `LogisticRegression`, `RandomForestClassifier` |
| Unsupervised | Features only | Group students by ordering habits | `KMeans`, `PCA` |
| Reinforcement | Actions + rewards | Not in scikit-learn | See [[Machine Learning and AI for Chatbots]] |

> [!warning] Common mistake: garbage in, garbage out
> A model can only be as good as its data. The two impossible wait times found in EDA, missing ratings, or a dataset from exam week only would all be learned faithfully. Clean first ([[Exploratory Data Analysis (EDA)]]).

## The scikit-learn API

> [!note] Standard definitions ([scikit-learn Glossary](https://scikit-learn.org/stable/glossary.html))
> - **Estimator:** "An object which manages the estimation and decoding of a model."
> - **Transformer:** "An estimator supporting transform and/or fit_transform."
> - **predict:** "Makes a prediction for each sample, usually only taking X as input"
> - **Data leakage:** "A problem in cross validation where generalization performance can be over-estimated since knowledge of the test data was inadvertently included in training a model."

> [!success] In simple words
> Every scikit-learn object works the same way. `fit(X, y)` learns from data; a model then `predict`s, and a preprocessor `transform`s. Learn the pattern once and every algorithm, from linear regression to random forests, is used identically.

| Method | Who has it | What it does |
|---|---|---|
| `fit(X, y)` | Everything | Learn from training data (`X` = features table, `y` = labels) |
| `predict(X)` | Models | Output predictions |
| `predict_proba(X)` | Most classifiers | Output class probabilities |
| `transform(X)` | Preprocessors (`StandardScaler`, `OneHotEncoder`) | Change the data using what `fit` learned |
| `fit_transform(X)` | Preprocessors | Both in one step: **training data only** |
| `score(X, y)` | Models | Default metric (R² for regression, accuracy for classification) |

**Hyperparameters** are the settings you choose before training (`n_estimators=200`, `max_depth=5`). **Parameters** are what `fit` learns (coefficients, tree splits). Google's glossary: hyperparameters are "The variables that you or a hyperparameter tuning service adjust during successive runs of training a model." Tuning them is in [[Supervised Learning Techniques]].

## Splitting the data

```python
# Hold back 20% of rows as the test set; random_state makes the split repeatable.
from sklearn.model_selection import train_test_split
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
```

| Argument | Meaning |
|---|---|
| `test_size=0.2` | 20% for testing (common: 0.2–0.3) |
| `random_state=42` | Same split every run, so results are reproducible |
| `stratify=y` | Classification: keep class proportions equal in both parts |
| `shuffle=False` | Time series: test on the *latest* data, never the past |

> [!warning] Common mistake: evaluating on training data
> A model scored on data it trained on looks great and tells you nothing. A decision tree can score 100% on training data and fail on new orders. Only the test score estimates real performance.

## Regression vs classification

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Linear regression:** a model in which "The model is a linear model" and "The prediction is a floating-point value."
> - **Logistic regression:** "A type of regression model that predicts a probability."

| | Regression | Classification |
|---|---|---|
| Predicts | A number | A category |
| CanteenGo | Wait = 14.2 min | Low rating: yes / no |
| Metrics | MAE, RMSE, R² | Accuracy, precision, recall, F1, ROC-AUC |
| First models | Linear regression, decision tree, random forest | Logistic regression, decision tree, random forest |

> [!warning] Common mistake: the name "logistic regression"
> Despite the name, logistic regression is a **classification** model. It predicts a probability, and a threshold (usually 0.5) turns that into a class.

### Regression metrics

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **MAE:** "The average loss per example when L1 loss is used" (the average absolute error).
> - **RMSE:** "The square root of the Mean Squared Error."
> - **R-squared:** "A regression metric indicating how much variation in a label is due to an individual feature or to a feature set."

| Metric | Read as | Punishes big errors? |
|---|---|---|
| MAE | "Off by X minutes on average" | No: every minute counts the same |
| RMSE | Same units, but large misses count more | Yes |
| R² | Share of the variation explained: 1 = perfect, 0 = no better than the mean, below 0 = worse | |

### Classification metrics

Covered with a worked confusion matrix in [[Machine Learning and AI for Chatbots]]: **accuracy**, **precision** (how many alarms were real), **recall** (how many real cases were caught), **F1** (their balance). Two more:

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **ROC curve:** "A graph of true positive rate versus false positive rate for different classification thresholds in binary classification."
> - **AUC:** "A number between 0.0 and 1.0 representing a binary classification model's ability to separate positive classes from negative classes."

| Situation | Watch |
|---|---|
| Missing a positive is costly (disease, fraud) | **Recall** |
| A false alarm is costly (spam filter deleting real mail) | **Precision** |
| Classes are imbalanced | F1, PR-AUC, per-class recall: **not** accuracy |
| Comparing models across all thresholds | ROC-AUC |

## A first real model: predicting wait time

> [!example] Tested: baseline vs linear regression vs random forest (scikit-learn 1.10.0)
> ```python
> # Predict wait minutes from queue length, item, rush hour and quantity.
> from sklearn.compose import ColumnTransformer
> from sklearn.dummy import DummyRegressor
> from sklearn.ensemble import RandomForestRegressor
> from sklearn.linear_model import LinearRegression
> from sklearn.metrics import mean_absolute_error, root_mean_squared_error, r2_score
> from sklearn.pipeline import make_pipeline
> from sklearn.preprocessing import OneHotEncoder, StandardScaler
>
> X, y = df[["queue_len", "item", "rush_hour", "qty"]], df["wait_min"]   # 298 orders after EDA cleaning
> X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
> prep = ColumnTransformer([("num", StandardScaler(), ["queue_len", "rush_hour", "qty"]),
>                           ("cat", OneHotEncoder(handle_unknown="ignore"), ["item"])])
> models = {"baseline": DummyRegressor(),                                   # always predicts the training mean
>           "linear": make_pipeline(prep, LinearRegression()),
>           "forest": make_pipeline(prep, RandomForestRegressor(n_estimators=200, random_state=42))}
> for name, model in models.items():
>     pred = model.fit(X_train, y_train).predict(X_test)
>     print(name, mean_absolute_error(y_test, pred), root_mean_squared_error(y_test, pred), r2_score(y_test, pred))
> ```
> | Model (60 test orders) | MAE (min) | RMSE (min) | R² |
> |---|---|---|---|
> | Baseline: always predict the mean | 4.23 | 5.23 | −0.01 |
> | **Linear regression** | **1.29** | **1.60** | **0.91** |
> | Random forest | 1.58 | 1.92 | 0.86 |
>
> **What it shows:**
> - Both models cut the error from about 4.2 to under 1.6 minutes; the baseline proves the models learned something real.
> - The **simpler model won**. The data was generated with a straight-line rule, which linear regression can represent exactly. Complex models aren't automatically better; try simple first.
> - The linear model **recovered the hidden rule**: 4.84 minutes per standard deviation of queue (about 4 people), so roughly 1.2 minutes per person, which is exactly the rule in the generator. Pav bhaji vs coffee: +3.36 vs −2.63, a 6-minute gap, matching their prep times (8 and 2 minutes).
> - `rush_hour` got a coefficient of about 0.02: the queue length already carries that information (see multicollinearity in [[Exploratory Data Analysis (EDA)]]).
> - Two new orders: pav bhaji with 12 people waiting at a rush hour → 24.6 min (linear) / 23.9 (forest); coffee with 2 waiting → 6.5 / 7.2.

> [!tip] ✅ Why the Pipeline matters
> `make_pipeline(prep, model)` makes `fit` learn the scaler's mean and the encoder's categories from the **training set only**, then apply them to the test set. Preprocessing the whole dataset first is the most common source of the **data leakage** defined above. `handle_unknown="ignore"` also stops the model from crashing when a new menu item appears.

> [!warning] Common mistake in older tutorials: `mean_squared_error(..., squared=False)`
> Many tutorials compute RMSE this way. Tested on scikit-learn 1.10.0, it raises `TypeError: got an unexpected keyword argument 'squared'`. Use `root_mean_squared_error(y_test, pred)`. (The course doesn't use the old form; it's here because you will meet it online.)

## The first algorithms at a glance

| Algorithm | Idea | Strength | Weakness |
|---|---|---|---|
| Linear regression | Best straight line (plane) through the data | Fast, explainable coefficients | Misses curves unless you add features |
| Logistic regression | Linear score → sigmoid → probability | Fast, gives probabilities, a strong baseline | Linear decision boundary |
| Decision tree | A flowchart of yes/no questions | Easy to explain, no scaling needed | Overfits easily |
| Random forest | Many trees on random samples, voting | Accurate, robust, feature importances | Slower, less explainable |
| k-means (unsupervised) | Group points around k centres | Simple clustering | You must choose k; assumes round clusters |

Details, tuning and cross-validation are in [[Supervised Learning Techniques]].

> [!question] Did you know?
> scikit-learn's own docs include a flowchart for choosing an estimator ("Choosing the right estimator"), sorted by data size and problem type. It's a good first stop when you don't know which model to try (not re-checked here).

## Sources

- [Google Machine Learning Glossary](https://developers.google.com/machine-learning/glossary): machine learning, feature, label, generalization, hyperparameter, linear regression, logistic regression, MAE, RMSE, R-squared, ROC curve, AUC
- [scikit-learn Glossary](https://scikit-learn.org/stable/glossary.html): estimator, transformer, predict, data leakage
- Code outputs: run locally on 2026-12-11 (scikit-learn 1.10.0, pandas 3.1.2), using the dataset code in [[Data Visualization with Matplotlib and Seaborn]]
