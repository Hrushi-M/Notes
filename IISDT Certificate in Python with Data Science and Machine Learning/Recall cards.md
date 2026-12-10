---
tags:
  - meta/cards
---

# Recall cards: Certificate in Python with Data Science and Machine Learning

#flashcards/iisdt-python-ds

## [[Introduction to Python for Data Science]]

Name the stages of the data science workflow::Ask a question, collect, clean, explore and visualize, model, communicate, act.
Which library does what: NumPy, pandas, Matplotlib/seaborn, scikit-learn?::NumPy for fast arrays and maths, pandas for tables, Matplotlib and seaborn for charts, scikit-learn for machine learning.
Why is Anaconda no longer simply "free"?::Since 2020 its terms require a paid licence for organizations with more than 200 employees or contractors.
What can you use instead of Anaconda?::Miniforge (conda-forge only), uv or venv with pip, or Google Colab.
List vs tuple vs dict vs set?::List is ordered and changeable. Tuple is ordered and fixed. Dict maps unique keys to values. Set holds unique items, unordered.
Define mutable (Python glossary)::An object with state that is allowed to change during the course of the program.
Since which Python version is dict order guaranteed?::Python 3.7: dictionary order is guaranteed to be insertion order.
What is vectorization and why use it?::Running one compiled operation over a whole array instead of a Python loop. In the test, about 57 times faster than a for loop.
What is wrong with def add(item, basket=[])?::The default list is created once and shared by every call. Use basket=None and create the list inside.
Why does PEP 8 say not to write f = lambda x: 2*x?::Always use def instead of binding a lambda to a name, so the function has a real name in tracebacks.
csv.DictReader vs pd.read_csv?::DictReader gives every value as a string. read_csv detects types (int, float, str).
Why pass encoding="utf-8" to open()?::Before Python 3.15 the default is the locale encoding, which breaks text such as the rupee sign on many Windows machines.
Why is loading a pickle from the internet dangerous?::Unpickling can run arbitrary code. The pickle module is not secure.

## [[Data Manipulation with NumPy and Pandas]]

Define broadcasting (NumPy docs)::The term broadcasting describes how NumPy treats arrays with different shapes during arithmetic operations.
What is the broadcasting rule?::Compare shapes from the right. Each pair of sizes must be equal or one of them must be 1.
What does axis=1 mean in NumPy and pandas?::Work across columns, giving one result per row. axis=0 works down the rows, giving one result per column.
Define DataFrame (pandas docs)::Two-dimensional, size-mutable, potentially heterogeneous tabular data. Data structure also contains labeled axes (rows and columns).
loc vs iloc?::loc selects by label. iloc selects by integer position.
Name the three steps of group-by (pandas docs)::Splitting the data into groups, applying a function to each group independently, and combining the results into a data structure.
merge vs join vs concat?::merge matches on column values (SQL-style joins). join matches on the index. pd.concat stacks objects along an axis.
Inner vs left merge?::Inner keeps only rows that match in both tables. Left keeps every left row and fills missing matches with NaN.
How do you stop a merge from silently duplicating rows?::Pass validate="many_to_one" (or the matching option) so pandas raises a MergeError on duplicate keys.
What replaced DataFrame.append?::pd.concat([df, new_rows], ignore_index=True). append was removed in pandas 2.0.
Why does df["col"].fillna(0, inplace=True) fail in pandas 3?::Copy-on-Write makes every indexing step a copy, so the change hits a temporary copy. Write df["col"] = df["col"].fillna(0).
How do you set a single value safely in pandas 3?::Use one .loc call: df.loc[row, "col"] = value. Chained assignment like df["col"][row] = value does nothing.
What dtype do text columns have in pandas 3?::The dedicated str dtype, instead of object.
Why compute fill values from the training set only?::Using the whole dataset leaks test-set information into training.

## [[Data Visualization with Matplotlib and Seaborn]]

Matplotlib vs seaborn?::Matplotlib gives full control with more code. seaborn draws statistical charts from a DataFrame in one line and is built on Matplotlib.
Figure vs Axes vs Axis?::The Figure is the whole canvas. An Axes is one chart on it. An Axis is the x or y scale of a chart.
Why prefer fig, ax = plt.subplots() over plt.plot()?::It is clear which chart each call draws on, which matters for several charts and for reusable code.
Which chart for which question?::Trend over time: line. Compare groups: bar. Spread of values: histogram or box plot. Two numbers together: scatter. Many correlations: heatmap.
Define histogram (Wikipedia)::A visual representation of the distribution of quantitative data.
How do you read a box plot?::The box spans the 25th to 75th percentile, the line is the median, whiskers reach 1.5 times the box height, and dots beyond are possible outliers.
What does sns.barplot show by default?::The mean of each group with a 95% confidence interval error bar, not the total.
Axes-level vs figure-level seaborn functions?::Axes-level functions draw into one ax you pass. Figure-level functions (displot, catplot, relplot) create their own figure and can split it into panels with col and row.
What replaced sns.distplot?::sns.histplot (one chart) or sns.displot (figure-level). distplot is deprecated and will be removed in seaborn 0.14.
How do you set a palette without the hue deprecation warning?::Assign the x variable to hue and set legend=False, e.g. sns.boxplot(data=df, x="item", y="wait_min", hue="item", legend=False).
sns.set vs sns.set_theme?::sns.set is only an alias. sns.set_theme is the preferred interface.
What does Anscombe's quartet show?::Four datasets with nearly identical summary statistics look completely different when plotted, so always plot your data.

## [[Exploratory Data Analysis (EDA)]]

Define EDA (NIST)::An approach/philosophy for data analysis that employs a variety of techniques (mostly graphical) to maximize insight into a data set, uncover underlying structure, extract important variables, detect outliers and anomalies, test underlying assumptions and develop parsimonious models.
Name the EDA steps in order::Understand (shape, types), clean (missing, duplicates, errors), univariate, bivariate, multivariate, feature engineering and scaling, write down findings.
Mean vs median with outliers?::The mean is pulled by outliers. The median barely moves, so it is robust.
What does skewness greater than 0 mean?::A long right tail: a few large values pull the mean above the median.
State the IQR outlier rule::A point is an outlier if it lies below Q1 minus 1.5 times the IQR or above Q3 plus 1.5 times the IQR.
Why can the z-score miss outliers?::It uses the mean and standard deviation, which the outliers themselves inflate.
When should you keep an outlier?::When it is real (a rare but genuine event). Remove only values you can explain as errors, and record what you removed.
Why does correlation not imply causation?::A third factor may drive both variables, or the association may be chance. Only an experiment shows cause and effect.
Why can a big difference between groups be meaningless?::Small groups produce large differences by chance. Check how many rows are behind each mean.
Define multicollinearity (Wikipedia)::A situation where the predictors in a regression model are linearly dependent.
One-hot vs label encoding?::One-hot makes one 0/1 column per category, for unordered categories. Label encoding gives integer codes, only for genuinely ordered categories.
Min-max scaling vs standardization?::Min-max maps to the range 0 to 1 and is hurt by outliers. Standardization (z-score) gives mean 0 and std 1.
Why fit scalers on the training set only?::Using the whole dataset leaks test information and makes test scores look better than real life.
What replaced pandas-profiling?::ydata-profiling. pandas-profiling is deprecated.

## [[Introduction to Machine Learning with Scikit-Learn]]

Define machine learning (Google ML Glossary)::A program or system that trains a model from input data. The trained model can make useful predictions from new (never-before-seen) data drawn from the same distribution as the one used to train the model.
Feature vs label?::A feature is an input variable to the model. The label is the answer the model learns to predict.
Define estimator (scikit-learn Glossary)::An object which manages the estimation and decoding of a model.
fit vs predict vs transform?::fit learns from training data. predict outputs predictions from a model. transform changes data using what a preprocessor learned in fit.
Parameter vs hyperparameter?::Parameters are learned by fit (coefficients, splits). Hyperparameters are chosen before training (n_estimators, max_depth).
What do random_state and stratify do in train_test_split?::random_state makes the split repeatable. stratify=y keeps class proportions equal in train and test.
Why must the test set stay untouched?::It is the only honest estimate of performance on new data. Scoring on training data shows memorisation, not generalization.
Regression vs classification?::Regression predicts a number (wait minutes). Classification predicts a category (low rating yes or no).
MAE vs RMSE vs R squared?::MAE is the average absolute error. RMSE is in the same units but punishes large errors more. R squared is the share of variation explained (0 means no better than the mean).
Why compare against a baseline model?::It shows whether the model learned anything real. DummyRegressor predicts the mean; a useful model must beat it.
Define data leakage (scikit-learn Glossary)::A problem in cross validation where generalization performance can be over-estimated since knowledge of the test data was inadvertently included in training a model.
How does a Pipeline prevent data leakage?::fit learns scaling and encoding from the training set only, then applies them unchanged to the test set.
Is logistic regression for regression?::No. It is a classification model: it predicts a probability and a threshold turns it into a class.
How do you compute RMSE in current scikit-learn?::root_mean_squared_error(y_true, y_pred). The old mean_squared_error(..., squared=False) raises a TypeError.

## [[Supervised Learning Techniques]]

Define logistic regression (Google ML Glossary)::A type of regression model that predicts a probability.
Who should choose the classification threshold, and how?::The business, based on the cost of each mistake. Lowering it from 0.5 to 0.3 raised recall from 4 to 7 of 9 unhappy customers, at the cost of more false alarms.
Define decision tree (Google ML Glossary)::A supervised learning model composed of a set of conditions and leaves organized hierarchically.
How do you stop a decision tree from overfitting?::Limit max_depth, min_samples_leaf or min_samples_split, or prune with ccp_alpha.
Define bagging (Google ML Glossary)::A method to train an ensemble where each constituent model trains on a random subset of training examples sampled with replacement.
Random forest vs gradient boosting?::A random forest trains trees independently on random samples and votes. Boosting trains trees one after another, each fixing the previous ones' errors.
What do C and gamma control in an RBF SVM?::C: small means a wide, tolerant margin; large means fitting the training data hard. gamma: small means a smooth boundary; large means a wiggly one.
Why must you scale features for SVM and k-NN?::Both measure distances, so large-unit features dominate the rest.
What replaces SVC(probability=True)?::CalibratedClassifierCV(SVC(), ensemble=False). The parameter was deprecated in scikit-learn 1.9. For ROC-AUC you can use decision_function scores.
Why use StratifiedKFold for classification?::It keeps the class proportions the same in every fold, which matters for rare classes.
Which splitter for time-ordered data?::TimeSeriesSplit. Always train on the past and test on the future.
GridSearchCV vs RandomizedSearchCV?::Grid tries every combination (exhaustive, slow). Randomized samples a fixed number of combinations (faster with many hyperparameters).
Why was accuracy useless for the unhappy-customer model?::With 12.8% positives, always predicting happy scores 0.87 accuracy and catches nobody.
What is MCC?::The Matthews correlation coefficient: a correlation between predicted and true binary labels, from -1 to 1 (0 is chance). It stays honest on imbalanced data.
Underfitting vs overfitting?::Underfitting gives low training and validation scores (high bias). Overfitting gives a very high training score and a much lower validation score (high variance).
