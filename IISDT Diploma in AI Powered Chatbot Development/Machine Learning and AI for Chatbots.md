---
tags:
  - ai
  - machine-learning
  - chatbots
  - course/iisdt-ai-chatbot
aliases:
  - ML for Chatbots
  - IISDT Chatbot Module 3
source: "IISDT - Diploma in AI Powered Chatbot Development, Module 3"
module: 3
created: 2026-12-11
---

# Machine Learning and AI for Chatbots

How chatbots learn: the three kinds of machine learning, the training pipeline, how to measure a model, neural networks and transformers, reinforcement learning and RLHF, fine-tuning, data augmentation, bias, and generative chatbots.

**Previous:** [[Fundamentals of Natural Language Processing (NLP)]] · **Next:** [[Chatbot Frameworks and Platforms]]

> [!abstract] At a glance
> - **Supervised** learning trains intent and entity models from labelled examples. **Unsupervised** learning finds new intents in unlabelled chat logs. **Reinforcement** learning improves replies from rewards; **RLHF** is how ChatGPT-style models were aligned.
> - Pipeline: collect → label → split → train → **evaluate on unseen data** → deploy → monitor → retrain.
> - Judge a classifier with the **confusion matrix**, **precision**, **recall** and **F1**, not accuracy alone.
> - Adapting a big model, cheapest first: **prompting** → **RAG** → **fine-tuning** (LoRA makes it cheap).
> - Outdated code in the course: `load_metric`, `evaluation_strategy`, `import gym`, `openai.ChatCompletion`.

```mermaid
flowchart TB
  ML[Machine learning]:::key --> S[Supervised: labelled data]
  ML --> U[Unsupervised: unlabelled data]
  ML --> R[Reinforcement: rewards]
  S --> S1[Intent classification, NER, sentiment]:::ok
  U --> U1[Cluster chat logs to find new intents]:::ok
  R --> R1[Choose better replies, RLHF]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo's chatbot (made up)
> CanteenGo's bot needs three intents: `place_order`, `track_order` and `hours`. This note trains a real classifier for them.

---

## Three kinds of learning

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Supervised machine learning:** "Training a model from features and their corresponding labels."
> - **Unsupervised machine learning:** "Training a model to find patterns in a dataset, typically an unlabeled dataset."
> - **Reinforcement learning:** "A family of algorithms that learn an optimal policy, whose goal is to maximize return when interacting with an environment."

> [!success] In simple words
> - **Supervised:** learning with an answer key. You show 500 messages each tagged with its intent.
> - **Unsupervised:** no answer key. The model groups similar messages and you name the groups.
> - **Reinforcement:** learning by trial and reward, like training a pet.

| | Supervised | Unsupervised | Reinforcement |
|---|---|---|---|
| Data | Labelled (`"where's my dosa"` → `track_order`) | Unlabelled chat logs | Interactions + rewards |
| Chatbot use | Intent classification, NER, sentiment | Discover new intents, find FAQ topics | Pick better responses, align LLMs |
| Algorithms | Logistic regression, SVM, BERT fine-tuning | k-means, DBSCAN, topic models (LDA) | Q-learning, PPO |
| Cost | Labelling takes people and time | Cheap data, but results need a human to interpret | Reward design is hard |

> [!tip] ✅ How they combine in practice
> Cluster last month's unhandled messages (unsupervised) → find a new group like "Is there a Jain option?" → label examples → add the intent and retrain (supervised).

## The training pipeline

```mermaid
flowchart LR
  C[Collect chat logs]:::key --> A[Label: intents and entities] --> SP[Split: train, validation, test] --> T[Train] --> E[Evaluate on test set]:::warn --> D[Deploy] --> M[Monitor real chats]:::ok
  M -. new failures .-> A
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Training set:** "The subset of the dataset used to train a model."
> - **Validation set:** "The subset of the dataset that performs initial evaluation against a trained model."
> - **Test set:** "A subset of the dataset reserved for testing a trained model."
> - **Overfitting:** "Creating a model that matches the training data so closely that the model fails to make correct predictions on new data."
> - **Epoch:** "A full training pass over the entire training set such that each example has been processed once."

> [!success] In simple words
> **Train** on one part, **tune** on the validation part, and check the **test** part only once at the end. Overfitting is memorising the practice questions and failing the real exam.

**Labelling tools:** Label Studio, Doccano, Prodigy, or an LLM drafting labels that a human checks.

## Measuring a classifier

> [!example] Real output: CanteenGo intent classifier (scikit-learn 1.10.0)
> 15 made-up training messages (5 per intent), TF-IDF with word pairs (`ngram_range=(1, 2)`) and logistic regression, tested on 9 new messages:
>
> | Test message | Predicted | |
> |---|---|---|
> | one cold coffee please | place_order | ✅ |
> | is my coffee ready | track_order | ✅ |
> | open on saturday? | hours | ✅ |
> | can i still order dosa now | track_order | ❌ should be place_order |
> | dosa chahiye | place_order | ✅ |
> | my food is late | track_order | ✅ |
> | till when can i order | track_order | ❌ should be hours |
> | 2 plates idli | place_order | ✅ |
> | what time does it close | hours | ✅ |
>
> **Confusion matrix** (rows = true intent, columns = predicted):
>
> | | → place_order | → track_order | → hours |
> |---|---|---|---|
> | **place_order** | 3 | 1 | 0 |
> | **track_order** | 0 | 2 | 0 |
> | **hours** | 0 | 1 | 2 |
>
> | Intent | Precision | Recall | F1 |
> |---|---|---|---|
> | place_order | 1.00 | 0.75 | 0.86 |
> | track_order | **0.50** | 1.00 | 0.67 |
> | hours | 1.00 | 0.67 | 0.80 |
>
> Accuracy is 0.78 (7 of 9). The matrix shows *where* it fails: `track_order` catches messages that aren't tracking, because the words "can i … now" and "order" look like tracking messages. Fix: more varied training examples for those phrasings.

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary), [scikit-learn](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.f1_score.html))
> - **Accuracy:** "The number of correct classification predictions divided by the total number of predictions."
> - **Confusion matrix:** "An NxN table that summarizes the number of correct and incorrect predictions that a classification model made."
> - **Precision:** "When the model predicted the positive class, what percentage of the predictions were correct?"
> - **Recall:** "When ground truth was the positive class, what percentage of predictions did the model correctly identify as the positive class?"
> - **F1:** "can be interpreted as a harmonic mean of the precision and recall"

> [!success] In simple words
> - **Precision:** when the bot says "track_order", how often is it right? Low precision means **false alarms**.
> - **Recall:** of all real track_order messages, how many did it catch? Low recall means **misses**.
> - **F1:** one number that is only high when both are high.

> [!warning] Common mistake: trusting accuracy on imbalanced data
> If 95% of messages are `place_order`, a model that *always* says `place_order` scores 95% accuracy and is useless. With imbalanced classes, read per-intent recall and F1. Fixes: class weights (`class_weight="balanced"`), oversampling, or more examples of the rare intents.

**Chatbot-level metrics** (whole conversations, not single messages): task completion rate, fallback rate, number of turns to finish, human-handover rate, user rating. See [[Introduction to AI and Chatbot Technology]].

## Neural networks for conversation

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Neural network:** "A model containing at least one hidden layer."
> - **Recurrent neural network:** "A neural network that is intentionally run multiple times, where parts of each run feed into the next run."
> - **LSTM:** "A type of cell in a recurrent neural network used to process sequences of data" that addresses "the vanishing gradient problem".
> - **Sequence-to-sequence task:** "A task that converts an input sequence of tokens to an output sequence of tokens."

> [!success] In simple words
> An **RNN** reads a sentence one word at a time, carrying a memory forward. Plain RNNs forget the start of long sentences; an **LSTM** adds gates that decide what to keep. **Seq2seq** pairs an encoder that reads the question with a decoder that writes the answer.

| Era | Model | Weakness | Fixed by |
|---|---|---|---|
| ~2014 | RNN, LSTM, GRU seq2seq | Slow (one word at a time); forgets long context | Attention |
| 2017 | Transformer | Cost grows with the square of the input length | Efficient attention, bigger hardware |
| 2018+ | BERT, GPT and successors | Need huge data and compute to pre-train | Reuse pretrained models + fine-tune |

**Self-attention in one line:** every token makes a **query** ("what am I looking for?"), a **key** ("what do I contain?") and a **value** ("what do I pass on?"). Each token's new meaning is a weighted mix of all values, weighted by how well its query matches each key. Details in [[Fundamentals of Natural Language Processing (NLP)]].

> [!question] Did you know?
> Transformers replaced RNNs because they read all tokens **in parallel**. Training then fits GPUs well, which is what made billion-parameter models practical.

## Reinforcement learning for chatbots

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Policy:** "In reinforcement learning, an agent's probabilistic mapping from states to actions."
> - **Reward:** "In reinforcement learning, the numerical result of taking an action in a state, as defined by the environment."
> - **RLHF:** "Using feedback from human raters to improve the quality of a model's responses."

```mermaid
flowchart LR
  ST[State: conversation so far]:::key --> AG[Agent: the bot's policy]
  AG --> AC[Action: chosen reply]
  AC --> US((User))
  US --> RW[Reward: order placed, thumbs up]:::ok
  US --> ST
  RW --> AG
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

| RL term | CanteenGo meaning |
|---|---|
| State | Conversation so far + order details known |
| Action | Ask for the time, suggest a combo, confirm the order |
| Reward | +10 order completed, −5 user gives up, −1 per extra turn |
| Exploration vs exploitation | Try a new suggestion vs repeat what usually works |

**RLHF in three steps:** (1) humans write good answers and the model is fine-tuned on them; (2) humans rank several answers and a **reward model** learns their preferences; (3) the LLM is optimised (with PPO) to score high on the reward model. This is the method in the InstructGPT paper (Ouyang et al., 2022), which the course cites.

> [!warning] Common mistake: reward hacking
> Reward "short conversations" and the bot learns to end chats early. Reward "positive ratings" and it learns to flatter. Every reward needs a counter-metric.

> [!quote]- ⏭ Outdated, skip: `import gym` in the RL code example
> The course builds its toy chatbot environment on OpenAI Gym. Gym's README says its maintainers "moved all future development to Gymnasium", and the repository is archived ([openai/gym](https://github.com/openai/gym)). Stable Baselines3 now uses Gymnasium in its own examples ([SB3 README](https://github.com/DLR-RM/stable-baselines3)).

> [!tip] ✅ Use today instead
> `pip install gymnasium`, then `import gymnasium as gym`. It is a drop-in replacement; one difference is that `reset()` returns `(observation, info)` and `step()` returns five values (`terminated` and `truncated` replace `done`).

## Fine-tuning pretrained models

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Fine-tuning:** "A second, task-specific training pass performed on a pre-trained model to refine its parameters for a specific use case."
> - **Transfer learning:** "Transferring information from one machine learning task to another."
> - **LoRA:** "A parameter-efficient technique for fine tuning that "freezes" the model's pre-trained weights (such that they can no longer be modified) and then inserts a small set of trainable weights into the model."

> [!success] In simple words
> Don't train from zero. Take a model that already knows language and teach it your task with a few hundred examples. **LoRA** trains only a small add-on, so it fits on one GPU.

**Which method to use** (cheapest first):

| Need | Use | CanteenGo |
|---|---|---|
| Behaviour, tone, format | **Prompting** (zero- or few-shot) | "Reply in short friendly Hinglish" |
| Facts that change | **RAG**: fetch documents at question time | Today's menu and prices |
| A fixed task done cheaply at high volume | **Fine-tune a small model** (DistilBERT for intents) | Intent classifier on the phone |
| A style or skill prompting can't reach | **Fine-tune an LLM** (LoRA) | Rarely needed |

> [!warning] Common mistake: fine-tuning to teach facts
> Fine-tuning teaches *style and tasks*; it is a poor way to store facts that change (menus, prices, policies). Use RAG for facts.

> [!quote]- ⏭ Outdated, skip: `from datasets import load_metric` and `evaluation_strategy=`
> Both appear in the course's Hugging Face fine-tuning code and fail on current versions. Checked 2026-12-11: `datasets` 5.2.0 has no `load_metric`, and `transformers` 5.27.0's `TrainingArguments` has `eval_strategy` but no `evaluation_strategy`.

> [!tip] ✅ Use today instead
> ```python
> # Current replacements for the course's fine-tuning code.
> import evaluate                                    # pip install evaluate
> metric = evaluate.load("accuracy")                 # was: datasets.load_metric("accuracy")
> args = TrainingArguments(output_dir="out", eval_strategy="epoch")  # was: evaluation_strategy
> ```

## Data augmentation

> [!note] Standard definition
> "Artificially boosting the range and number of training examples by transforming existing examples to create additional examples." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#data-augmentation))

| Technique | "where is my dosa" becomes | Tool |
|---|---|---|
| Synonym replacement | "where is my **order**" | nlpaug, WordNet |
| Back-translation | English → Hindi → English: "where has my dosa reached" | A translation model |
| LLM paraphrasing | "dosa kab tak aayega?", "any update on my dosa?" | Any LLM, then human review |
| Entity swapping | "where is my **idli**" | spaCy + Faker, or menu lists |
| Noise | "wher is my dosaa" | Random typos: real users make them |

> [!warning] Common mistake: augmenting before splitting
> If paraphrases of the same message land in both the training and the test set, the test score is inflated: the model has seen near-copies. Split first, then augment **only the training set**.

## Bias and ethics

> [!note] Standard definition
> **Bias (ethics/fairness):** "Stereotyping, prejudice or favoritism towards some things, people, or groups over others." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#bias-ethicsfairness))

| Bias type | How it enters | CanteenGo example |
|---|---|---|
| Sampling | Training data doesn't match real users | Trained on English only; Kannada and Hinglish users fail |
| Historical | Data reflects past unfairness | Suggests "light" meals only to female users |
| Labelling | Annotators' own views | One annotator tags all slang as "rude" |
| Feedback loop | Bot output becomes new training data | Popular items get suggested more and become more popular |

> [!example] Case: Microsoft Tay (2016)
> Tay was a chatbot "released by Microsoft Corporation as a Twitter bot on March 23, 2016." It learned from users, who flooded it with offensive content, and Microsoft shut it down "only 16 hours after its launch" ([Wikipedia: Tay](https://en.wikipedia.org/wiki/Tay_(chatbot))). Lesson: never let a bot learn from live users without filters.

**Mitigation:** representative data → measure per-group metrics (Fairlearn's `MetricFrame`, IBM AIF360) → fix data or reweight → guardrails at deployment → audit regularly.

> [!danger] Security risk: high-stakes domains
> The course's mental-health example (Woebot) shows guardrails done right: refer users to humans. I couldn't verify Woebot's current status. In health, legal and finance, a bot must escalate to a human and must not diagnose.

## Generative AI in chatbots

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary))
> - **Temperature:** "A hyperparameter that controls the degree of randomness of a model's output."
> - **Context window:** "The number of tokens a model can process in a given prompt."
> - **Guardrails:** "Any software or process that prevents harm to humans or systems."

| | Retrieval-based bot | Generative bot |
|---|---|---|
| Reply comes from | A fixed set of written answers | Generated token by token |
| Flexibility | Low | High |
| Risk | Robotic, misses new questions | Hallucination, off-brand replies |
| Control | Full | Needs prompts, RAG and guardrails |

```mermaid
flowchart LR
  Q[User question]:::key --> EM[Embed the question]
  EM --> VS[(Vector store: menu, rules, FAQ)]
  VS --> CTX[Top matching passages]
  CTX --> LLM[LLM: answer using only these passages]
  Q --> LLM
  LLM --> G{Guardrails pass?}
  G -- yes --> A[Answer with source]:::ok
  G -- no --> F[Safe fallback or human]:::warn
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!success] In simple words
> **RAG** lets a generative bot look up facts before answering, the way you check your notes before an exam. **Temperature** near 0 gives consistent answers (good for support bots); higher values give more variety (good for brainstorming).

> [!quote]- ⏭ Outdated, skip: the course's model examples and OpenAI code
> - **GPT-3** (the `davinci` models): OpenAI lists `text-davinci-003` as shut down on 4 January 2024. **GPT-4** and **GPT-3.5-turbo**: shut down 23 October 2026 ([OpenAI: Deprecations](https://platform.openai.com/docs/deprecations)).
> - **DialoGPT** (Microsoft): repository archived ([microsoft/DialoGPT](https://github.com/microsoft/DialoGPT)).
> - **Rasa Core**: repository archived in 2019 ([RasaHQ/rasa_core](https://github.com/RasaHQ/rasa_core)); its features live on in the main `rasa` package.
> - **`openai.ChatCompletion.create(...)`** with `openai.api_key = "..."`: removed in OpenAI's Python SDK v1. See [[Programming for Chatbot Development]].
> - **Babylon Health** as a healthcare example: the company collapsed in 2023 ([[Introduction to AI and Chatbot Technology]]).

> [!tip] ✅ Use today instead
> Check the provider's current models page; use the v1 SDK (`client = OpenAI()` then `client.responses.create(...)` or `client.chat.completions.create(...)`); read the API key from an environment variable, never from code.

## Sources

- [Google Machine Learning Glossary](https://developers.google.com/machine-learning/glossary): every `[!note]` quote above except F1 and Tay
- [scikit-learn: f1_score](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.f1_score.html)
- [openai/gym README](https://github.com/openai/gym), [Stable Baselines3 README](https://github.com/DLR-RM/stable-baselines3), [microsoft/DialoGPT](https://github.com/microsoft/DialoGPT), [RasaHQ/rasa_core](https://github.com/RasaHQ/rasa_core)
- [OpenAI: Deprecations](https://platform.openai.com/docs/deprecations), [Wikipedia: Tay (chatbot)](https://en.wikipedia.org/wiki/Tay_(chatbot))
- Code outputs: run locally on 2026-12-11 with scikit-learn 1.10.0, datasets 5.2.0, transformers 5.27.0
