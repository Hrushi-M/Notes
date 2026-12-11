---
tags:
  - software-engineering
  - sdlc
  - course/ibm-intro-software-engineering
aliases:
  - SDLC
  - IBM Software Engineering Module 1
source: "IBM - Introduction to Software Engineering (Coursera), Module 1"
module: 1
created: 2026-12-10
---

# The Software Development Lifecycle

What software engineering is, the phases every software project goes through, how quality is built in (requirements, testing, documentation), the main development methodologies, how versions are numbered, and who does what on a team.

**Next:** [[Introduction to Software Development]]

> [!abstract] At a glance
> - **Software engineering** = applying engineering discipline to software, not just writing code.
> - The **SDLC** (Software Development Life Cycle) splits a project into phases: plan → design → build → test → deploy → maintain.
> - **Quality** comes from process: clear requirements, testing at every level, good documentation.
> - **Methodology** decides how the phases are run: **Waterfall** (one pass), **V-model** (each phase paired with a test level), **Agile** (short repeated cycles).
> - **SemVer** version numbers (MAJOR.MINOR.PATCH) tell users how big a change is.

```mermaid
flowchart LR
  SE[Software engineering]:::key --> SDLC[SDLC phases]:::key
  SDLC --> MET[Methodology]
  MET --> WF[Waterfall]
  MET --> VM[V-model]
  MET --> AG[Agile]
  SDLC --> QU[Quality]:::ok
  QU --> REQ[Requirements]
  QU --> TST[Testing]
  QU --> DOC[Documentation]
  SDLC --> VER[Versions]
  SDLC --> ROL[Team roles]
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo (made up for this note)
> A pre-order app for a college canteen. Students order and pay before the break, the kitchen sees a live queue, and food is ready on time. Every section below applies its concept to CanteenGo.

---

# Part 1: Overview of Software Engineering

## Software engineering

> [!note] Standard definition
> "The application of a systematic, disciplined, quantifiable approach to the development, operation, and maintenance of software." (IEEE Std 610.12, *Standard Glossary of Software Engineering Terminology*, as quoted on [Wikipedia](https://en.wikipedia.org/wiki/Software_engineering))

> [!success] In simple words
> Building software the way engineers build bridges: planned, measured, tested and maintained, not just coded until it seems to work.

| | Software engineer | Software developer |
|---|---|---|
| Focus | The whole system and its life cycle | Building specific features |
| Typical work | Architecture, trade-offs, standards, reliability at scale | Writing, testing and fixing code for a component |
| CanteenGo | Decides how app, payments and kitchen screen fit together and scale at lunch rush | Builds the "add to cart" screen |

> [!warning] Common mistake
> Treating this split as a strict rule. Many companies use both titles for the same job. The difference is in approach (whole system vs one feature), not in the job title.

> [!question] Did you know?
> NATO organised the first conference on software engineering in 1968. Projects back then kept running over budget and missing deadlines, and the conference helped turn "programming" into an engineering discipline ([Wikipedia](https://en.wikipedia.org/wiki/Software_engineering)).

## The SDLC (Software Development Life Cycle)

> [!note] Standard definition
> "The activities performed at each phase in software development, and how they relate to one another logically and chronologically." ([ISTQB Glossary: software development lifecycle](https://glossary.istqb.org/en_US/term/software-development-lifecycle))

> [!success] In simple words
> A map of the steps a software project goes through, in order, so everyone knows what happens next and what each step must hand over.

**Why it matters:** clear phases mean clear deadlines, deliverables and responsibilities. Problems are caught early, when they are cheap to fix.

## Phases of the SDLC

```mermaid
flowchart LR
  P[1 Planning]:::key --> D[2 Design]:::key --> B[3 Development]:::key --> T[4 Testing]:::key --> R[5 Deployment]:::key --> M[6 Maintenance]:::key
  M -. new needs and bug reports .-> P
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
```

| Phase | Goal | Output | CanteenGo |
|---|---|---|---|
| 1. Planning | Decide what to build and whether it's worth it; gather requirements | Scope, cost and time estimate, requirements (SRS) | "Students waste 15 min in the queue. Build pre-ordering for 2,000 students." |
| 2. Design | Decide how it will work | Architecture, database design, UI mock-ups | Web app + payment gateway + kitchen screen; tables for users, menu, orders |
| 3. Development | Write the code | Working software | Build menu, cart, payment and order queue |
| 4. Testing | Find defects before users do | Test results, bug reports | Order + pay flow tested; 200 fake orders at once at lunch rush |
| 5. Deployment | Release to users | Live system | Launch in one hostel first, then the whole campus |
| 6. Maintenance | Fix, update, improve | Patches, new versions | Fix a refund bug; add UPI payments next term |

> [!warning] Phase names differ between sources
> Some sources split Planning into "Planning" and "Requirements analysis", or merge Deployment and Maintenance, giving 5 to 7 phases. The ideas are the same. Check this table against the phase names IBM uses in your handwritten notes.

## Building quality software

> [!note] Standard definition (quality)
> "The degree to which a work product satisfies stated and implied requirements." ([ISTQB Glossary: quality](https://glossary.istqb.org/en_US/term/quality))

> [!success] In simple words
> Quality = it does what was asked (stated) **and** what users obviously expect without saying (implied). For example, nobody writes "don't charge me twice", but everyone expects it.

Quality isn't magic: it comes from process, applied in every phase.

| Practice | What it prevents | CanteenGo |
|---|---|---|
| Clear, testable requirements | Building the wrong thing | "Order confirmation within 3 s" instead of "fast" |
| Design review | Expensive redesign later | Check that the payment design handles a failed payment |
| Coding standards + code review | Unreadable, buggy code | A second developer reviews every change before merge |
| Testing at every level | Bugs reaching users | Unit tests for price totals, full tests for order + pay |
| Documentation | Knowledge lost when people leave | README explains how to run and deploy the app |
| Versioning and controlled releases | Broken updates with no way back | Tag every release; roll back if 2.1.0 breaks payments |

## Requirements

> [!note] Standard definition
> "A provision that contains criteria to be fulfilled." ([ISTQB Glossary: requirement](https://glossary.istqb.org/en_US/term/requirement))

> [!success] In simple words
> A requirement is one thing the software must do, or one condition it must meet, written so you can check whether it was met.

**Two kinds** (no standard source found; AI wording):

| | Functional requirement | Non-functional requirement |
|---|---|---|
| Describes | **What** the system does | **How well** it does it |
| CanteenGo | "A student can pay for an order with UPI." | "The menu loads in under 2 s on a 4G phone." |
| Tested by | Checking the feature works | Measuring speed, security, uptime, usability |

**How requirements are gathered:**

```mermaid
flowchart LR
  S[Identify stakeholders]:::key --> G[Set goals]:::key --> E[Elicit requirements]:::key --> W[Document them]:::key --> C[Confirm with stakeholders]:::ok
  C -. gaps found .-> E
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

- **Elicit** = draw requirements out of people through interviews, surveys, observation and workshops. CanteenGo: interview students, the canteen owner and the kitchen staff.
- **Requirement documents:**
  - **SRS (Software Requirements Specification):** what the software must do; functional and non-functional requirements. The developers' main reference.
  - **URS (User Requirements Specification):** what users need, in business language. Used to decide whether to accept the finished product.
  - **SysRS (System Requirements Specification):** the whole system, including hardware, other systems and constraints. CanteenGo: the kitchen display tablet, the payment gateway and the college network.

> [!warning] Common mistake
> Untestable requirements: "the app should be fast" or "easy to use". If you can't measure it, you can't test it. Write "under 2 s" or "a first-time user orders in under 60 s".

---

# Part 2: The Software Building Process and Roles

## Software development methodologies

A methodology decides **how** the SDLC phases are run: once in order, or in repeated short cycles.

### Waterfall (sequential model)

> [!note] Standard definition (sequential development model)
> "A type of software development lifecycle model in which a complete system is developed in a linear way of several discrete and successive phases with no overlap between them." ([ISTQB Glossary: sequential development model](https://glossary.istqb.org/en_US/term/sequential-development-model))

> [!success] In simple words
> Do each phase once, fully, in order. You can't start designing until planning is finished, and you can't go back cheaply.

> [!question] Did you know?
> The waterfall diagram is usually traced to a 1970 paper by Winston Royce, who warned that testing only at the end was "risky and [inviting] failure" ([Wikipedia](https://en.wikipedia.org/wiki/Waterfall_model)).

### V-model

> [!note] Standard definition
> "A sequential software development lifecycle model describing a one-for-one relationship between major phases of software development from business requirements specification to delivery, and corresponding test levels from acceptance testing to component testing." ([ISTQB Glossary: V-model](https://glossary.istqb.org/en_US/term/v-model))

> [!success] In simple words
> Waterfall with a mirror. Every planning or design step on the way down gets a matching test level on the way up, and those tests are planned at the same time as the step.

```mermaid
flowchart LR
  BR[Business requirements]:::key --> SR[System requirements]:::key --> AR[Architecture design]:::key --> MD[Module design]:::key --> C((Code))
  C --> CT[Component testing]:::ok --> IT[Integration testing]:::ok --> ST[System testing]:::ok --> AT[Acceptance testing]:::ok
  BR -. checked by .-> AT
  SR -. checked by .-> ST
  AR -. checked by .-> IT
  MD -. checked by .-> CT
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

### Agile (iterative model)

> [!note] Standard definition (iterative development model)
> "A type of software development lifecycle model in which the component or system is developed through a series of repeated cycles." ([ISTQB Glossary: iterative development model](https://glossary.istqb.org/en_US/term/iterative-development-model))

> [!note] The four Agile values ([Agile Manifesto](https://agilemanifesto.org/))
> "Individuals and interactions over processes and tools
> Working software over comprehensive documentation
> Customer collaboration over contract negotiation
> Responding to change over following a plan"

> [!success] In simple words
> Build a small working piece, show it to users, learn, repeat. The items on the right still matter; the ones on the left matter more.

```mermaid
flowchart LR
  BL[Backlog: prioritised to-do list]:::key --> PL[Sprint planning] --> SP[Sprint: build and test]:::key --> RV[Review with users] --> RT[Retrospective] --> PL
  SP --> INC((Working increment)):::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

### Which one to choose

| | Waterfall | V-model | Agile |
|---|---|---|---|
| Flow | One pass, in order | One pass, each phase paired with a test level | Short repeated cycles |
| Testing | At the end | Planned from the start, run at the end | In every cycle |
| Cost of a change late in the project | High | High | Low |
| Users see working software | At the end | At the end | Every cycle |
| Best for | Fixed, well-understood scope | Safety-critical work where every requirement must be verified | Unclear or changing needs |
| Example | A fixed-scope government tender with a signed specification | Medical device or banking software | **CanteenGo**: needs will change once students start using it |

> [!warning] Common mistake
> "Agile means no plan and no documentation." The manifesto values working software *more than* documentation, not *instead of* it. Agile teams still plan, every sprint.

## Software versions

> [!note] Standard definition ([Semantic Versioning 2.0.0](https://semver.org/))
> "Given a version number MAJOR.MINOR.PATCH, increment the:
> 1. MAJOR version when you make incompatible API changes
> 2. MINOR version when you add functionality in a backward compatible manner
> 3. PATCH version when you make backward compatible bug fixes"

> [!success] In simple words
> The number tells users how risky an update is. PATCH: safe fix. MINOR: new feature, nothing breaks. MAJOR: something old stops working, so read the release notes.

| Change in CanteenGo | Old → new version |
|---|---|
| Fix: order total rounded wrongly | 1.4.2 → 1.4.3 (PATCH) |
| Add UPI payments (old payment methods still work) | 1.4.3 → 1.5.0 (MINOR) |
| New login: everyone must sign in with their college ID; old accounts stop working | 1.5.0 → 2.0.0 (MAJOR) |

**Release stages** (AI wording): **alpha** (internal testers, unstable) → **beta** (selected outside users, mostly complete) → **release candidate** (could ship unless a serious bug appears) → **stable / general availability** (everyone). In SemVer these appear as labels: `2.0.0-beta.1`, `2.0.0-rc.1`.

> [!question] Did you know?
> In SemVer, major version zero (`0.y.z`) means "initial development: anything may change at any time". Version 1.0.0 is the promise that the public API is now stable ([semver.org](https://semver.org/)).

## Software testing

> [!note] Standard definition
> "The process within the software development lifecycle that evaluates the quality of a component or system and related work products." ([ISTQB Glossary: testing](https://glossary.istqb.org/en_US/term/testing))

> [!success] In simple words
> Checking that the software does what the requirements say, and finding defects before users do.

**Test levels**, from small to big:

| Level | Standard definition (ISTQB) | CanteenGo |
|---|---|---|
| Component (unit) | "A test level that focuses on individual hardware or software components." | `orderTotal()` returns the right price |
| Integration | "A test level that focuses on interactions between components or systems." | The cart correctly calls the payment gateway |
| System | "A test level that focuses on verifying that a system as a whole meets specified requirements." | The whole order → pay → kitchen queue flow works |
| Acceptance | "A test level that focuses on determining whether to accept the system." | The canteen owner tries it at lunch and signs off |

Sources: ISTQB Glossary entries for [component](https://glossary.istqb.org/en_US/term/component-testing), [integration](https://glossary.istqb.org/en_US/term/integration-testing), [system](https://glossary.istqb.org/en_US/term/system-testing) and [acceptance](https://glossary.istqb.org/en_US/term/acceptance-testing) testing.

**Test types** (AI wording, except regression):
- **Functional testing:** does the feature work? (Can I place an order?)
- **Non-functional testing:** how well does it work? (Speed under 200 orders at once, security, usability.)
- **Regression testing:** "A type of change-related testing to detect whether defects have been introduced or uncovered in unchanged areas of the software." ([ISTQB](https://glossary.istqb.org/en_US/term/regression-testing)) After adding UPI, re-run the old card-payment tests.
- **Black-box vs white-box:** black-box testers check inputs and outputs without looking at the code; white-box testers design tests from the code's internal logic.

> [!example] A component test in JavaScript (Jest)
> ```js
> // orderTotal.test.js: checks the packing fee is added once
> const orderTotal = (prices) => prices.reduce((sum, p) => sum + p, 0) + 5;
> test('adds the ₹5 packing fee to the item total', () => {
>   expect(orderTotal([40, 30])).toBe(75);
> });
> ```

> [!warning] Common mistake
> Treating testing as one phase at the end. Defects are cheapest to fix when found early, which is why the V-model plans tests up front and Agile tests every sprint.

## Software documentation

(No standard source found; AI wording.) Documentation is the written record of what the software is, how it works and how to use it. It keeps knowledge alive when people leave.

| Type | For | Examples (CanteenGo) |
|---|---|---|
| Requirements | Whole team, client | SRS, URS |
| Design and architecture | Developers | System diagram, database schema |
| Technical | Developers | README, API docs, code comments |
| Quality assurance | Testers | Test plan, test cases, bug reports |
| User | End users | "How to pre-order" help page, FAQ |
| Process | Team, managers | Release notes, SOPs (standard operating procedures), e.g. "how to deploy" |

> [!example] A minimal CanteenGo README
> What it does · how to install and run it · environment variables needed · how to run the tests · how to deploy · who to contact.

## Roles in software engineering projects

| Role | Main job | CanteenGo |
|---|---|---|
| Stakeholders | The people affected by the product, whose needs it must meet | Students, the canteen owner, kitchen staff, the college |
| Project manager | Plans scope, time, cost and people; removes blockers | Keeps the launch on track for next term |
| Product owner | Decides what gets built first (owns the backlog) | Puts "pay with UPI" before "dark mode" |
| Software architect | Designs the overall structure and tech choices | Chooses web app + payment gateway + kitchen screen |
| UX designer | Designs how users interact with the product | Makes ordering take 3 taps |
| Developers (front-end, back-end, full-stack) | Build the software | Front-end builds the menu; back-end builds orders and payments |
| Tester / QA engineer | Plans and runs tests, reports defects | Simulates the lunch rush |
| DevOps / site reliability engineer | Deploys and keeps the system running | Monitors the server during lunch |
| Technical writer | Writes the documentation | Writes the help page and API docs |

**In Scrum** (a popular Agile framework), a Scrum Team is one Scrum Master, one Product Owner and Developers, accountable as follows ([Scrum Guide](https://scrumguides.org/scrum-guide.html)):

> [!note] Scrum accountabilities ([Scrum Guide](https://scrumguides.org/scrum-guide.html))
> - "The Product Owner is accountable for maximizing the value of the product resulting from the work of the Scrum Team."
> - "The Scrum Master is accountable for establishing Scrum as defined in the Scrum Guide."
> - "Developers are the people in the Scrum Team that are committed to creating any aspect of a usable Increment each Sprint."

---

## Sources

- IEEE Std 610.12 definition of software engineering, and the NATO 1968 conference, quoted on [Wikipedia: Software engineering](https://en.wikipedia.org/wiki/Software_engineering)
- [ISTQB Glossary](https://glossary.istqb.org/en_US/term/software-development-lifecycle): software development lifecycle, quality, requirement, sequential development model, V-model, iterative development model, testing, component, integration, system, acceptance and regression testing
- [Wikipedia: Waterfall model](https://en.wikipedia.org/wiki/Waterfall_model) (Royce 1970)
- [Agile Manifesto](https://agilemanifesto.org/)
- [Semantic Versioning 2.0.0](https://semver.org/)
- [The Scrum Guide](https://scrumguides.org/scrum-guide.html)
- Course structure: [IBM - Introduction to Software Engineering, Coursera](https://www.coursera.org/learn/introduction-to-software-engineering)
