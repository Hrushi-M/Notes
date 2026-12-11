---
tags:
  - software-engineering
  - web-development
  - devtools
  - course/ibm-intro-software-engineering
aliases:
  - Front-end and back-end development
  - IBM Software Engineering Module 2
source: "IBM - Introduction to Software Engineering (Coursera), Module 2"
module: 2
created: 2026-12-11
---

# Introduction to Software Development

How web and cloud apps are split into front end and back end, how developers work together (teams, squads, pair programming), the tools they use (IDEs, Git, libraries, frameworks, CI/CD, build tools, package managers), and how technologies combine into software stacks.

**Next:** [[Basics of Programming]]

> [!abstract] At a glance
> - The **front end** runs in the browser (HTML, CSS, JavaScript, plus frameworks like React). The **back end** runs on the server (APIs, business logic, authentication, database). **Full stack** = both.
> - Teams beat solo work: shared goals, code reviews, retrospectives. **Squads** are small Agile teams; **pair programming** puts two developers on one task.
> - Core tools: an **IDE**, **Git** for version control, **libraries** (you call them) and **frameworks** (they call you), **CI/CD**, **build tools** and **package managers**.
> - A **software stack** is the set of technologies an app runs on: LAMP, MEAN, MERN, MEVN, Django, Rails, ASP.NET.
> - Several course items are dated or wrong; they're marked ⏭ below. In short: Atom and Brackets are discontinued, Sass `@import` is deprecated, React now has its own foundation, and Backbone and WebAssembly are misfiled.

```mermaid
flowchart LR
  U[Student's phone]:::key --> FE[Front end: HTML CSS JS]
  FE -->|HTTP request| BE[Back end: routes and APIs]:::key
  BE --> DB[(Database)]
  BE -->|JSON response| FE
  T[Team: squad and pairs] --> TOOLS[IDE, Git, CI/CD, npm]
  TOOLS --> FE
  TOOLS --> BE
  STACK[Software stack, e.g. MERN]:::ok -.-> FE
  STACK -.-> BE
  STACK -.-> DB
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo (made up)
> A college canteen pre-order app (the same one as in [[The Software Development Lifecycle]]): students browse the menu on their phones, order, pay, and pick up at the counter. This note builds its back end, picks its tools and chooses its stack.

---

## Web and cloud development

> [!note] Standard definitions ([MDN: Server](https://developer.mozilla.org/en-US/docs/Glossary/Server), [MDN: Introduction to the server side](https://developer.mozilla.org/en-US/docs/Learn_web_development/Extensions/Server-side/First_steps/Introduction))
> - **Server:** "A server is a software or hardware offering a service to a user, usually referred to as client."
> - **Static site:** "a static site is one that returns the same hard-coded content from the server whenever a particular resource is requested"
> - **Dynamic website:** "A dynamic website is one where some of the response content is generated dynamically, only when needed."

> [!success] In simple words
> The browser (the **client**) asks; the **server** answers with HTML (structure), CSS (looks) and JavaScript (behaviour). A static page is the same for everyone; a dynamic page is built per request, usually from a database. A **cloud app** works the same way, but its back end runs on cloud services that can scale up at exam-week lunch rush and back down at night.

```mermaid
sequenceDiagram
  participant S as Student's browser
  participant B as CanteenGo back end
  participant D as Database
  S->>B: GET /api/menu
  B->>D: Read today's menu
  D-->>B: Rows
  B-->>S: 200 OK + JSON
  S->>S: JavaScript draws the menu
```

| | Front end (client side) | Back end (server side) |
|---|---|---|
| Runs on | The user's browser or device | Servers or the cloud |
| Job | Everything the user sees and touches | Logic, data, security, other services |
| Core tech | HTML, CSS, JavaScript; React, Angular, Vue | Node.js + Express, Python + Django/Flask, Java + Spring; SQL or NoSQL databases |
| CanteenGo | Menu page, cart, order-status screen | Menu API, order validation, payments, login |

> [!note] Front end / back end / full stack (no standard source found; AI wording)
> Front-end development builds the part of an app that runs on the user's device; back-end development builds the server side that stores data and enforces the rules; a full-stack developer works on both.

## Front-end development

HTML, CSS and JavaScript are covered in detail in [[HTML Overview]], [[CSS Overview & HTML5 Elements]] and [[JavaScript Programming for Web Applications]]. CanteenGo's "Order" button: HTML adds it, CSS styles it, JavaScript makes it send the order.

### CSS preprocessors: Sass and Less

> [!note] Standard definitions
> - **CSS preprocessor:** "A CSS preprocessor is a program that lets you generate CSS from the preprocessor's own unique syntax." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/CSS_preprocessor))
> - **Sass:** "Sass is the most mature, stable, and powerful professional grade CSS extension language in the world." ([sass-lang.com](https://sass-lang.com/))
> - **Less:** "Less (which stands for Leaner Style Sheets) is a backwards-compatible language extension for CSS." ([lesscss.org](https://lesscss.org/))

> [!warning] Course mistakes
> - The course expands LESS as "Learner Style Sheets". The official name is **Leaner** Style Sheets (quote above).
> - It calls Sass "new". Sass has been "actively supported since 2006" ([sass-lang.com](https://sass-lang.com/)).

> [!quote]- ⏭ Outdated, skip: Sass "inline imports" (`@import`) and LibSass / Node Sass
> - "@import is officially deprecated as of Dart Sass 1.80.0" ([Sass blog, 17 Oct 2024](https://sass-lang.com/blog/import-is-deprecated/)).
> - "LibSass and the packages built on top of it, including Node Sass, are deprecated" ([Sass blog, 26 Oct 2020](https://sass-lang.com/blog/libsass-is-deprecated/)).

> [!tip] ✅ Use today instead
> - In Sass: `@use` and `@forward` instead of `@import`, compiled with **Dart Sass** (`npm i -D sass`).
> - Often no preprocessor at all: plain CSS now has variables (custom properties) and **nesting**, which is Baseline "widely available" since 11 Jun 2026 ([Web Platform Status](https://webstatus.dev/features/nesting)).
>
> ```css
> /* Plain CSS, no Sass needed: a variable plus nesting for CanteenGo's menu card */
> :root { --brand: #e85d04; }
> .menu-card {
>   border: 2px solid var(--brand);
>   & .price { font-weight: bold; color: var(--brand); }
>   &:hover { transform: scale(1.02); }
> }
> ```

### Responsive and adaptive design

> [!note] Standard definition
> "Responsive Web Design (RWD) is a web development concept focusing on making sites look and behave optimally on all personal computing devices, from desktop to mobile." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Responsive_web_design))

| | Responsive | Adaptive |
|---|---|---|
| How | One fluid layout that stretches and reflows (flexbox, grid, media queries) | A few fixed layouts; the right one is picked per screen size |
| CanteenGo | Menu grid shows 1 column on a phone, 3 on a laptop | A separate phone layout and a separate desktop layout |

### JavaScript frameworks and libraries

| Tool | What it is | Today |
|---|---|---|
| **Angular** | Full framework by Google: routing and form validation built in | Active |
| **React** | Library for building UI from components; routing comes from other tools | Its docs say: "If you want to build a new app or website with React, we recommend starting with a framework." ([react.dev](https://react.dev/learn/creating-a-react-app)) |
| **Vue.js** | Community-led, progressive: use as a small library or a full framework | Active |

> [!quote]- ⏭ Outdated, skip: "React is developed and maintained by Facebook"
> React was created at Facebook, but "The React Foundation has officially launched under the Linux Foundation" ([React blog, 24 Feb 2026](https://react.dev/blog)).

> [!tip] ✅ Say today instead
> React is an open-source library governed by the React Foundation (Linux Foundation). Start new apps with a React framework (for example Next.js or React Router), or with Vite to learn the basics.

## Back-end development

> [!note] Standard definitions
> - **API:** "An API (Application Programming Interface) is a set of features and rules that exist inside a software program (the application) enabling interaction with it through software - as opposed to a human user interface." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/API))
> - **Routing:** "Routing refers to how an application's endpoints (URIs) respond to client requests." ([Express docs](https://expressjs.com/en/guide/routing.html))
> - **JSON:** "JavaScript Object Notation (JSON) is a data-interchange format." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/JSON))
> - **404:** "The HTTP 404 Not Found client error response status code indicates that the server cannot find the requested resource." ([MDN](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/404))
> - **ORM:** "Object–relational mapping in computer science is a programming technique for converting data between a relational database and the memory of an object-oriented programming language." ([Wikipedia](https://en.wikipedia.org/wiki/Object%E2%80%93relational_mapping))

> [!success] In simple words
> A **route** is an address plus a method (`GET /api/menu`). The code behind it is the **endpoint**. A set of endpoints with fixed rules is the **API**. Ask for a route that doesn't exist and you get **404**. An **ORM** lets you work with database rows as objects instead of writing SQL by hand.

> [!example] Tested: CanteenGo's back end in Express (Express 5.3.0, Node.js v26.15.0)
> ```javascript
> // CanteenGo back end (demo): two API routes, input validation, and a 404 for anything else.
> const express = require("express");
> const app = express();
> app.use(express.json());                                   // parse JSON request bodies
>
> const menu = [{ id: 1, item: "dosa", price: 60 }, { id: 2, item: "coffee", price: 50 }];
> const orders = [];
>
> // Return the menu as JSON.
> app.get("/api/menu", (req, res) => res.json(menu));
>
> // Create an order after validating the input (never trust the client).
> app.post("/api/orders", (req, res) => {
>   const { itemId, qty } = req.body ?? {};
>   const item = menu.find((m) => m.id === itemId);
>   if (!item || !Number.isInteger(qty) || qty < 1 || qty > 10) {
>     return res.status(400).json({ error: "itemId must exist and qty must be 1-10" });
>   }
>   const order = { id: orders.length + 1, item: item.item, qty, total: item.price * qty };
>   orders.push(order);
>   res.status(201).json(order);
> });
> ```
> Called with Node's built-in `fetch`:
> ```text
> GET  /api/menu          -> 200 [{"id":1,"item":"dosa","price":60},{"id":2,"item":"coffee","price":50}]
> POST /api/orders (good) -> 201 {"id":1,"item":"dosa","qty":2,"total":120}
> POST /api/orders (bad)  -> 400 {"error":"itemId must exist and qty must be 1-10"}
> GET  /api/menuu (typo)  -> 404 Not Found
> ```
> Express returned the 404 by itself: no route matched `/api/menuu`.

> [!danger] Never trust the front end
> Anyone can send a request without your app, for example `qty: -3` to get a negative bill. The back end must check every input (the 400 above), check who is logged in (**authentication**) and what they may do (**authorization**), and store payment data safely.

| Language | Common back-end frameworks |
|---|---|
| JavaScript | **Node.js** ("a cross-platform JavaScript runtime environment that allows developers to build server-side and network applications with JavaScript", [MDN](https://developer.mozilla.org/en-US/docs/Glossary/Node.js)) with **Express** |
| Python | Django (full framework), Flask (small) |
| Java | Spring |
| SQL | Not a framework, but every back-end developer needs it; see [[Basics of Programming]] |

> [!tip] ✅ Better alternative for simple requests: built-in `fetch`
> The course's experts mention **Axios** for calling web services. It still works, but Node.js now ships `fetch`, unflagged in v18.0.0 and "No longer experimental" since v21.0.0 ([Node.js docs source](https://github.com/nodejs/node/blob/main/doc/api/globals.md)). The test above used it with zero extra packages.

## Teamwork and squads

> [!success] In simple words (no standard source found; AI wording)
> A team shares one goal and splits the work by strengths. A **squad** is the Agile name for a small, self-contained team: the course describes up to about 10 people, with a squad lead who also codes and coaches, a few engineers, and one or two UX designers.

| Team habit | Why | CanteenGo |
|---|---|---|
| Kick-off meeting | Agree goals, roles and plan | Week 1: scope = menu, ordering, pickup |
| Regular team meetings | Track progress, unblock people | Short daily check-in |
| Design and code reviews | Catch bugs, share knowledge | Every pull request gets one reviewer |
| Walkthroughs | Everyone sees the whole system | Payment dev demos the payment flow |
| Retrospective | Improve the next project | "Testing started too late" → write tests earlier |
| Mentoring | Juniors learn faster | A senior pairs with the new intern |

## Pair programming

> [!note] Standard definition
> "Pair programming consists of two programmers sharing a single workstation (one screen, keyboard, and mouse among the pair)." The one at the keyboard is the **driver**; the other is the **navigator**. ([Agile Alliance](https://www.agilealliance.org/glossary/pair-programming/))

| Style | How it works | Best for |
|---|---|---|
| **Driver / navigator** | Driver types; navigator reviews and thinks ahead; swap often | Everyday work |
| **Ping-pong** | A writes a failing test, B makes it pass, then swap | Test-driven development |
| **Strong-style** | Every idea must go through the *other* person's hands; the expert navigates | Teaching a junior |

```mermaid
sequenceDiagram
  participant A as Asha
  participant R as Ravi
  A->>R: Failing test: qty 0 is rejected
  R->>A: Code that passes it
  R->>A: Failing test: unknown item gives 400
  A->>R: Code that passes it
  Note over A,R: Refactor together, then swap
```

| Benefits | Challenges |
|---|---|
| Fewer typos, logic errors and bugs | Tiring: long periods of focus |
| Live code review | Needs matching calendars |
| Fast onboarding and knowledge sharing | One partner can take over |
| Builds communication skills | Personality clashes; noise for others |

## Application development tools

### Editors and IDEs

> [!note] Standard definition
> "An Integrated Development Environment (IDE) or Interactive Development environment is a software application that provides comprehensive facilities to computer programmers for software development. An IDE normally consists of a source code editor, build automation tools and a debugger." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/IDE))

Course examples still in use: Sublime Text, Vim, VS Code, Visual Studio, Eclipse, NetBeans.

> [!quote]- ⏭ Outdated, skip: Atom and Brackets
> - **Atom:** "Atom and all repositories under Atom will be archived on December 15, 2022." ([atom/atom README](https://github.com/atom/atom), [GitHub blog](https://github.blog/2022-06-08-sunsetting-atom/)). The repo is archived; last release v1.60.0 (Mar 2022).
> - **Brackets:** "On September 1, 2021, Adobe will end support for Brackets." ([adobe/brackets README](https://github.com/adobe/brackets)). The repo is archived.

> [!tip] ✅ Use today instead
> **VS Code**, which is Adobe's own suggestion for Brackets users ([adobe/brackets README](https://github.com/adobe/brackets)). Add the extensions the course's experts mention: **Prettier** (formatting) and **ESLint** (catching mistakes).

### Version control and Git

> [!note] Standard definitions
> - **Version control:** "Version control is a system that records changes to a file or set of files over time so that you can recall specific versions later." ([Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control))
> - **Git:** "Git is a free and open source distributed version control system designed to handle everything from small to very large projects with speed and efficiency." ([git-scm.com](https://git-scm.com/))

```mermaid
flowchart LR
  M[main branch]:::key --> B[Branch: add-pickup-time]
  B --> C1[Commit]
  C1 --> C2[Commit]
  C2 --> PR[Pull request + review]:::warn
  PR --> MG[Merge into main]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
```

> [!question] Did you know?
> Version control is worth it even alone: if a change breaks CanteenGo the night before the demo, `git revert` or `git checkout` gets you back to the last version that worked.

### Libraries vs frameworks

> [!note] Standard definition ([Martin Fowler: InversionOfControl](https://martinfowler.com/bliki/InversionOfControl.html))
> "Inversion of Control is a key part of what makes a framework different to a library. A library is essentially a set of functions that you can call, these days usually organized into classes. Each call does some work and returns control to the client."

> [!success] In simple words
> **You call a library; a framework calls you.** In the Express example, you never call your `/api/orders` handler yourself: Express calls it when a request arrives. That handover is **inversion of control**. Frameworks that make many decisions for you (folder layout, file names) are called **opinionated**.

| | Library | Framework |
|---|---|---|
| Who is in control | Your code | The framework |
| Flexibility | High: use one function | Lower: follow its structure |
| Course examples | jQuery, EmailValidator, Apache Commons | Angular, Vue.js, Django |
| CanteenGo | A date library to format pickup times | Express for the back end |

> [!warning] Course claims to correct
> - One of the course's experts files Backbone under back-end tools. Backbone is a **front-end** library. Its own description is "Give your JS App some Backbone with Models, Views, Collections, and Events" ([jashkenas/backbone](https://github.com/jashkenas/backbone)).
> - "New frameworks can't be added to an existing project" is too absolute. React, for example, has an official guide titled "Add React to an Existing Project" ([react.dev](https://react.dev/learn/add-react-to-an-existing-project)). It is harder than starting with one, not impossible.

> [!tip] ✅ Better alternative: jQuery for new projects
> jQuery is still maintained (4.1.0, Nov 2026, [jquery/jquery](https://github.com/jquery/jquery)). For new code, though, browsers now have built-in `document.querySelector` and `fetch`, which cover the common jQuery jobs without a dependency.

### CI/CD

> [!note] Standard definitions ([Martin Fowler](https://martinfowler.com/articles/continuousIntegration.html))
> - **Continuous integration:** "Continuous Integration is a software development practice where each member of a team merges their changes into a codebase together with their colleagues changes at least daily. Each of these integrations is verified by an automated build (including test)"
> - **Continuous delivery:** "Continuous Delivery is a software development discipline where you build software in such a way that the software can be released to production at any time." ([Fowler bliki](https://martinfowler.com/bliki/ContinuousDelivery.html))

> [!success] In simple words
> **CI:** every push is built and tested automatically, so broken code is caught within minutes. **Continuous delivery:** every passing build *can* go live with one click. **Continuous deployment:** it goes live automatically.

```mermaid
flowchart LR
  P[git push]:::key --> CI[CI: install, build, test]
  CI -->|fail| F[Fix it now]:::risk
  CI -->|pass| ST[Deploy to staging]
  ST --> Q{Approve?}
  Q -->|yes| PROD[Production]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef risk fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
```

> [!example] CanteenGo's CI on GitHub Actions (not run here; action versions checked Dec 2026)
> ```yaml
> # .github/workflows/ci.yml: test every push and pull request
> name: CI
> on: [push, pull_request]
> jobs:
>   test:
>     runs-on: ubuntu-latest
>     steps:
>       - uses: actions/checkout@v7
>       - uses: actions/setup-node@v7
>         with:
>           node-version: lts/*
>       - run: npm ci
>       - run: npm test
> ```

### Build tools

| Tool | Official description | What it does for CanteenGo |
|---|---|---|
| **webpack** | "a static module bundler for modern JavaScript applications" ([webpack](https://webpack.js.org/concepts/)) | Bundles hundreds of JS files into a few |
| **Babel** | "a JavaScript compiler" ([Babel](https://babeljs.io/docs/)) | Turns new JavaScript syntax into versions older browsers can run |

Build automation covers downloading dependencies, compiling, packaging, running tests and deploying. A **build-automation utility** does one build; a **build-automation server** (a CI server) runs those builds on a schedule or trigger.

> [!warning] Course mistake: WebAssembly is not a build tool
> MDN: "WebAssembly (abbr. Wasm) is an open binary programming format that can be run in modern web browsers in order to gain performance and/or provide new features for web pages." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/WebAssembly)). It's a *target* you compile code (C, C++, Rust) into, not a tool that builds your app.

> [!tip] ✅ Alternative to know: Vite
> **Vite** (v8.4.2, Dec 2026, [vitejs/vite](https://github.com/vitejs/vite)) is a dev server plus bundler; React's docs name it first among build tools for a React app from scratch ([react.dev](https://react.dev/learn/build-a-react-app-from-scratch)). webpack is still maintained (v5.113.0, Nov 2026), so both are valid.

### Packages and package managers

> [!note] Standard definition
> "A package manager, or package management system, is software that supports installing, upgrading, configuring, and removing software for the host system in a consistent manner." ([Wikipedia](https://en.wikipedia.org/wiki/Package_manager))

| Platform / language | Course's examples | Also know |
|---|---|---|
| Linux | dpkg (Debian), RPM (Red Hat) | apt and dnf on top of them; pacman on Arch |
| Windows | Chocolatey | ✅ **WinGet**, Microsoft's own, delivered through App Installer on Windows 10 1809+ ([Microsoft Learn](https://learn.microsoft.com/en-us/windows/package-manager/winget/)) |
| macOS | Homebrew, MacPorts | |
| JavaScript | npm | pnpm, Yarn |
| Java | Maven, Gradle | |
| Ruby | RubyGems | |
| Python | pip, Conda | uv (see [[Introduction to Python for Data Science]]) |

> [!example] Tested: one install, many packages
> `npm i express@5` printed **"added 65 packages"**. Express depends on other packages, which depend on others. The package manager resolves that whole tree and records exact versions in `package-lock.json`, so every teammate gets the same build.

## Software stacks

> [!note] Standard definition
> "In computing, a solution stack, also called software stack, technology stack or simply tech stack, is a set of software subsystems or components needed to create a complete platform such that no additional software is needed to support applications." ([Wikipedia](https://en.wikipedia.org/wiki/Solution_stack))

> [!warning] Terms used loosely
> The course separates *software* stack (software only) from *technology* stack (software plus hardware and infrastructure such as VMs, containers and load balancers). Wikipedia treats them as synonyms. In interviews, say what you mean: "our stack is MERN on AWS".

```mermaid
flowchart TB
  P[Presentation: React]:::key --> L[Business logic: Express on Node.js]
  L --> D[(Data: MongoDB)]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

| Stack | Parts | Strength | Watch out |
|---|---|---|---|
| **LAMP** | Linux, Apache, MySQL, PHP | Oldest; huge support; easy to swap parts (PostgreSQL → **LAPP**) | Different languages front and back |
| **MEAN** | MongoDB, Express, Angular, Node.js | JavaScript everywhere | MongoDB is a document store, not relational |
| **MERN** | MongoDB, Express, **React**, Node.js | Same, plus React's ecosystem | Same |
| **MEVN** | MongoDB, Express, **Vue.js**, Node.js | Same, with a lighter UI framework | Same |
| Python + Django | Python, Django | Fast to build large web apps | |
| Ruby on Rails | Ruby, Rails | Conventions save setup time | |
| ASP.NET | C#, ASP.NET, IIS, SQL Server, Azure | Microsoft ecosystem | ✅ Today: **ASP.NET Core**, "a cross-platform, high-performance, open-source framework" ([Microsoft Learn](https://learn.microsoft.com/en-us/aspnet/core/fundamentals/choose-aspnet-framework)) |

> [!warning] Course claims to correct
> - "Vue.js is a much newer technology [than Angular]": Vue's repository dates from Jul 2013 and Angular's (v2+) from Sep 2014. Only AngularJS (Jan 2010, now archived) is older. Evidence: repo creation dates of [vuejs/vue](https://github.com/vuejs/vue), [angular/angular](https://github.com/angular/angular) and [angular/angular.js](https://github.com/angular/angular.js).
> - MongoDB is not "unstructured only, no transactions": its docs say "When your application requires atomicity across multiple documents, use transactions." ([MongoDB docs](https://www.mongodb.com/docs/manual/core/transactions/))

> [!example] Choosing CanteenGo's stack
> **MERN**: one language (JavaScript) across the whole app suits a small student team, and it matches this certificate. If the menu, orders and payments become heavily relational (refunds, reports), swap MongoDB for PostgreSQL and keep Express and React.

## Sources

- MDN glossary: [Server](https://developer.mozilla.org/en-US/docs/Glossary/Server), [CSS preprocessor](https://developer.mozilla.org/en-US/docs/Glossary/CSS_preprocessor), [Responsive web design](https://developer.mozilla.org/en-US/docs/Glossary/Responsive_web_design), [API](https://developer.mozilla.org/en-US/docs/Glossary/API), [JSON](https://developer.mozilla.org/en-US/docs/Glossary/JSON), [Node.js](https://developer.mozilla.org/en-US/docs/Glossary/Node.js), [IDE](https://developer.mozilla.org/en-US/docs/Glossary/IDE), [WebAssembly](https://developer.mozilla.org/en-US/docs/Glossary/WebAssembly); [MDN: Introduction to the server side](https://developer.mozilla.org/en-US/docs/Learn_web_development/Extensions/Server-side/First_steps/Introduction); [MDN: 404](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status/404)
- [sass-lang.com](https://sass-lang.com/) and Sass blog: [@import deprecated](https://sass-lang.com/blog/import-is-deprecated/), [LibSass deprecated](https://sass-lang.com/blog/libsass-is-deprecated/); [lesscss.org](https://lesscss.org/); [Web Platform Status: nesting](https://webstatus.dev/features/nesting)
- [react.dev: Creating a React App](https://react.dev/learn/creating-a-react-app), [Add React to an Existing Project](https://react.dev/learn/add-react-to-an-existing-project), [React blog](https://react.dev/blog)
- [Express routing guide](https://expressjs.com/en/guide/routing.html); [Node.js globals.md (fetch history)](https://github.com/nodejs/node/blob/main/doc/api/globals.md); [MongoDB transactions](https://www.mongodb.com/docs/manual/core/transactions/)
- [Agile Alliance: Pair Programming](https://www.agilealliance.org/glossary/pair-programming/)
- GitHub repos (status checked 2026-12-11): [atom/atom](https://github.com/atom/atom), [adobe/brackets](https://github.com/adobe/brackets), [jashkenas/backbone](https://github.com/jashkenas/backbone), [jquery/jquery](https://github.com/jquery/jquery), [webpack/webpack](https://github.com/webpack/webpack), [vitejs/vite](https://github.com/vitejs/vite), [vuejs/vue](https://github.com/vuejs/vue), [angular/angular](https://github.com/angular/angular), [actions/checkout](https://github.com/actions/checkout), [actions/setup-node](https://github.com/actions/setup-node)
- [Pro Git: About Version Control](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control); [git-scm.com](https://git-scm.com/)
- Martin Fowler: [InversionOfControl](https://martinfowler.com/bliki/InversionOfControl.html), [Continuous Integration](https://martinfowler.com/articles/continuousIntegration.html), [ContinuousDelivery](https://martinfowler.com/bliki/ContinuousDelivery.html)
- [webpack concepts](https://webpack.js.org/concepts/); [Babel docs](https://babeljs.io/docs/)
- Wikipedia: [Package manager](https://en.wikipedia.org/wiki/Package_manager), [Solution stack](https://en.wikipedia.org/wiki/Solution_stack), [Object–relational mapping](https://en.wikipedia.org/wiki/Object%E2%80%93relational_mapping)
- [Microsoft Learn: WinGet](https://learn.microsoft.com/en-us/windows/package-manager/winget/), [Choose ASP.NET Core](https://learn.microsoft.com/en-us/aspnet/core/fundamentals/choose-aspnet-framework)
- Code outputs: run locally on 2026-12-11 (Express 5.3.0, Node.js v26.15.0)
- Course structure: [IBM - Introduction to Software Engineering, Coursera](https://www.coursera.org/learn/introduction-to-software-engineering)
