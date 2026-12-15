---
tags:
  - chatbots
  - platforms
  - course/iisdt-ai-chatbot
aliases:
  - Chatbot Platforms
  - IISDT Chatbot Module 4
source: "IISDT - Diploma in AI Powered Chatbot Development, Module 4"
module: 4
created: 2026-12-11
---

# Chatbot Frameworks and Platforms

The tools for building a chatbot (Dialogflow, Microsoft's stack, IBM, Rasa, Amazon Lex) and the channels that carry it (Messenger, WhatsApp, Telegram). This module has the most outdated content in the course: check every platform's status before using it.

**Previous:** [[Machine Learning and AI for Chatbots]] · **Next:** [[Programming for Chatbot Development]]

> [!abstract] At a glance
> - **Platform** = NLU + dialogue management + integrations, so you don't build them yourself. **Channel** = where users chat (WhatsApp, Telegram, website).
> - Still active: **Dialogflow** (ES; CX is now **Conversational Agents**), **Rasa**, **Amazon Lex V2**.
> - Retired or replaced: **Microsoft Bot Framework, LUIS, QnA Maker, Composer** (→ Microsoft 365 Agents SDK, Azure AI Language), **IBM Watson Assistant** (→ watsonx Orchestrate), **Rasa X** (→ Rasa Enterprise, inactive).
> - Every platform calls your code through a **webhook** to do real work (check the menu, place the order).
> - Channels have rules: WhatsApp and Messenger allow free-form replies only within **24 hours** of the user's last message.

```mermaid
flowchart LR
  subgraph Channels
    WA[WhatsApp]
    TG[Telegram]
    WEB[Website widget]
  end
  WA --> PL
  TG --> PL
  WEB --> PL
  PL[Platform: NLU + dialogue]:::key -- webhook --> BE[Your backend: fulfillment]:::ok
  BE --> DB[(Orders DB)]
  BE --> PAY[Payment API]
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo's chatbot (made up)
> CanteenGo wants its ordering bot on WhatsApp (most students use it) and the college website. Which platform should it use?

---

## Choosing a platform

| Option | You get | You give up | CanteenGo fit |
|---|---|---|---|
| **Cloud NLU platform** (Dialogflow, Lex) | Hosted NLU, visual console, ready channel integrations | Vendor lock-in, pay per request | Good for a quick start |
| **Open-source framework** (Rasa) | Full control, self-hosting, data stays with you | You run the servers and the ML | Good if data must stay on college servers |
| **LLM API + your own code** (OpenAI, Anthropic, Google) | Understands anything; little training data needed | You design the guardrails, cost per token | Good for open questions about the menu |
| **No-code builders** (ManyChat, Botpress; status not checked) | Fastest to launch | Limited logic | Good for a marketing bot |

> [!tip] ✅ Rule of thumb today
> Start with the simplest option that meets your privacy and cost limits. Many teams now use an LLM for understanding with rule-based flows for anything involving money. Rasa's own docs now lead with that hybrid ("natural language instructions where that's enough, and deterministic guarantees when there's no room for ambiguity", [rasa.com/docs](https://rasa.com/docs/)).

## Dialogflow (Google)

> [!note] Standard definition
> "Dialogflow is a natural language understanding platform that makes it easy to design and integrate a conversational user interface into your mobile app, web application, device, bot, interactive voice response system, and so on." ([Google Cloud: Dialogflow ES docs](https://cloud.google.com/dialogflow/es/docs))

| Concept | Meaning | CanteenGo |
|---|---|---|
| Agent | One bot | "CanteenGo Assistant" |
| Intent | One thing the user wants | `place_order`, `track_order`, `hours` |
| Training phrases | Example messages per intent | "one dosa please", "I want 2 idlis" |
| Entity | Typed slot value | `@menu_item` = dosa, idli…; `@sys.number` |
| Context | Remembers where the conversation is | After `place_order`, "make it 3" updates the quantity |
| Fulfillment | Calls your webhook for dynamic replies | Check stock, compute price |

> [!note] Standard definition: fulfillment
> "When you enable fulfillment for an intent, Dialogflow responds to that intent by calling a service that you define." ([Google Cloud: Fulfillment](https://cloud.google.com/dialogflow/es/docs/fulfillment-overview))

**ES vs CX**

| | Dialogflow ES | Dialogflow CX (now "Conversational Agents") |
|---|---|---|
| Model | Intents + contexts | Flows + pages: a visual state machine |
| Best for | Small and medium bots | Large bots with many paths, several teams |
| Versioning | Basic | Versions and environments built in |

> [!quote]- ⏭ Outdated, skip: the name "Dialogflow CX"
> Google's CX docs now link to the "Conversational Agents console" ([Google Cloud: Dialogflow CX docs](https://cloud.google.com/dialogflow/cx/docs), checked Dec 2026).

> [!tip] ✅ Use today instead
> Same product, new name: search for **Conversational Agents** in Google Cloud when you look for current guides.

> [!example] A tested Dialogflow ES webhook (Flask 3, run locally on 2026-12-11)
> ```python
> # Minimal Dialogflow ES fulfillment webhook for CanteenGo's place_order intent.
> from flask import Flask, request, jsonify
>
> app = Flask(__name__)
> MENU = {"masala dosa": 60, "idli": 40, "cold coffee": 50}
>
>
> @app.post("/webhook")
> def webhook():
>     """Read the matched intent and parameters, return a fulfillment reply."""
>     body = request.get_json(silent=True) or {}          # tolerate a missing or invalid body
>     result = body.get("queryResult", {})
>     intent = result.get("intent", {}).get("displayName")
>     params = result.get("parameters", {})
>     if intent != "place_order":
>         return jsonify({"fulfillmentText": "Sorry, I can only take orders right now."})
>     item = str(params.get("item", "")).lower()
>     if item not in MENU:
>         return jsonify({"fulfillmentText": f"We don't have '{item}'. Try: {', '.join(MENU)}."})
>     qty = int(params.get("quantity") or 1)
>     return jsonify({"fulfillmentText": f"{qty} x {item} = ₹{qty * MENU[item]}. Confirm?"})
> ```
> | Sent to `/webhook` | Reply |
> |---|---|
> | `place_order`, item "Masala Dosa", quantity 2 | `2 x masala dosa = ₹120. Confirm?` |
> | `place_order`, item "pizza" | `We don't have 'pizza'. Try: masala dosa, idli, cold coffee.` |
> | intent `hours`, empty body, or non-JSON body | `Sorry, I can only take orders right now.` |
>
> The request and reply field names (`queryResult`, `parameters`, `fulfillmentText`) follow [Google's webhook format](https://cloud.google.com/dialogflow/es/docs/fulfillment-webhook).

## Microsoft's stack

> [!quote]- ⏭ Outdated, skip: Bot Framework SDK, Composer, LUIS, QnA Maker
> The course teaches Bot Framework (`botbuilder`, `ActivityHandler`, `BotFrameworkAdapter`), Bot Framework Composer, Emulator, LUIS and QnA Maker. All are retired or archived:
> - **Bot Framework SDK:** "being retired with final long term support ending December 2025" ([microsoft/botframework-sdk](https://github.com/microsoft/botframework-sdk))
> - **Bot Framework Composer:** repository archived ([microsoft/BotFramework-Composer](https://github.com/microsoft/BotFramework-Composer))
> - **LUIS:** "fully retired on March 31, 2026" ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/ai-services/luis/what-is-luis))
> - **QnA Maker:** "retired on the October 31, 2025" ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/ai-services/qnamaker/overview/overview))

> [!tip] ✅ Use today instead
> | Old | Microsoft's replacement |
> |---|---|
> | Bot Framework SDK | **Microsoft 365 Agents SDK** (C#, JavaScript, Python) |
> | LUIS | **Conversational language understanding (CLU)** in Azure AI Language |
> | QnA Maker | **Question answering** in Azure AI Language |
>
> "The Microsoft 365 Agents SDK is a development framework for building conversational agents." ([Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/agents-sdk/agents-sdk-overview))

**Ideas from the course that still apply**, because they carried over into the Agents SDK and most other frameworks:

| Idea | Meaning |
|---|---|
| Activity | Every event (a message, a user joining, typing) is an "activity" object |
| Turn | One user message plus the bot's handling of it |
| Dialogs | Reusable multi-step conversations (ask item → ask time → confirm) |
| Adaptive Cards | JSON-defined rich cards with buttons, shown in Teams and other channels |

## IBM Watson Assistant

> [!quote]- ⏭ Outdated, skip: "IBM Watson Assistant"
> IBM's watsonx Assistant product page now redirects to **IBM watsonx Orchestrate**, "a comprehensive agent management platform" ([ibm.com](https://www.ibm.com/products/watsonx-orchestrate), checked Dec 2026). The course's concepts (intents, entities, dialog nodes, Watson Discovery for document search) describe the older product.

> [!tip] ✅ Use today instead
> Use IBM watsonx Orchestrate only if your employer is already on IBM. For learning, Dialogflow or Rasa teach the same concepts for free.

## Rasa (open source)

> [!note] Definition (project description)
> "Open source machine learning framework to automate text- and voice-based conversations: NLU, dialogue management, connect to Slack, Facebook, and more" ([RasaHQ/rasa on GitHub](https://github.com/RasaHQ/rasa))

> [!success] In simple words
> Dialogflow you can run on your own server. You write the training data and rules as YAML files and custom logic in Python, and nothing leaves your machine.

```mermaid
flowchart LR
  U((User)):::key --> CH[Channel connector]
  CH --> NLU[NLU pipeline: intent + entities]
  NLU --> DM[Dialogue policies: rules, stories, forms]
  DM --> AS[Action server: your Python]:::ok
  AS --> API[(Menu, orders)]
  DM --> R[Response]
  R --> CH
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

| File | Holds | CanteenGo |
|---|---|---|
| `nlu.yml` | Training phrases per intent | `place_order`: "one dosa please" |
| `domain.yml` | Intents, entities, slots, responses, forms | Slot `item`, response `utter_confirm` |
| `rules.yml` | Fixed paths that always happen | Greet → show the menu button |
| `stories.yml` | Example conversations to learn from | Order → ask time → confirm |
| `actions.py` | Custom actions (Python) | Check stock, create the order |
| `config.yml` | NLU pipeline and policies | Tokenizer, DIET classifier |

```yaml
# nlu.yml: training phrases (illustrative; not run here)
version: "3.1"
nlu:
- intent: place_order
  examples: |
    - one [masala dosa](item) please
    - i want 2 [idli](item)
    - order a [cold coffee](item)
```

Commands: `rasa init` (new project) · `rasa train` · `rasa shell` (chat in the terminal) · `rasa run actions` (start the action server).

**Forms** collect required slots one by one ("Which item?" → "What time?") before running an action. This is slot filling from [[Fundamentals of Natural Language Processing (NLP)]].

> [!quote]- ⏭ Outdated, skip: Rasa X
> The course uses Rasa X to review conversations and improve the bot. Its deployment repository now describes it as the "Rasa Enterprise Helm chart" and hasn't been updated since April 2024 ([RasaHQ/rasa-x-helm](https://github.com/RasaHQ/rasa-x-helm)). Rasa's current docs don't mention Rasa X at all.

> [!tip] ✅ What Rasa offers now
> Rasa's docs (checked Dec 2026) lead with **Mantle**, an orchestrator that runs "skills" written as natural-language instructions, and **CALM** for Rasa Pro and Studio. The classic intent-and-stories approach above is still in the open-source `rasa` package. Learn the classic one first: the concepts carry over.

## Amazon Lex V2

> [!note] Standard definition
> "Amazon Lex V2 is an AWS service for building conversational interfaces for applications using voice and text." ([AWS: What is Amazon Lex V2?](https://docs.aws.amazon.com/lexv2/latest/dg/what-is.html))

| Lex term | Same as |
|---|---|
| Bot / locale | Agent, per language |
| Intent + utterances | Intent + training phrases |
| Slot + slot type | Entity |
| Lambda fulfillment | Webhook, but an AWS Lambda function |

Choose Lex when the rest of the system already runs on AWS (Lambda, DynamoDB, Amazon Connect call centres).

## Channels

### WhatsApp

| Rule | Meaning |
|---|---|
| Customer service window | Free-form replies are allowed only in "an open 24-hour customer service window, which opens and resets with each user message" ([Meta: WhatsApp pricing](https://developers.facebook.com/docs/whatsapp/pricing)) |
| Template messages | Outside the window, the business can only send pre-approved templates ("Your order #482 is ready") |
| Opt-in | You need "opt-in permission from the recipient" before messaging them ([WhatsApp Business Messaging Policy](https://business.whatsapp.com/policy)) |

> [!quote]- ⏭ Outdated, skip: "WhatsApp charges per conversation, in 24-hour blocks"
> Meta's pricing page: "Effective July 1, 2025 – Meta charges on a **per-message basis**" and "only for messages from businesses to users" ([Meta: WhatsApp pricing](https://developers.facebook.com/docs/whatsapp/pricing), checked Dec 2026).

> [!tip] ✅ Use today instead
> Check Meta's pricing page for current per-message rates by category (marketing, utility, authentication) and country before estimating costs. Twilio's WhatsApp sandbox, used in the course, is still a quick way to test.

### Facebook Messenger

Messenger has the same window idea. Replies are free inside the **standard messaging window**; "For most user actions, it lasts 24 hours", and up to 7 days after a Click-to-Messenger ad. Outside it you need an allowed **message tag**, and tags "may not be used to send promotional content" ([Meta: Send messages](https://developers.facebook.com/docs/messenger-platform/send-messages), checked Dec 2026).

> [!quote]- ⏭ Outdated, skip: the course's `post_purchase_update` message tag
> "Effective April 27th, 2026, all API requests containing the Message Tags CONFIRMED_EVENT_UPDATE, ACCOUNT_UPDATE, and POST_PURCHASE_UPDATE will receive error code 100." ([Meta: Send messages](https://developers.facebook.com/docs/messenger-platform/send-messages))

> [!tip] ✅ Use today instead
> For order updates outside the window, use **Utility Messages**: pre-approved templates "that include orders, account updates, and appointments". For a human taking over, the Human Agent tag allows replies "within a 7-day period" (same page).

> [!quote]- ⏭ Outdated, skip: `https://graph.facebook.com/v12.0/me/messages`
> The course's Messenger code pins Graph API **v12.0**. Meta lists v12.0 as released 14 September 2021 and available until **8 February 2024**. The newest version is v26.0, released 29 July 2026 ([Meta: Graph API versions](https://developers.facebook.com/docs/graph-api/changelog/versions)).

> [!tip] ✅ Use today instead
> Put the API version in a config value (`GRAPH_API_VERSION=v26.0`) and check Meta's versions page when you start a project. In Meta's table each version stays available for a little over two years.

### Telegram

> [!note] Standard definition
> "Bots are small applications that run entirely within the Telegram app." ([Telegram: Bots](https://core.telegram.org/bots))

The easiest channel to start with: free, no business verification, and you get a token from **@BotFather** in a minute. The course's `python-telegram-bot` code uses `ApplicationBuilder`, the current async API (checked: imports fine in python-telegram-bot 22.8).

> [!danger] Security risk: tokens and webhooks
> - The course puts `"YOUR_TELEGRAM_BOT_TOKEN"` and access tokens straight into code. Read them from environment variables (`os.environ["TELEGRAM_BOT_TOKEN"]`) and keep `.env` in `.gitignore`. A pushed token lets anyone control your bot.
> - A webhook is a public URL. Verify each request really comes from the platform: Meta signs payloads with an `X-Hub-Signature-256` header ([Meta: Webhooks](https://developers.facebook.com/docs/graph-api/webhooks/getting-started)). Check the signature before trusting the body.

## Platform status summary (checked Dec 2026)

| Platform | Status | If outdated, use |
|---|---|---|
| Dialogflow ES | Active | (CX = Conversational Agents for big bots) |
| Rasa (open source) | Active; company focus is Rasa Pro / CALM / Mantle | |
| Amazon Lex V2 | Active | |
| ~~Microsoft Bot Framework + Composer~~ | ⏭ outdated | Microsoft 365 Agents SDK |
| ~~LUIS~~ / ~~QnA Maker~~ | ⏭ outdated | Azure AI Language: CLU / question answering |
| ~~IBM Watson Assistant~~ | ⏭ outdated | IBM watsonx Orchestrate |
| ~~Rasa X~~ | ⏭ outdated | Rasa Pro / Studio |
| Botpress, ManyChat, Kore.ai, Wit.ai | Not checked | Check before using |

## Sources

- [Google Cloud: Dialogflow ES](https://cloud.google.com/dialogflow/es/docs), [fulfillment](https://cloud.google.com/dialogflow/es/docs/fulfillment-overview), [webhook format](https://cloud.google.com/dialogflow/es/docs/fulfillment-webhook), [Dialogflow CX](https://cloud.google.com/dialogflow/cx/docs)
- [microsoft/botframework-sdk](https://github.com/microsoft/botframework-sdk), [microsoft/BotFramework-Composer](https://github.com/microsoft/BotFramework-Composer), Microsoft Learn: [LUIS](https://learn.microsoft.com/en-us/azure/ai-services/luis/what-is-luis), [QnA Maker](https://learn.microsoft.com/en-us/azure/ai-services/qnamaker/overview/overview), [Microsoft 365 Agents SDK](https://learn.microsoft.com/en-us/microsoft-365/agents-sdk/agents-sdk-overview)
- [IBM watsonx Orchestrate](https://www.ibm.com/products/watsonx-orchestrate)
- [RasaHQ/rasa](https://github.com/RasaHQ/rasa), [RasaHQ/rasa-x-helm](https://github.com/RasaHQ/rasa-x-helm), [Rasa docs](https://rasa.com/docs/)
- [AWS: Amazon Lex V2](https://docs.aws.amazon.com/lexv2/latest/dg/what-is.html)
- Meta: [WhatsApp pricing](https://developers.facebook.com/docs/whatsapp/pricing), [Graph API versions](https://developers.facebook.com/docs/graph-api/changelog/versions), [Webhooks](https://developers.facebook.com/docs/graph-api/webhooks/getting-started); [Telegram: Bots](https://core.telegram.org/bots)
