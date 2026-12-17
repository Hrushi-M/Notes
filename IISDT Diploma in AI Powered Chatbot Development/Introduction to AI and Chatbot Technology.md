---
tags:
  - ai
  - chatbots
  - course/iisdt-ai-chatbot
aliases:
  - AI and Chatbots Intro
  - IISDT Chatbot Module 1
source: "IISDT - Diploma in AI Powered Chatbot Development, Module 1"
module: 1
created: 2026-12-10
---

# Introduction to AI and Chatbot Technology

What AI is, its branches and types, what a chatbot is, how one is built, where chatbots are used, how they are measured, and the ethics around them. Course material dates from July 2025; outdated parts are marked.

**Next:** [[Fundamentals of Natural Language Processing (NLP)]]

> [!abstract] At a glance
> - **AI** = programs that do tasks needing human-like intelligence. Chatbots mainly use two branches: **NLP** (language) and **ML** (learning from data).
> - A **chatbot** holds a conversation by text or voice. Types: **rule-based**, **AI-powered**, **hybrid**.
> - Core parts: **NLU** (understand) → **dialogue manager** (decide) → **integrations** (act) → **response** (reply).
> - Measure it with **resolution rate**, **fallback rate**, **intent accuracy** and user satisfaction.
> - Since 2023 many chatbots are built on **LLMs** (large language models) with **RAG** for facts. Parts of the course's platform list are now retired.

```mermaid
flowchart LR
  AI[Artificial intelligence]:::key --> ML[Machine learning]
  AI --> NLP[Natural language processing]
  AI --> CV[Computer vision]
  AI --> EX[Expert systems]
  AI --> RO[Robotics]
  ML --> CB((Chatbots)):::ok
  NLP --> CB
  CB --> RB[Rule-based]
  CB --> AIB[AI-powered]
  CB --> HY[Hybrid]
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo's chatbot (made up)
> The college canteen app from [[2. The Software Development Lifecycle]] gets a chat assistant. Students type or say "one masala dosa, ready by 1 pm", ask "is the canteen open on Sunday?", or track their order.

---

## Artificial intelligence

> [!note] Standard definition
> "A non-human program or model that can solve sophisticated tasks." ([Google ML Glossary: artificial intelligence](https://developers.google.com/machine-learning/glossary#artificial-intelligence))

> [!success] In simple words
> Software that does things we'd normally say need a human brain: understanding language, recognising images, making decisions.

**Branches of AI**

| Branch | What it does | Chatbot use |
|---|---|---|
| Machine learning (ML) | Learns patterns from data instead of hand-written rules | Learns which messages mean "track my order" |
| Natural language processing (NLP) | Works with human language | Reads and writes the messages |
| Computer vision | Understands images and video | Reads a photo of a bill |
| Expert systems | Decides using hand-written if-then rules | Old-style FAQ bots |
| Robotics | AI in physical machines | Service robots in hotels |

> [!note] Standard definition: machine learning
> "A program or system that trains a model from input data." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#machine-learning))

**Categories of AI**

| Category | Meaning | Exists today? |
|---|---|---|
| Narrow (weak) AI | Good at one task | **Yes**: every chatbot, voice assistant and recommender |
| General AI (AGI) | Any intellectual task a human can do | No, still hypothetical |
| Superintelligent AI | Beyond human in everything | No, theoretical |

**Benefits:** automates repetitive work, runs 24/7, handles scale, supports decisions with data.
**Challenges:** bias from training data, privacy, lack of explainability, job disruption, cost, and confident wrong answers.

> [!warning] Common mistake
> Calling ChatGPT-style models "general AI". They are very broad, but they are still narrow AI by this classification: they can't reliably do *any* task a human can.

## Chatbots

> [!note] Definition (no standard source found; AI wording)
> A chatbot is a software application that holds a conversation with a person in natural language, by text or voice, to answer questions or complete tasks.

> [!success] In simple words
> A program you can talk to like a person, usually to get something done: book, ask, track, complain.

### Types

| | Rule-based | AI-powered | Hybrid |
|---|---|---|---|
| How it works | Fixed rules, buttons, decision trees | ML/NLP understands free text | Rules for critical flows, AI for everything else |
| Handles new phrasings | No | Yes | Yes |
| Predictable | Fully | Less | Critical parts fully |
| CanteenGo | Buttons: "Menu / Track order / Hours" | Understands "where's my dosa??" | Payment flow is rule-based; questions use AI |

```mermaid
flowchart LR
  U[User message]:::key --> R{Matches a rule?}
  R -- yes --> S[Scripted answer]:::ok
  R -- no --> M[AI understands intent]
  M --> C{Confident?}
  C -- yes --> A[AI answer]:::ok
  C -- no --> H[Hand over to a human]:::warn
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

### Components of an AI chatbot

```mermaid
flowchart LR
  U((User)):::key --> CH[Channel: app, WhatsApp, web]
  CH --> NLU[NLU: intent + entities]:::key
  NLU --> DM[Dialogue manager: state and next step]:::key
  DM <--> BE[Backend: orders DB, payment API]
  DM --> RG[Response generation]:::ok
  RG --> CH
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

| Component | Job | CanteenGo: "one masala dosa by 1 pm" |
|---|---|---|
| NLU (natural language understanding) | Find the **intent** and **entities** | Intent `place_order`; entities `item = masala dosa`, `time = 1 pm` |
| Dialogue manager | Track the conversation, decide the next step | Order is incomplete, so ask "pay by UPI or wallet?" |
| ML model | Improves understanding from data | Learns that "dosa plz" also means `place_order` |
| Backend integration | Do the real work | Create the order in the database |
| Response generation | Produce the reply | "Done! Order #482, ready at 1:00 pm." |

> [!note] Standard definition: natural language understanding
> "A subset of natural language processing that determines the intentions of something said or typed." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#natural-language-understanding))

## LLMs and modern chatbots

The course treats ChatGPT as one platform among many. Since 2023 it has become the way most new chatbots work.

> [!note] Standard definition: large language model
> "At a minimum, a language model having a very high number of parameters. More informally, any Transformer-based language model, such as Gemini or GPT." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#large-language-model))

> [!success] In simple words
> A model trained on huge amounts of text that predicts the next word so well it can answer questions, write and converse.

| | Intent-based bot (what the course teaches) | LLM-based bot |
|---|---|---|
| Understands | Only the intents you defined | Almost any phrasing |
| Answers | Written by you | Generated |
| Main risk | "Sorry, I didn't get that" | **Hallucination**: confident wrong answers |
| Facts come from | Your scripts and database | Training data, or **RAG** (your documents fetched at question time) |

> [!note] Standard definitions
> - **Hallucination:** "The production of plausible-seeming but factually incorrect output by a generative AI model that purports to be making an assertion about the real world." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#hallucination))
> - **RAG (retrieval-augmented generation):** "A technique for improving the quality of large language model (LLM) output by grounding it with sources of knowledge retrieved after the model was trained." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#retrieval-augmented-generation-rag))
> - **Agent:** "Software that can reason about user inputs in order to plan and execute actions on behalf of the user." ([Google ML Glossary](https://developers.google.com/machine-learning/glossary#agent))

> [!tip] ✅ Better alternative today
> For CanteenGo, a common modern design is an LLM for understanding and replies, **RAG** over the menu and canteen rules so answers stay factual, and **tools** (function calls) that actually place orders, with rules kept for payments. That is the hybrid idea from the course, rebuilt around an LLM.

## Chatbot platforms

| Platform | What it is | Status (checked Dec 2026) |
|---|---|---|
| Dialogflow (Google) | Intent and entity based bot builder | Active. The CX edition is now called **Conversational Agents** in Google's docs |
| ~~Microsoft Bot Framework~~ | SDK + Azure Bot Service | ⏭ outdated → Microsoft 365 Agents SDK |
| ~~IBM Watson Assistant~~ | Visual bot builder | ⏭ outdated → IBM watsonx Orchestrate |
| Rasa | Open-source framework you host yourself | Active |
| Botpress | Visual and open-source builder | Not checked |
| OpenAI API (ChatGPT models) | LLM API for generated conversation | Active; see [[Programming for Chatbot Development]] |

> [!quote]- ⏭ Outdated, skip: Microsoft Bot Framework
> The course lists Bot Framework as a main platform. Microsoft's own repository now says: "The Bot Framework SDK is being retired with final long term support ending December 2025." Its language service LUIS was retired on 31 March 2026 ([Bot Framework SDK README](https://github.com/microsoft/botframework-sdk), [Microsoft Learn: LUIS](https://learn.microsoft.com/en-us/azure/ai-services/luis/what-is-luis)).

> [!tip] ✅ Use today instead
> Microsoft points Bot Framework users to the **Microsoft 365 Agents SDK** (C#, JavaScript, Python). Details are in [[Chatbot Frameworks and Platforms]].

> [!quote]- ⏭ Outdated, skip: "IBM Watson Assistant"
> IBM's watsonx Assistant product page now redirects to **IBM watsonx Orchestrate**, described as "a comprehensive agent management platform" ([ibm.com, checked Dec 2026](https://www.ibm.com/products/watsonx-orchestrate)).

> [!tip] ✅ Use today instead
> Name **IBM watsonx Orchestrate** as IBM's current product, or pick a platform from [[Chatbot Frameworks and Platforms]].

## Steps to build a chatbot

```mermaid
flowchart LR
  P[1 Define purpose]:::key --> PL[2 Choose platform] --> D[3 Design conversation flows] --> T[4 Train NLU or write prompts] --> I[5 Integrate backend] --> TE[6 Test] --> DE[7 Deploy to channels] --> MO[8 Monitor and improve]:::ok
  MO -. failed conversations .-> T
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

1. **Purpose:** one clear job. CanteenGo: "order food and answer canteen questions", not "talk about anything".
2. **Platform:** no-code builder, framework, or LLM API ([[Chatbot Frameworks and Platforms]]).
3. **Flows:** the happy path, then what happens when the user is unclear.
4. **Train / prompt:** example phrases per intent, or a system prompt plus RAG documents.
5. **Integrate:** database, payment and notification APIs.
6. **Test:** real phrasings, typos, Hinglish ("dosa chahiye 1 baje").
7. **Deploy:** app, website, WhatsApp.
8. **Monitor:** read failed conversations and fix them.

## Measuring a chatbot

| Metric | Measures | Good sign |
|---|---|---|
| Resolution (containment) rate | % of issues solved without a human | High |
| Fallback rate | % of messages the bot didn't understand | Low |
| Intent recognition accuracy | % of messages mapped to the right intent | High |
| Average session duration | Time per conversation | Depends: short is good for "track order" |
| Retention rate | How often users come back | High |
| Conversion rate | % of chats that end in the goal (order, signup) | High |
| CSAT (customer satisfaction) | User rating after the chat | High |

> [!warning] Common mistake
> Chasing a high resolution rate by never handing over to a human. Users stuck in a loop leave. Always offer a way out to a person.

## Where chatbots are used

| Sector | Use | Example |
|---|---|---|
| Customer service | 24/7 answers, tickets | "Where is my refund?" |
| E-commerce | Product suggestions, order tracking | Conversational commerce: buy inside the chat |
| Banking | Balance, card block, fraud alerts | HDFC Bank's EVA (current status not checked) |
| Healthcare | Appointment booking, reminders | Symptom checkers (see the case-study box below) |
| Education | Tutoring, course help | Practice conversations |
| Government | Grievances, FAQs | e-governance help desks |

> [!quote]- ⏭ Outdated, skip: the Babylon Health case study
> The course presents the Babylon Health symptom-checker bot as a success story. Babylon's US branch filed for bankruptcy in August 2023 and the UK branch went into administration weeks later ([Wikipedia: Babylon Health](https://en.wikipedia.org/wiki/Babylon_Health)).

> [!tip] ✅ Use today instead
> Use Babylon as a warning, not a success story: a popular health bot still failed as a business. Check a case study's current status before you cite it.

> [!question] Unverified
> The course's other case studies (H&M's bot on Kik, Duolingo's chatbots) may also be discontinued; I couldn't verify their current status. Treat them as history, not current examples.

**Chatbot vs virtual assistant**

| | Chatbot | Virtual assistant |
|---|---|---|
| Scope | One business or task | General-purpose, many tasks |
| Example | CanteenGo's order bot | Alexa, Siri, Gemini |

> [!quote]- ⏭ Outdated, skip: "Google Assistant" as the example assistant
> On Android, iOS and Nest devices, Google Assistant is being mostly replaced by **Gemini** ([Wikipedia: Google Assistant](https://en.wikipedia.org/wiki/Google_Assistant)). More in [[Voice and Multimodal Chatbots]].

> [!tip] ✅ Use today instead
> Use **Gemini** as Google's example of a general-purpose assistant.

## Ethics, security and inclusion

> [!danger] Never do this
> - Pretend the bot is a human. Tell users they are talking to a bot.
> - Store chat logs containing personal data without consent or a retention limit. India's **Digital Personal Data Protection Act, 2023** and the EU's GDPR both regulate this.
> - Let a bot give medical, legal or financial advice without a human check.

| Concern | Risk | Fix |
|---|---|---|
| Bias | Unfair answers learned from data | Test across user groups; review training data |
| Privacy | Leaked personal data | Collect the minimum, encrypt, delete on schedule |
| Security | Prompt injection, fake commands | Validate inputs; the bot can't do what the user couldn't |
| Accessibility | Excludes screen-reader or low-literacy users | Voice option, simple language, screen-reader labels |
| Language and culture | Misreads Hinglish, slang, regional languages | Train and test on real local phrasing |

> [!question] Did you know?
> One of the first chatbots, ELIZA (1966, MIT), imitated a therapist using simple pattern rules. Many users still felt understood. People trusting a bot more than it deserves is a risk from the very first chatbot.

## Careers

AI engineer · NLP engineer · chatbot developer · conversation designer (writes the flows and the bot's tone) · ML engineer · data annotator · prompt engineer.

## Sources

- [Google Machine Learning Glossary](https://developers.google.com/machine-learning/glossary): artificial intelligence, machine learning, natural language understanding, large language model, hallucination, RAG, agent
- [Microsoft Bot Framework SDK README](https://github.com/microsoft/botframework-sdk) (retirement notice) and [Microsoft Learn: LUIS](https://learn.microsoft.com/en-us/azure/ai-services/luis/what-is-luis)
- [IBM watsonx Orchestrate](https://www.ibm.com/products/watsonx-orchestrate)
- [Google Cloud: Dialogflow CX docs](https://cloud.google.com/dialogflow/cx/docs) (Conversational Agents)
- [Wikipedia: Babylon Health](https://en.wikipedia.org/wiki/Babylon_Health), [Wikipedia: Google Assistant](https://en.wikipedia.org/wiki/Google_Assistant)
