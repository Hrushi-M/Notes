---
tags:
  - machine-learning
  - supervised-learning
  - scikit-learn
  - course/iisdt-python-ds
aliases:
  - Supervised Learning
  - IISDT Data Science Module 6
source: "IISDT - Certificate in Python with Data Science and Machine Learning, Module 6"
module: 6
created: 2026-12-11
---

# Supervised Learning Techniques

The main supervised algorithms: linear and logistic regression, decision trees, random forests, SVMs, plus k-NN, Naive Bayes and gradient boosting. Then how to compare them honestly (cross-validation), tune them (GridSearchCV), and pick the right metric, especially with imbalanced classes.

**Previous:** [[Introduction to Machine Learning with Scikit-Learn]]

> [!abstract] At a glance
> - **Linear / logistic regression**: fast, explainable baselines. **Decision tree**: readable, but overfits. **Random forest**: many trees voting, robust. **SVM**: maximum-margin boundary; needs scaling. **Gradient boosting**: often the strongest on tables.
> - Compare models with **k-fold cross-validation** (stratified for classification), never a single lucky split.
> - Tune hyperparameters with **GridSearchCV** (every combination) or **RandomizedSearchCV** (a sample), inside a Pipeline.
> - With imbalanced classes, **accuracy lies**: use recall, precision, F1, MCC or ROC-AUC, and move the **threshold** to match the cost of mistakes.
> - Overfitting vs underfitting is the **bias–variance trade-off**: tune model complexity on validation scores.

```mermaid
flowchart LR
  D[Training set]:::key --> CV[Stratified k-fold CV]
  CV --> M1[Logistic regression]
  CV --> M2[Random forest]
  CV --> M3[SVM]
  CV --> M4[Gradient boosting]
  M1 --> PICK{Best CV score?}
  M2 --> PICK
  M3 --> PICK
  M4 --> PICK
  PICK --> GS[GridSearchCV: tune it]
  GS --> T[Score once on the test set]:::warn
  T --> USE[Deploy and monitor]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!example] Running example: spotting unhappy customers (made-up data)
> CanteenGo wants to flag orders likely to get a rating of 2 or lower **at the moment the order is placed**, so staff can apologise or offer a free chai. Features known at order time: queue length, hour, item, quantity, payment. Of 274 rated orders, **35 (12.8%) are unhappy**: an imbalanced problem. All numbers below come from one tested script (scikit-learn 1.10.0) on the dataset from [[Data Visualization with Matplotlib and Seaborn]].

---

## Linear regression

> [!note] Standard definition
> **Linear regression:** a model in which "The model is a linear model" and "The prediction is a floating-point value." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#linear-regression))

> [!success] In simple words
> Fit the best straight line (or flat plane, with many features): prediction = intercept + weight₁·feature₁ + weight₂·feature₂ + … "Best" means the smallest squared errors.

| | Simple | Multiple |
|---|---|---|
| Features | One | Several |
| CanteenGo | wait ≈ a + b·queue | wait ≈ a + b·queue + c·(item is pav bhaji) + … |

Worked, tested example: [[Introduction to Machine Learning with Scikit-Learn]] (R² 0.91, and the model recovered about 1.2 minutes per person in the queue).

**Assumptions** (standard textbook list): a linear relationship, independent errors, constant error spread (homoscedasticity), roughly normal errors, and no strong multicollinearity. Check them by plotting residuals (actual − predicted) against predictions: you want a shapeless cloud.

**Regularization** shrinks the weights to fight overfitting. Google's glossary: "Any mechanism that reduces overfitting." **Ridge** (L2) shrinks all weights; **Lasso** (L1) can push some exactly to zero, which also selects features.

## Logistic regression

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Logistic regression:** "A type of regression model that predicts a probability."
> - **Sigmoid function:** "A mathematical function that "squishes" an input value into a constrained range, typically 0 to 1"
> - **Classification threshold:** "a number between 0 and 1 that converts the raw output of a logistic regression model into a prediction of either the positive class or the negative class."

> [!success] In simple words
> Compute a linear score, squash it through the sigmoid into a probability (0–1), then compare it with a threshold: above it means "unhappy".

> [!example] Tested: what the model learned (scaled features)
> | Feature | Coefficient | Meaning |
> |---|---|---|
> | queue_len | **+1.36** | Longer queue → much more likely unhappy |
> | item = pav bhaji | +1.12 | Slowest item → riskier |
> | item = coffee | −0.66 | Fast item → safer |
> | payment = UPI / cash | +0.34 / −0.36 | **Noise**: payment is random in this data, yet it got non-zero weights. Small data makes models learn chance patterns too |

> [!example] Tested: moving the threshold (9 unhappy orders in the test set)
> | Threshold | Unhappy caught (recall) | False alarms |
> |---|---|---|
> | 0.5 (default) | 4 of 9 (0.44) | 1 |
> | **0.3** | **7 of 9 (0.78)** | 9 |
>
> A free chai costs little and a lost customer costs a lot, so CanteenGo should use the lower threshold. **The threshold is a business decision, not a model setting.**

![[iisdt-ds-m6-overfitting-threshold.png]]
*Left: decision-tree depth vs score. Right: precision and recall at every threshold (cross-validated on the training set). Rendered with scikit-learn 1.10.0 and Matplotlib 3.11.2.*

## Decision trees

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Decision tree:** "A supervised learning model composed of a set of conditions and leaves organized hierarchically."
> - **Gini impurity:** "A metric similar to entropy. Splitters use values derived from either gini impurity or entropy to compose conditions for classification decision trees."

> [!success] In simple words
> A flowchart of yes/no questions: *Queue > 10? → Item is pav bhaji? → unhappy*. At each step the tree picks the question that best separates the classes, meaning it makes each side as "pure" (one class) as possible.

> [!example] Tested: an unlimited tree memorises
> | Tree | Training accuracy | Test accuracy |
> |---|---|---|
> | No depth limit | **1.00** | 0.80 |
> | `max_depth=3` | 0.90 | **0.87** |
>
> The left chart shows the same story with ROC-AUC: the training score climbs to 1.00 as depth grows, while the cross-validation score peaks at **depth 3 (0.68)** and then falls. That gap is **overfitting**.

**Controls against overfitting (pruning):** `max_depth`, `min_samples_leaf`, `min_samples_split`, and cost-complexity pruning with `ccp_alpha`. Trees need no scaling, and `sklearn.tree.plot_tree` draws the learned flowchart.

## Random forests and other ensembles

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Ensemble:** "A collection of models trained independently whose predictions are averaged or aggregated."
> - **Bagging:** "A method to train an ensemble where each constituent model trains on a random subset of training examples sampled with replacement. For example, a random forest is a collection of decision trees trained with bagging."
> - **Gradient boosted trees:** "A type of decision forest in which: Training relies on gradient boosting. The weak model is a decision tree."

> [!success] In simple words
> **Random forest:** hundreds of trees, each trained on a random sample of rows and considering a random subset of features at each split, then a vote. Individual trees overfit in different ways, and voting cancels much of it out. **Boosting** builds trees one after another, each fixing the previous ones' mistakes.

| Hyperparameter | Effect |
|---|---|
| `n_estimators` | More trees → more stable (slower; rarely hurts accuracy) |
| `max_depth`, `min_samples_leaf` | Limit each tree's complexity |
| `max_features` | Features considered per split: more randomness → less correlated trees |
| `class_weight="balanced"` | Weights the rare class higher, for imbalanced data |

`model.feature_importances_` ranks features (in Google's words, "A set of scores that indicates the relative importance of each feature to the model"). Impurity-based importances favour features with many distinct values; `sklearn.inspection.permutation_importance` is more reliable.

> [!tip] ✅ Better alternative for tabular data: gradient boosting
> The course mentions GBM only briefly. In practice, **gradient boosting** libraries are a common first choice for tables: scikit-learn's built-in `HistGradientBoostingClassifier` (fast, handles missing values natively), **XGBoost**, **LightGBM** and **CatBoost**. On this tiny dataset it didn't win (see the comparison below); with thousands of rows it usually does well. That last claim is from general practice, not tested here.

## Support vector machines (SVM)

> [!note] Standard definitions
> - "a support vector machine (SVM) or support vector network is a supervised max-margin model with associated learning algorithms that analyze data for classification and regression analysis." ([Wikipedia: Support vector machine](https://en.wikipedia.org/wiki/Support_vector_machine))
> - **Kernel SVM:** "A classification algorithm that seeks to maximize the margin between positive and negative classes by mapping input data vectors to a higher dimensional space." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#kernel-support-vector-machines-ksvms))

> [!success] In simple words
> An SVM draws the boundary with the **widest possible gap** (margin) between classes. The points touching the gap are the **support vectors**. A **kernel** lets it draw curved boundaries by implicitly working in a higher-dimensional space.

| Hyperparameter | Small value | Large value |
|---|---|---|
| `C` | Wide margin, tolerates mistakes (simpler) | Narrow margin, fits training data hard (overfit risk) |
| `gamma` (RBF kernel) | Smooth, broad boundary | Wiggly boundary around single points |
| `kernel` | `"linear"` for many features (text) | `"rbf"` (default) for curved patterns |

> [!warning] Common mistakes with SVMs
> - **No scaling:** SVMs measure distances, so unscaled features (rupees vs counts) break them. Always put `StandardScaler` in the pipeline.
> - **`SVC(probability=True)`** appears in many tutorials. Tested on scikit-learn 1.10.0: "The `probability` parameter was deprecated in 1.9 and will be removed in version 1.11. Use `CalibratedClassifierCV(SVC(), ensemble=False)` instead". For ROC-AUC, `svc.decision_function(X)` scores work without probabilities. (The course doesn't use this parameter; it's here because you'll meet it online.)

## k-NN and Naive Bayes (briefly)

> [!note] Standard definitions (Wikipedia: [k-nearest neighbors](https://en.wikipedia.org/wiki/K-nearest_neighbors_algorithm), [Naive Bayes classifier](https://en.wikipedia.org/wiki/Naive_Bayes_classifier))
> - k-NN "is a non-parametric supervised learning method that assigns weightage only to the k nearest neighbors of an entity in making a decision about the entity."
> - Naive Bayes classifiers are "a family of "probabilistic classifiers" which assume that the features are conditionally independent, given the target class."

| | k-NN | Naive Bayes |
|---|---|---|
| Idea | Copy the label of the k most similar past orders | Multiply per-feature probabilities |
| Training | None (stores the data) | Very fast |
| Good for | Small data, a simple baseline | Text classification (spam), quick baselines |
| Watch | Needs scaling; slow to predict on big data | The independence assumption is rarely true, but it often works anyway |

## Comparing models with cross-validation

> [!note] Standard definitions
> - **Cross-validation:** "A mechanism for estimating how well a model would generalize to new data by testing the model against one or more non-overlapping data subsets withheld from the training set." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#cross-validation))
> - **k-fold:** "the number of equal groups you divide a dataset's examples into; that is, you train and test your model k times." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#k-fold-cross-validation))

```mermaid
flowchart TB
  subgraph Fold1[Round 1]
    a1[Test]:::warn --- a2[Train] --- a3[Train] --- a4[Train] --- a5[Train]
  end
  subgraph Fold2[Round 2]
    b1[Train] --- b2[Test]:::warn --- b3[Train] --- b4[Train] --- b5[Train]
  end
  Fold1 --> Fold2 --> MORE[... rounds 3 to 5] --> AVG[Average the 5 scores, report mean and spread]:::ok
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

| Splitter | Use when |
|---|---|
| `KFold` | Regression, plenty of data |
| `StratifiedKFold` | **Classification**: keeps the 12.8% unhappy share in every fold |
| `LeaveOneOut` | Tiny datasets (one round per row; slow) |
| `TimeSeriesSplit` | Time-ordered data: always train on the past, test on the future |
| `GroupKFold` | Several rows per student: keeps one student's orders in one fold |
| Nested CV | Tuning *and* estimating performance without bias (CV inside CV) |

> [!example] Tested: 5-fold stratified CV on the training set (205 orders, 26 unhappy)
> | Model | CV accuracy | CV F1 (unhappy) |
> |---|---|---|
> | Baseline: always "happy" | **0.87** | **0.00** |
> | Logistic regression | 0.88 | **0.34** ± 0.18 |
> | k-NN (k = 5) | 0.87 | 0.17 ± 0.14 |
> | Decision tree (no limit) | 0.79 | 0.21 ± 0.14 |
> | Random forest | 0.85 | 0.21 ± 0.18 |
> | SVM (RBF, defaults) | 0.87 | 0.06 ± 0.11 |
> | Hist gradient boosting | 0.85 | 0.25 ± 0.21 |
>
> - **Accuracy is useless here:** the do-nothing baseline scores 0.87, as well as almost every model, and never catches an unhappy customer. F1 tells the real story.
> - The simple **logistic regression leads** before tuning.
> - The **± spread is huge** (only 26 unhappy orders in training), so the differences between models are not reliable. More data matters more than a fancier algorithm here.

## Tuning hyperparameters

> [!note] Standard definitions (scikit-learn docstrings)
> - **GridSearchCV:** "Exhaustive search over specified parameter values for an estimator."
> - **RandomizedSearchCV:** "Randomized search on hyper parameters."

> [!example] Tested: GridSearchCV on the SVM
> ```python
> # Tune C, gamma and class_weight for an SVM inside a pipeline, scored by F1 with stratified 5-fold CV.
> grid = GridSearchCV(make_pipeline(prep, SVC(random_state=42)),
>                     {"svc__C": [0.1, 1, 10], "svc__gamma": ["scale", 0.1, 1],
>                      "svc__class_weight": [None, "balanced"]},
>                     cv=StratifiedKFold(n_splits=5, shuffle=True, random_state=42), scoring="f1")
> grid.fit(X_train, y_train)
> ```
> - 3 × 3 × 2 = **18 combinations × 5 folds = 90 fits**. Grid size multiplies fast.
> - Best: `C=1, gamma=0.1, class_weight="balanced"` → CV F1 **0.46** (from 0.06 with defaults). `class_weight="balanced"` mattered most.
> - **Final, one-time test-set score** (69 orders, 9 unhappy): recall **0.67** (6 of 9 caught), precision 0.27 (16 false alarms), F1 0.39, MCC 0.29, ROC-AUC 0.82.
>
> Step names in the grid (`svc__C`) are the pipeline step name, two underscores, then the parameter.

| Method | How | Use when |
|---|---|---|
| GridSearchCV | Every combination | Few hyperparameters with few values |
| RandomizedSearchCV | A fixed number of random combinations | Many hyperparameters; usually finds a good region much faster |
| Bayesian optimization (e.g. **Optuna**) | Learns which regions look promising | Expensive models. Extra beyond the course ([optuna/optuna](https://github.com/optuna/optuna), active Dec 2026) |

> [!warning] Common mistake: tuning on the test set
> If you try settings and keep whichever scores best on the test set, the test set becomes training data and its score is no longer honest. Tune with CV on the training set; touch the test set **once** at the end.

## Choosing the metric

> [!note] Standard definition
> In machine learning, the phi coefficient "is known as the Matthews correlation coefficient (MCC)", "a measure of association between two binary variables" ([Wikipedia: Phi coefficient](https://en.wikipedia.org/wiki/Phi_coefficient)). It ranges from −1 to +1, where 0 = no better than chance, and it stays honest on imbalanced data.

| Problem | Metric |
|---|---|
| Balanced classes, equal costs | Accuracy |
| Missing a positive is costly (fraud, disease, unhappy customer) | Recall (then choose the threshold) |
| False alarms are costly | Precision |
| Imbalanced, one summary number | F1, MCC, PR-AUC |
| Ranking quality across all thresholds | ROC-AUC |
| Regression | MAE (easy to explain), RMSE (punishes big misses) |

## Bias–variance trade-off

> [!note] Standard definition
> "the bias–variance tradeoff describes the relationship between a model's complexity, the accuracy of its predictions, and how well it can make predictions on previously unseen data that were not used to train the model." ([Wikipedia](https://en.wikipedia.org/wiki/Bias%E2%80%93variance_tradeoff))

| | Underfitting (high bias) | Good fit | Overfitting (high variance) |
|---|---|---|---|
| Training score | Low | High | Very high (1.00) |
| Validation score | Low | High | Much lower |
| CanteenGo tree | depth 1 (CV AUC 0.65) | depth 3 (0.68) | depth 12 (train 1.00, CV 0.57) |
| Fix | More features, a more complex model | Keep it | More data, regularization, pruning, ensembles |

> [!danger] Ethics: proxies and fairness
> The course's housing-price case study is a reminder that features can be stand-ins for protected traits: a postcode can stand in for caste, religion or income. Before deploying, compare error rates across groups (Fairlearn's `MetricFrame`, from [[Machine Learning and AI for Chatbots]]), remove proxy features where the decision affects people, and document what the model must not be used for.

## Sources

- [Google Machine Learning Glossary](https://developers.google.com/machine-learning/glossary): linear and logistic regression, sigmoid, classification threshold, regularization, decision tree, Gini impurity, ensemble, bagging, gradient boosted trees, kernel SVM, feature importances, cross-validation, k-fold
- Wikipedia: [Support vector machine](https://en.wikipedia.org/wiki/Support_vector_machine), [k-nearest neighbors](https://en.wikipedia.org/wiki/K-nearest_neighbors_algorithm), [Naive Bayes classifier](https://en.wikipedia.org/wiki/Naive_Bayes_classifier), [Phi coefficient](https://en.wikipedia.org/wiki/Phi_coefficient), [Bias–variance tradeoff](https://en.wikipedia.org/wiki/Bias%E2%80%93variance_tradeoff)
- scikit-learn 1.10.0 docstrings: GridSearchCV, RandomizedSearchCV; the `SVC(probability=True)` deprecation warning
- [optuna/optuna](https://github.com/optuna/optuna)
- Code outputs: run locally on 2026-12-11 (scikit-learn 1.10.0, pandas 3.1.2, Matplotlib 3.11.2)
