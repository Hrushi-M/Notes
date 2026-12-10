---
tags:
  - ai
  - nlp
  - chatbots
  - course/iisdt-ai-chatbot
aliases:
  - NLP Fundamentals
  - IISDT Chatbot Module 2
source: "IISDT - Diploma in AI Powered Chatbot Development, Module 2"
module: 2
created: 2026-12-11
---

# Fundamentals of Natural Language Processing (NLP)

How a chatbot turns raw text into something a model can use: cleaning, tokens, word vectors, sentiment, named entities, intents and slots, and the pretrained models (BERT, GPT) behind modern NLP.

**Previous:** [[Introduction to AI and Chatbot Technology]] · **Next:** [[Machine Learning and AI for Chatbots]]

> [!abstract] At a glance
> - **Pipeline:** clean → tokenize → normalize → (stop words) → stem or lemmatize → turn into numbers → model.
> - **Text as numbers:** bag of words and TF-IDF count words; **embeddings** capture meaning; **contextual embeddings** (BERT) change with the sentence.
> - **Core tasks for chatbots:** sentiment, **NER** (named entity recognition), and **intent + slot filling**.
> - **BERT** = encoder, good at understanding. **GPT** = decoder, good at generating.
> - Outdated in the course: LUIS (retired 2026), GPT-3/GPT-4 as current models (shut down Oct 2026), Mozilla DeepSpeech (archived).

```mermaid
flowchart LR
  R[Raw text]:::key --> C[Clean] --> T[Tokenize] --> N[Normalize] --> S[Stop words, optional]:::warn --> L[Stem or lemmatize] --> V[Vectorize]:::key --> M[Model] --> P[Prediction]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!example] Running example: CanteenGo's chatbot (made up)
> Same canteen bot as [[Introduction to AI and Chatbot Technology]]. Messages it must handle: "2 masala dosas by 1pm pls", "dosa chahiye 1 baje" (Hinglish), "the tea was cold and late 😡".

---

## What NLP is

> [!note] Standard definition
> "The field of teaching computers to process what a user said or typed using linguistic rules. Almost all modern natural language processing relies on machine learning." ([Google ML Glossary: natural language processing](https://developers.google.com/machine-learning/glossary#natural-language-processing))

> [!success] In simple words
> NLP is how computers read and write human language. **NLU** (understanding) works out what a message means; **NLG** (generation) writes the reply.

**Why it's hard:** ambiguity ("book a table" means reserve, not a book), slang and typos ("pls", "2moro"), sarcasm ("great, cold tea again"), many languages, and code-switching (mixing languages in one sentence, like Hinglish).

## Text preprocessing

### Tokenization

> [!note] Standard definition
> **Tokenizer:** "A system or algorithm that translates a sequence of input data into tokens." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#tokenizer))
> **Text segmentation:** "the process of dividing written text into meaningful units, such as words, sentences, or topics." ([Wikipedia](https://en.wikipedia.org/wiki/Text_segmentation))

| Level | "Dosa by 1pm. Thanks!" becomes | Used by |
|---|---|---|
| Sentence | `["Dosa by 1pm.", "Thanks!"]` | Summarizers, long documents |
| Word | `["Dosa", "by", "1pm", ".", "Thanks", "!"]` | Classic NLP (NLTK, spaCy) |
| Subword | `["dos", "##a", "by", "1", "##pm", ...]` | Every modern transformer |
| Character | `["D","o","s","a",...]` | Spelling-heavy tasks |

**Subword tokenization** splits rare words into known pieces, so no word is ever "unknown". Unknown words are called **OOV**, out-of-vocabulary.

| Algorithm | Idea | Used in |
|---|---|---|
| BPE (byte-pair encoding) | Start with characters; keep merging the most frequent pair | GPT models |
| WordPiece | Like BPE, but merges the pair that most improves the likelihood | BERT |
| Unigram / SentencePiece | Starts big and prunes pieces; works on raw text, even without spaces | T5, many multilingual models |

> [!example] Real output (BERT's WordPiece tokenizer, `tokenizers` 0.23.3)
> | Word | Tokens |
> |---|---|
> | `unbelievable` | `['unbelievable']` (common, so stays whole) |
> | `CanteenGo` | `['canteen', '##go']` |
> | `dosa` | `['dos', '##a']` |
>
> `##` means "this piece continues the previous word". An English-trained tokenizer cuts Indian words into odd pieces, so they use more tokens and are understood less well.

### Normalization, stop words, stemming, lemmatization

> [!note] Standard definitions
> - **Stop words:** "the words in a stop list which are filtered out ("stopped") before or after processing of natural language data because they are deemed to have little semantic value or are otherwise insignificant for the task at hand." ([Wikipedia](https://en.wikipedia.org/wiki/Stop_word))
> - **Stemming:** "the process of reducing inflected words to their word stem, base or root form—generally a written word form." ([Wikipedia](https://en.wikipedia.org/wiki/Stemming))
> - **Lemmatization:** "the process of grouping together the inflected forms of a word so they can be analysed as a single item, identified by the word's lemma, or dictionary form." ([Wikipedia](https://en.wikipedia.org/wiki/Lemmatization))

> [!success] In simple words
> **Stemming** chops word endings by rule: fast, but the result may not be a real word. **Lemmatization** looks the word up in a dictionary: slower, and always gives a real word.

| | Stemming (Porter) | Lemmatization (WordNet) |
|---|---|---|
| `running` | `run` | `run` (as a verb) |
| `studies` | `studi` ❌ not a word | `study` |
| `better` | `better` | `good` (only if told it's an adjective) |
| `university`, `universe` | both `univers` ❌ merged wrongly | kept apart |
| Speed | Fast | Slower; needs the part of speech |
| Use for | Search engines, quick prototypes | Chatbots, anything where meaning matters |

```python
# Preprocess one CanteenGo message with NLTK (tested with nltk 3.10.4).
import nltk
for pkg in ("punkt_tab", "stopwords", "wordnet"):
    nltk.download(pkg, quiet=True)
from nltk.tokenize import word_tokenize
from nltk.corpus import stopwords
from nltk.stem import PorterStemmer

text = "The students were running to the canteen and ordering better dosas!"
tokens = [w.lower() for w in word_tokenize(text) if w.isalpha()]   # tokenize, lowercase, drop punctuation
tokens = [w for w in tokens if w not in stopwords.words("english")]
print(tokens)                                   # ['students', 'running', 'canteen', 'ordering', 'better', 'dosas']
print([PorterStemmer().stem(w) for w in tokens])  # ['student', 'run', 'canteen', 'order', 'better', 'dosa']
```

> [!warning] Common mistake: stop-word removal kills negation
> `"not"` is in NLTK's English stop list (checked: `'not' in stopwords.words('english')` is `True`). Removing stop words turns "food was **not** good" into "food good". For sentiment and intent, keep negations or skip stop-word removal entirely.

> [!warning] Common mistake: lemmatizing without the part of speech
> `WordNetLemmatizer().lemmatize("better")` returns `better`. It only returns `good` with `pos="a"` (adjective). The course's "better → good" example needs that extra step; spaCy does it automatically because it tags the part of speech first.

> [!tip] ✅ For transformer models, skip most of this
> BERT and GPT come with their own tokenizer and were trained on raw text. Lowercasing, stop-word removal and stemming *hurt* them. Use the heavy pipeline above only for classic models (TF-IDF, Naive Bayes, logistic regression).

**Part-of-speech (POS) tagging** labels each word as noun, verb, adjective and so on.

> [!note] Standard definition
> "the process of marking up a word in a text (corpus) as corresponding to a particular part of speech, based on both its definition and its context." ([Wikipedia: Part-of-speech tagging](https://en.wikipedia.org/wiki/Part-of-speech_tagging))

"I want to **book** a table" (verb) vs "I left my **book** here" (noun): the tag tells the bot which meaning applies.

## Turning text into numbers

```mermaid
flowchart LR
  B[Bag of words: counts]:::warn --> T[TF-IDF: weighted counts]:::warn --> W[Word embeddings: Word2Vec, GloVe, FastText] --> C[Contextual embeddings: BERT]:::key --> L[LLM embeddings, sentence embeddings]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!note] Standard definitions
> - **Bag of words:** "A representation of the words in a phrase or passage, irrespective of order." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#bag-of-words))
> - **tf–idf:** "a measure of importance of a word to a document in a collection or corpus, adjusted for the fact that some words appear more frequently in general." ([Wikipedia](https://en.wikipedia.org/wiki/Tf%E2%80%93idf))
> - **Word embedding:** "Representing each word in a word set within an embedding vector; that is, representing each word as a vector of floating-point values" ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#word-embedding))
> - **Cosine similarity:** "the cosine of the angle between the vectors; that is, it is the dot product of the vectors divided by the product of their lengths." ([Wikipedia](https://en.wikipedia.org/wiki/Cosine_similarity))

> [!success] In simple words
> - **Bag of words:** count each word. "dog bites man" = "man bites dog".
> - **TF-IDF:** a word scores high if it is frequent *in this message* but rare *across all messages*. "the" scores near zero; "refund" scores high.
> - **Embedding:** each word becomes a list of numbers placed so that similar meanings sit close together. "dosa" ends up near "idli", far from "laptop".
> - **Cosine similarity:** how closely two vectors point the same way. 1 means the same direction, 0 means unrelated.

| Method | Knows meaning? | Knows word order / context? | Size |
|---|---|---|---|
| Bag of words | No | No | Huge and sparse (mostly zeros) |
| TF-IDF | No | No | Huge and sparse |
| Word2Vec / GloVe / FastText | Yes | No: one vector per word | Small and dense |
| BERT (contextual) | Yes | Yes: "bank" differs in "river bank" and "bank loan" | Dense |

| Embedding | How it learns | Special trick |
|---|---|---|
| Word2Vec (Google, 2013) | Predict a word from its neighbours (CBOW) or the neighbours from a word (skip-gram) | The first widely used method |
| GloVe (Stanford, 2014) | Word co-occurrence counts across the whole corpus | Global statistics |
| FastText (Facebook, 2016) | Word2Vec on character n-grams | Builds vectors for unseen words and typos |

> [!question] Did you know?
> The famous result *king − man + woman ≈ queen* comes from Word2Vec. Directions in the vector space capture relationships like gender or capital-of.

> [!tip] ✅ Better alternative today
> For chatbot search and FAQ matching, people now use **sentence embeddings** (a whole message becomes one vector) from a pretrained model or an embeddings API, then compare them with cosine similarity. This is the "retrieval" half of RAG; see [[Machine Learning and AI for Chatbots]].

## Sentiment analysis and text classification

> [!note] Standard definition
> **Sentiment analysis:** "Using statistical or machine learning algorithms to determine a group's overall attitude—positive or negative—toward a service, product, organization, or topic." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#sentiment-analysis))

> [!success] In simple words
> **Text classification** puts a label on text (spam / not spam, `track_order` / `place_order`). **Sentiment analysis** is the special case where the label is a feeling.

| Approach | How | Good / bad |
|---|---|---|
| Lexicon (VADER, AFINN) | A dictionary of word scores, added up | No training. Misses context and sarcasm |
| Classic ML | TF-IDF + logistic regression / Naive Bayes / SVM | Fast and cheap. Needs labelled data; blind to word order |
| Deep learning | Fine-tuned BERT-family model | Best accuracy. Needs a GPU and more data |
| LLM prompt | "Classify this review as positive/negative" | No training data. Costs per call; can be inconsistent |

> [!example] Real output: TF-IDF + logistic regression (scikit-learn 1.10.0)
> Trained on 6 made-up CanteenGo reviews (3 positive, 3 negative):
> ```python
> # Train a tiny sentiment classifier on made-up canteen reviews.
> from sklearn.feature_extraction.text import TfidfVectorizer
> from sklearn.linear_model import LogisticRegression
> reviews = ["dosa was tasty and hot", "fast service, loved it", "great food and quick pickup",
>            "cold food and very late", "order was wrong, terrible", "slow and the tea was cold"]
> labels = ["positive"] * 3 + ["negative"] * 3
> vec = TfidfVectorizer()
> model = LogisticRegression().fit(vec.fit_transform(reviews), labels)
> print(model.predict(vec.transform(["tasty and quick", "late and cold", "not tasty"])))
> # ['positive' 'negative' 'positive']   <- "not tasty" is wrong
> ```
> "not tasty" comes out **positive**: the model sees the word "tasty" and ignores "not". Bag-of-words models can't read negation. Fixes: add bigrams (`ngram_range=(1, 2)` so "not tasty" becomes one feature), more data, or a transformer.

**Evaluating a classifier**

> [!note] Standard definitions ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#precision), [scikit-learn f1_score](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.f1_score.html))
> - **Precision:** "When the model predicted the positive class, what percentage of the predictions were correct?"
> - **Recall:** "When ground truth was the positive class, what percentage of predictions did the model correctly identify as the positive class?"
> - **F1:** "can be interpreted as a harmonic mean of the precision and recall"

These metrics are covered properly in [[Machine Learning and AI for Chatbots]].

## Named entity recognition (NER)

> [!note] Standard definition
> "A named entity is a "real-world object" that's assigned a name – for example, a person, a country, a product or a book title." ([spaCy: Linguistic Features](https://spacy.io/usage/linguistic-features#named-entities))

> [!success] In simple words
> NER finds the important *things* in a sentence and labels them: who, where, when, how much.

> [!example] Real output: spaCy 3.8.21, `en_core_web_sm`
> Input: *"Rahul ordered two masala dosas from CanteenGo in Bengaluru on Monday for ₹120."*
>
> | Found | Label |
> |---|---|
> | two | CARDINAL (number) |
> | CanteenGo | ORG |
> | Bengaluru | GPE (city / country) |
> | Monday | DATE |
> | 120 | MONEY |
>
> It **missed "Rahul" as a PERSON**. Small English models trained mostly on Western text often miss Indian names. Test on your own users' data before you trust a model.

**BIO tagging** is how NER training data is labelled, one tag per token.

> [!note] Standard definition
> "IOB tagging is a common format for tagging tokens in a chunking task. IOB stands for "inside, outside, beginning"." ([Wikipedia: IOB tagging](https://en.wikipedia.org/wiki/Inside%E2%80%93outside%E2%80%93beginning_(tagging)))

| Token | Masala | dosa | from | CanteenGo | at | 1 | pm |
|---|---|---|---|---|---|---|---|
| Tag | B-FOOD | I-FOOD | O | B-ORG | O | B-TIME | I-TIME |

**B** begins an entity, **I** continues it, **O** is outside any entity.

| Approach | Example | Trade-off |
|---|---|---|
| Rules / regex / gazetteers (lists) | Match a list of menu items | Precise, but misses anything not listed |
| Statistical (CRF) | Older pipelines | Needs features designed by hand |
| Neural (BiLSTM-CRF, BERT) | spaCy, Hugging Face models | Best accuracy; needs labelled data |
| LLM prompt | "Extract item, time, quantity as JSON" | No training; check the output format |

> [!danger] Security risk: NER output is personal data
> Names, phone numbers and addresses found by NER are personal data. Don't log them in plain text; mask them (`Rahul` → `[PERSON]`) before storing chats or sending them to a third-party API.

## Intent recognition and slot filling

This is the part of NLP that runs a task chatbot.

> [!note] Definition (no standard source found; AI wording)
> **Intent recognition** classifies what the user wants to do (`place_order`, `track_order`). **Slot filling** extracts the details the intent needs (item, quantity, time). Dialogflow calls a slot's type an **entity type**: "Each intent parameter has a type, called the entity type, which dictates exactly how data from an end-user expression is extracted." ([Google Cloud: Dialogflow ES entities](https://cloud.google.com/dialogflow/es/docs/entities-overview))

```mermaid
flowchart LR
  U["2 masala dosas by 1pm pls"]:::key --> I[Intent classifier]
  U --> S[Slot tagger: BIO]
  I --> IN[intent = place_order]:::ok
  S --> SL[qty = 2, item = masala dosa, time = 1pm]:::ok
  IN --> D{All required slots filled?}
  SL --> D
  D -- yes --> A[Create order]:::ok
  D -- no --> Q[Ask for the missing slot]:::warn
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

| Tool | Status (checked Dec 2026) |
|---|---|
| Rasa (open source) | Active |
| Dialogflow (Google) | Active |
| ~~Microsoft LUIS~~ | ⏭ outdated → Azure AI Language: conversational language understanding (CLU) |
| Fine-tuned BERT / DistilBERT | Active: the usual do-it-yourself route |
| LLM with function calling | Active: the LLM returns the intent and slots as structured JSON |

> [!quote]- ⏭ Outdated, skip: Microsoft LUIS
> The course lists LUIS next to Dialogflow. Microsoft: "Language Understanding Intelligent Service (LUIS) will be fully retired on March 31, 2026." ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/ai-services/luis/what-is-luis))

> [!tip] ✅ Use today instead
> Microsoft's own migration target is **conversational language understanding (CLU)** in Azure AI Language. More in [[Chatbot Frameworks and Platforms]].

> [!question] Did you know?
> **ATIS** (Air Travel Information System) is a dataset of flight-booking requests, first published in 1990 ([Hemphill et al., ACL Anthology](https://aclanthology.org/H90-1021/)), and still a standard intent and slot benchmark. "Show flights from Boston to Denver on Monday" → intent `flight`, slots `from = Boston`, `to = Denver`, `date = Monday`.

## Pretrained models: BERT vs GPT

> [!note] Standard definitions
> - **Transformer:** "A neural network architecture developed at Google that relies on self-attention mechanisms to transform a sequence of input embeddings into a sequence of output embeddings" ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#transformer))
> - **Attention:** "A mechanism used in a neural network that indicates the importance of a particular word or part of a word." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#attention))
> - **BERT:** "a language model introduced in October 2018 by researchers at Google. It learns to represent text as a sequence of vectors using self-supervised learning." ([Wikipedia](https://en.wikipedia.org/wiki/BERT_(language_model)))
> - **GPT:** "a type of large language model (LLM) that is widely used in generative artificial intelligence chatbots." ([Wikipedia](https://en.wikipedia.org/wiki/Generative_pre-trained_transformer))

> [!success] In simple words
> **Attention** lets each word look at every other word to work out its meaning: in "the tea was cold, **it** was late", attention links "it" to "tea". **BERT** reads the whole sentence in both directions to *understand* it. **GPT** reads left to right and *predicts the next token*, which lets it write.

```mermaid
flowchart TB
  T[Transformer, 2017]:::key --> E[Encoder-only: BERT, RoBERTa, DistilBERT]
  T --> D[Decoder-only: GPT, Llama, Claude, Gemini]
  T --> ED[Encoder-decoder: T5, BART]
  E --> E1[Understand: classify, NER, intent]:::ok
  D --> D1[Generate: chat, write, code]:::ok
  ED --> ED1[Transform: translate, summarize]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

| | BERT | GPT |
|---|---|---|
| Architecture | Encoder-only | Decoder-only |
| Reads | Both directions at once | Left to right |
| Pre-training task | Fill in masked words | Predict the next token |
| Best at | Understanding: classify, NER, intent | Generating: chat, write, answer |
| How you adapt it | Fine-tune with labelled data | Prompt (zero- or few-shot), or fine-tune |

> [!warning] Course mistake: using `bert-base-uncased` directly for sentiment
> The course loads `pipeline("sentiment-analysis", model="bert-base-uncased")` and shows a confident POSITIVE result. The model's own card says it is "primarily aimed at being fine-tuned on tasks that use the whole sentence" ([Hugging Face model card](https://huggingface.co/google-bert/bert-base-uncased)). Its classification layer is untrained, so its sentiment output isn't meaningful. Pick a model on the Hugging Face Hub that was fine-tuned for sentiment. (I didn't run the course's code; this rests on the model card.)

> [!quote]- ⏭ Outdated, skip: GPT-3 and GPT-4 as the models to use
> The course presents GPT-3 and GPT-4 as OpenAI's current models. OpenAI's deprecation page lists `gpt-4` and `gpt-3.5-turbo` as shut down on **23 October 2026**, and `gpt-4o-mini` (used in the course's code) as deprecated with shutdown on **14 January 2027** ([OpenAI: Deprecations](https://platform.openai.com/docs/deprecations), checked Dec 2026).

> [!tip] ✅ Use today instead
> Don't hard-code a model name you learned from a course. Check the provider's models and deprecations pages when you start a project, and keep the model name in config so swapping it is one line.

## Speech, multilingual and other NLP tasks

| Task | What it does | Chatbot use |
|---|---|---|
| Speech-to-text (ASR) | Audio → text | Voice orders |
| Text-to-speech (TTS) | Text → audio | Spoken replies |
| Machine translation | Language → language | Serve users in Kannada, Hindi, Tamil |
| Question answering | Find the answer span in a document | FAQ bot over the canteen rules |
| Summarization | Shorten text | Summarize a complaint for staff |

> [!note] Standard definition
> **Speech recognition:** "a sub-field of computational linguistics concerned with methods and technologies that translate spoken language into text or other interpretable forms." ([Wikipedia](https://en.wikipedia.org/wiki/Speech_recognition))

> [!quote]- ⏭ Outdated, skip: Mozilla DeepSpeech
> The course lists DeepSpeech as a speech-recognition engine. Its GitHub repository is **archived** (read-only, checked Dec 2026: [mozilla/DeepSpeech](https://github.com/mozilla/DeepSpeech)).

> [!tip] ✅ Use today instead
> **OpenAI Whisper** (open source, released September 2022, still maintained) or a cloud speech-to-text API. Details in [[Voice and Multimodal Chatbots]].

**Code-switching** (mixing languages within one message, as in "dosa chahiye 1 baje") is normal in India. Models trained on English alone fail on it. Use multilingual models (XLM-RoBERTa, multilingual sentence embeddings, or an LLM) and test with real Hinglish messages.

## Sources

- [Google Machine Learning Glossary](https://developers.google.com/machine-learning/glossary): NLP, tokenizer, bag of words, word embedding, sentiment analysis, precision, recall, Transformer, attention
- Wikipedia: [Text segmentation](https://en.wikipedia.org/wiki/Text_segmentation), [Stop word](https://en.wikipedia.org/wiki/Stop_word), [Stemming](https://en.wikipedia.org/wiki/Stemming), [Lemmatization](https://en.wikipedia.org/wiki/Lemmatization), [POS tagging](https://en.wikipedia.org/wiki/Part-of-speech_tagging), [tf–idf](https://en.wikipedia.org/wiki/Tf%E2%80%93idf), [Cosine similarity](https://en.wikipedia.org/wiki/Cosine_similarity), [IOB tagging](https://en.wikipedia.org/wiki/Inside%E2%80%93outside%E2%80%93beginning_(tagging)), [BERT](https://en.wikipedia.org/wiki/BERT_(language_model)), [GPT](https://en.wikipedia.org/wiki/Generative_pre-trained_transformer), [Speech recognition](https://en.wikipedia.org/wiki/Speech_recognition)
- [spaCy: Linguistic Features](https://spacy.io/usage/linguistic-features), [scikit-learn: f1_score](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.f1_score.html), [Hugging Face: bert-base-uncased](https://huggingface.co/google-bert/bert-base-uncased)
- [Google Cloud: Dialogflow ES entities](https://cloud.google.com/dialogflow/es/docs/entities-overview), [Microsoft Learn: LUIS](https://learn.microsoft.com/en-us/azure/ai-services/luis/what-is-luis), [OpenAI: Deprecations](https://platform.openai.com/docs/deprecations), [mozilla/DeepSpeech](https://github.com/mozilla/DeepSpeech)
- Code outputs: run locally on 2026-12-11 with nltk 3.10.4, scikit-learn 1.10.0, spaCy 3.8.21, tokenizers 0.23.3
