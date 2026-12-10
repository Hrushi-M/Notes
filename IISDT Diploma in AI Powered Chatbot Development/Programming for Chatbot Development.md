---
tags:
  - chatbots
  - python
  - programming
  - course/iisdt-ai-chatbot
aliases:
  - Chatbot Programming
  - IISDT Chatbot Module 5
source: "IISDT - Diploma in AI Powered Chatbot Development, Module 5"
module: 5
created: 2026-12-11
---

# Programming for Chatbot Development

The code side of a chatbot: Python and JavaScript, calling LLM APIs, APIs and webhooks, memory, conversation design, databases, debugging, and when no-code tools are enough.

**Previous:** [[Chatbot Frameworks and Platforms]] · **Next:** [[Voice and Multimodal Chatbots]]

> [!abstract] At a glance
> - **Python** for the brain (NLP, ML, LLM calls, backend). **JavaScript** for the chat window, and for Node backends. **No-code** (Zapier, Landbot) for simple flows.
> - Call LLMs with the **current SDK** (`client = OpenAI()`); the course's `openai.ChatCompletion` no longer works.
> - Your bot talks to other systems through **APIs** (it asks) and **webhooks** (they tell it).
> - **Memory:** short-term (this conversation) and long-term (the user's profile). Keep both bounded and private.
> - Production basics: timeouts, retries, fallbacks, logging, parameterized SQL, no secrets in code, no Flask debug mode.

```mermaid
flowchart LR
  UI[Chat UI: HTML + JavaScript]:::key -- POST /chat --> API[Python backend: Flask or FastAPI]
  API --> MEM[(Session memory)]
  API --> NLP[Intent rules / ML / LLM API]
  API --> EXT[External APIs: payment, SMS]
  API --> DB[(Database)]
  NLP --> API
  API -- reply JSON --> UI
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
```

> [!example] Running example: CanteenGo's chatbot (made up)
> Same canteen bot. This note builds its backend: memory per student, an LLM fallback for open questions, and order lookups in a database.

---

## Choosing a language

| | Python | JavaScript | No-code (Zapier, Make, Landbot) |
|---|---|---|---|
| Best for | NLP, ML, LLM calls, backend APIs | Chat widget in the browser; Node.js backends | Simple flows, connecting apps |
| Key libraries | Flask/FastAPI, spaCy, transformers, `openai` | `fetch`, Socket.IO, React | Built-in blocks |
| Limit | Needs a separate frontend | Weaker ML ecosystem | Gets messy past ~20 branches; per-task pricing |
| CanteenGo | Order logic, intent model | Chat bubble on the website | Send a Google Sheets row when an order is placed |

## Three ways to make a Python bot reply

| Approach | How it picks a reply | Good for |
|---|---|---|
| Rules (dict, regex) | `if "hours" in text:` | Fixed FAQs |
| Retrieval (ChatterBot, fuzzy match) | Finds the closest known statement and returns its stored reply | Small FAQ bots, learning |
| Generative (LLM API) | The model writes the reply | Open questions |

> [!question] Did you know?
> **ChatterBot**, used in the course, is still maintained: version 1.2.19 was released on 27 November 2026 and supports Python 3.10–3.14 ([PyPI: ChatterBot](https://pypi.org/project/ChatterBot/), checked Dec 2026). It is a retrieval bot. It never writes new sentences; it picks from what it was trained on.

### Fuzzy matching for typos

> [!example] Real output (`thefuzz` 0.22.1)
> ```python
> # Match a misspelled menu item to the closest real one.
> from thefuzz import process
> menu = ["masala dosa", "idli", "cold coffee", "veg sandwich", "pav bhaji"]
> for typo in ["masla dosa", "cofee", "paav bhaji", "pizza"]:
>     print(typo, "->", process.extractOne(typo, menu))
> ```
> | Typed | Best match | Score |
> |---|---|---|
> | masla dosa | masala dosa | 95 |
> | cofee | cold coffee | 72 |
> | paav bhaji | pav bhaji | 95 |
> | pizza | pav bhaji | **51** ❌ |
>
> "pizza" still gets *a* match. Always set a cutoff, `process.extractOne(typo, menu, score_cutoff=80)`, which returns `None` below 80, and then ask the user.

> [!quote]- ⏭ Outdated, skip: `from fuzzywuzzy import process`
> The `fuzzywuzzy` repository is archived ([seatgeek/fuzzywuzzy](https://github.com/seatgeek/fuzzywuzzy)) and its last PyPI release was February 2020.

> [!tip] ✅ Use today instead
> `pip install thefuzz`, then `from thefuzz import process`. Same API, from the same maintainers ([seatgeek/thefuzz](https://github.com/seatgeek/thefuzz)). For heavy use, `rapidfuzz` is a faster alternative (not checked here).

### Calling an LLM API

> [!quote]- ⏭ Outdated, skip: `openai.ChatCompletion.create(...)` and `openai.api_key = "..."`
> The course's OpenAI code (three places in this module, and in [[Machine Learning and AI for Chatbots]]) fails on the current SDK. Tested with `openai` 3.66.0: the call raises `APIRemovedInV1` with "You tried to access openai.ChatCompletion, but this is no longer supported in openai>=1.0.0". OpenAI's migration guide maps it to `client.chat.completions.create()` ([openai-python discussion #742](https://github.com/openai/openai-python/discussions/742)). The course's model `gpt-4o-mini` is deprecated, with shutdown on 14 January 2027 ([OpenAI: Deprecations](https://platform.openai.com/docs/deprecations)).

> [!tip] ✅ Use today instead
> ```python
> # Ask an LLM about the canteen, using the current OpenAI SDK.
> import os
> from openai import OpenAI
>
> client = OpenAI(timeout=20, max_retries=2)   # reads OPENAI_API_KEY from the environment
>
>
> def ask_llm(question: str) -> str:
>     """Return the model's answer, limited to canteen topics."""
>     response = client.responses.create(
>         model=os.environ["OPENAI_MODEL"],    # set the model in config, not in code
>         instructions="You are CanteenGo's assistant. Answer only about the canteen menu, hours and orders.",
>         input=question,
>     )
>     return response.output_text
> ```
> Checked with `openai` 3.66.0: `client.responses.create` and `client.chat.completions.create` both exist. **Not run against the API** (it needs a key). The SDK's default read timeout is 600 seconds, far too long for a chat, so set `timeout` yourself.

> [!danger] Security risk: API keys in code
> The course writes `openai.api_key = "your_api_key_here"` in the source file. Anyone who finds a key in a public repo can run up charges on your account. Keep it in an environment variable (`export OPENAI_API_KEY=...` or a `.env` file listed in `.gitignore`).

## Exposing the bot: Flask

The webhook in [[Chatbot Frameworks and Platforms]] is the pattern: one `POST /chat` endpoint takes JSON in and returns JSON out.

> [!danger] Security risk: `app.run(debug=True)`
> The course runs Flask with `debug=True`. Flask's docs: "The debugger allows executing arbitrary Python code from the browser. It is protected by a pin, but still represents a major security risk. Do not run the development server or debugger in a production environment." ([Flask Quickstart](https://flask.palletsprojects.com/en/stable/quickstart/)). Use debug mode only on your laptop, and a production server such as gunicorn when deploying.

**The JavaScript side** (illustrative; not run here):

```javascript
// Send the user's message to the backend and show the bot's reply.
async function send(text) {
  const res = await fetch("/chat", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ user_id: "asha", text }),
  });
  if (!res.ok) return showBubble("bot", "Sorry, something went wrong. Try again.");
  const { reply } = await res.json();
  showBubble("bot", reply);   // showBubble: your function that adds a chat bubble to the page
}
```

## APIs and webhooks

> [!note] Standard definitions
> - **API:** "a set of features and rules that exist inside a software program (the application) enabling interaction with it through software - as opposed to a human user interface." ([MDN: API](https://developer.mozilla.org/en-US/docs/Glossary/API))
> - **Webhook:** "a method of augmenting or altering the behavior of a web page or web application with custom callbacks." ([Wikipedia: Webhook](https://en.wikipedia.org/wiki/Webhook))
> - **JSON:** "JavaScript Object Notation (JSON) is a data-interchange format." ([MDN: JSON](https://developer.mozilla.org/en-US/docs/Glossary/JSON))

> [!success] In simple words
> With an **API**, your bot calls another system: "what's the weather?" With a **webhook**, the other system calls your bot when something happens: "payment succeeded". APIs are like phoning someone; webhooks are like them calling you back.

```mermaid
sequenceDiagram
  participant U as Student
  participant B as CanteenGo bot
  participant P as Payment service
  U->>B: Pay for order 482
  B->>P: API call: create payment link
  P-->>B: link
  B-->>U: Here is your UPI link
  U->>P: Pays
  P->>B: Webhook: payment succeeded
  B-->>U: Paid! Your dosa is being made
```

| Problem | Symptom | Fix |
|---|---|---|
| Slow API | Bot hangs | Set a timeout (3–20 s); reply "still checking…" |
| Rate limit | HTTP 429 | Retry after a wait that doubles each time (exponential backoff); cache answers |
| API down | Errors | Fallback reply plus a human handover; log the error |
| Bad data | Crash on a missing field | Validate the response; use `.get()` with defaults |

> [!note] Standard definition
> **429 Too Many Requests:** "indicates the client has sent too many requests in a given amount of time." ([MDN: 429](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/429))

## Memory and data structures

| Memory | Lives | Holds | Structure |
|---|---|---|---|
| Short-term | This conversation | Last few turns, slots being filled | `dict` per user + `deque(maxlen=N)` |
| Long-term | Across sessions | Name, usual order, language | Database row per user |
| Knowledge | Shared by all | Menu, rules, FAQ | Database or vector store (RAG) |

> [!example] Tested: per-user memory with slot filling (Python 3.14, standard library only)
> ```python
> # Per-user chatbot memory: recent turns plus the slots collected so far.
> from collections import deque
>
> MENU = ("dosa", "idli", "coffee")
> SESSIONS = {}  # shortcut: in-process dict, lost on restart; use Redis or a database in production
>
>
> def get_session(user_id):
>     """Return this user's session, creating it on first contact."""
>     return SESSIONS.setdefault(user_id, {"history": deque(maxlen=6), "slots": {}})
>
>
> def handle(user_id, text):
>     """Store the message, fill any slots it contains, and ask for what is still missing."""
>     s = get_session(user_id)
>     s["history"].append(("user", text))
>     for word in text.lower().split():
>         if word in MENU:
>             s["slots"]["item"] = word
>         elif word.isdigit():
>             s["slots"]["qty"] = int(word)
>     slots = s["slots"]
>     if "item" not in slots:
>         reply = f"What would you like? We have {', '.join(MENU)}."
>     elif "qty" not in slots:
>         reply = f"How many {slots['item']}?"
>     else:
>         reply = f"Order: {slots['qty']} x {slots['item']}. Confirm?"
>     s["history"].append(("bot", reply))
>     return reply
> ```
> | User | Says | Bot |
> |---|---|---|
> | asha | hi | What would you like? We have dosa, idli, coffee. |
> | asha | one dosa please | How many dosa? |
> | ravi | coffee | How many coffee? |
> | asha | 2 | Order: 2 x dosa. Confirm? |
> | ravi | 3 | Order: 3 x coffee. Confirm? |
>
> Two users talk at once without mixing their orders, and history stops growing at 6 turns. Two weaknesses show: "**one** dosa" wasn't read as a quantity, because only digits count, and "dosa" was matched but "dosas" wouldn't be. Real bots use an NER model or an LLM for slots ([[Fundamentals of Natural Language Processing (NLP)]]).

> [!warning] Common mistake: unbounded memory
> Sending the *whole* chat history to an LLM every turn grows cost and latency forever and eventually overflows the context window. Keep the last N turns, plus a short summary of older ones.

## Conversation design

| Principle | Do | Don't |
|---|---|---|
| Set expectations | "I can order food, track orders and tell you hours." | Pretend it can do anything |
| One question at a time | "Which item?" then "What time?" | Ask for item, time, payment and name at once |
| Confirm before acting | "2 dosas, ₹120, pickup 1 pm. Confirm?" | Charge without confirming |
| Recover from errors | "Did you mean masala dosa or plain dosa?" | "Invalid input." |
| Handle several intents | "Order a dosa and tell me if you're open Sunday" → do both, in order | Ignore the second request |
| Small talk | A short friendly reply, then steer back to the task | Long off-topic chats |
| Escape hatch | "Type *human* to talk to staff" | Endless loops |
| Accessibility | Plain language, buttons and text, screen-reader labels | Information only in images or emoji |

> [!danger] Privacy
> Ask only for data the task needs, say why, and delete chat logs on a schedule. India's Digital Personal Data Protection Act, 2023 applies to personal data from users in India.

## Databases

| Option | Good for | Watch out |
|---|---|---|
| Google Sheets / Airtable / Notion (no-code) | Prototypes, staff-editable menus | Rate limits; no real transactions |
| SQLite / PostgreSQL | Orders, users: anything relational | Needs a schema and migrations |
| MongoDB / Firebase | Flexible chat logs and profiles | Easy to make inconsistent |
| Redis | Fast session memory with expiry | Memory-bound; not the only copy of important data |

> [!note] Standard definition
> **SQL injection:** "A SQL injection attack consists of insertion or "injection" of a SQL query via the input data from the client to the application." ([OWASP](https://owasp.org/www-community/attacks/SQL_Injection))

> [!danger] Tested: why chatbots must use parameterized queries
> A user types the order id `482' OR '1'='1`:
> ```python
> # Unsafe: user text is pasted into the SQL string.
> db.execute(f"SELECT id, user, status FROM orders WHERE id = '{evil}'")
> # -> [('482', 'asha', 'ready'), ('483', 'ravi', 'cooking')]   EVERY user's order leaks
>
> # Safe: the value is passed separately and treated as data.
> db.execute("SELECT id, user, status FROM orders WHERE id = ?", (evil,))
> # -> []
> ```
> (Run with Python's built-in `sqlite3` on 2026-12-11.) Chat input is user input: never build SQL from it with f-strings.

## Debugging and error handling

| Symptom | Likely cause | Fix |
|---|---|---|
| Wrong intent | Too few or too similar training phrases | Add varied examples; read the confusion matrix ([[Machine Learning and AI for Chatbots]]) |
| Slot not extracted | Unusual wording ("one", "dosas") | Better entity extraction; test real phrasings |
| Bot loops | Missing exit from a flow | Add a fallback count: after 2 failures, hand over |
| No reply | API timeout or exception | Timeouts, `try/except`, a fallback message |
| Works for you, fails for users | Tested only on your own phrasing | Collect real chat logs; test Hinglish and typos |

**Log** every turn: time, user id (hashed), intent, confidence, reply, and errors. That is the data the monitoring step in [[Introduction to AI and Chatbot Technology]] needs.

## No-code and automation

| Tool | Role | Status |
|---|---|---|
| Zapier / Make | Connect apps: "new order → add row → send SMS" | Not checked |
| Landbot, Tars, ManyChat | Visual chatbot builders | Not checked |
| ~~Microsoft Power Virtual Agents~~ | Microsoft's no-code bot builder | ⏭ outdated → Microsoft Copilot Studio |

> [!quote]- ⏭ Outdated, skip: "Power Virtual Agents"
> Microsoft's Power Virtual Agents documentation URL now opens the **Microsoft Copilot Studio** documentation ([learn.microsoft.com/power-virtual-agents](https://learn.microsoft.com/en-us/power-virtual-agents/), checked Dec 2026).

> [!tip] ✅ When to leave no-code
> Move to code when you need custom NLP, complex branching, tests, version control, or costs that don't grow per task.

## Sources

- [PyPI: ChatterBot](https://pypi.org/project/ChatterBot/), [seatgeek/fuzzywuzzy](https://github.com/seatgeek/fuzzywuzzy), [seatgeek/thefuzz](https://github.com/seatgeek/thefuzz)
- [openai-python README](https://github.com/openai/openai-python), [v1 migration guide (#742)](https://github.com/openai/openai-python/discussions/742), [OpenAI: Deprecations](https://platform.openai.com/docs/deprecations)
- [Flask Quickstart](https://flask.palletsprojects.com/en/stable/quickstart/)
- MDN: [API](https://developer.mozilla.org/en-US/docs/Glossary/API), [JSON](https://developer.mozilla.org/en-US/docs/Glossary/JSON), [429](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/429); [Wikipedia: Webhook](https://en.wikipedia.org/wiki/Webhook); [OWASP: SQL Injection](https://owasp.org/www-community/attacks/SQL_Injection)
- [Microsoft Learn: Power Virtual Agents → Copilot Studio](https://learn.microsoft.com/en-us/power-virtual-agents/)
- Code outputs: run locally on 2026-12-11 (Python 3.14, openai 3.66.0, thefuzz 0.22.1, sqlite3)
