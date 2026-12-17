---
tags:
  - meta/cards
---

# Recall cards: Introduction to Software Engineering

#flashcards/ibm-intro-software-engineering

## [[1. Introduction to Software Development]]

Define static site (MDN)::One that returns the same hard-coded content from the server whenever a particular resource is requested.
Front end vs back end?::The front end runs on the user's device (what they see and touch). The back end runs on the server (logic, data, security).
Define API (MDN)::A set of features and rules that exist inside a software program enabling interaction with it through software, as opposed to a human user interface.
Define routing (Express docs)::How an application's endpoints (URIs) respond to client requests.
What does a 404 status mean?::The server cannot find the requested resource, for example a route that does not exist.
Why must the back end validate input even if the front end does?::Anyone can send requests without your app, so only server-side checks are trustworthy.
What does LESS stand for?::Leaner Style Sheets (the course's "Learner" is a typo).
What replaced Sass @import?::@use and @forward. @import is deprecated as of Dart Sass 1.80.0 (Oct 2024).
Define pair programming (Agile Alliance)::Two programmers sharing a single workstation (one screen, keyboard, and mouse among the pair).
Driver/navigator vs ping-pong pairing?::Driver/navigator: one types, one reviews and guides. Ping-pong: one writes a failing test, the other makes it pass, then they swap.
Define version control (Pro Git)::A system that records changes to a file or set of files over time so that you can recall specific versions later.
Library vs framework?::You call a library. A framework calls your code (inversion of control).
Continuous integration vs continuous delivery?::CI merges and automatically builds and tests changes at least daily. Continuous delivery keeps the software releasable to production at any time.
Which editors from the course are discontinued?::Atom (archived Dec 15, 2022) and Brackets (Adobe ended support Sep 1, 2021).
MEAN vs MERN vs MEVN?::Same MongoDB, Express and Node.js back end; the front end is Angular, React or Vue.js respectively.

## [[2. The Software Development Lifecycle]]

Define software engineering (IEEE)::The application of a systematic, disciplined, quantifiable approach to the development, operation, and maintenance of software.
Define software development lifecycle (ISTQB)::The activities performed at each phase in software development, and how they relate to one another logically and chronologically.
Name the six SDLC phases in order::Planning, Design, Development, Testing, Deployment, Maintenance.
Define quality (ISTQB)::The degree to which a work product satisfies stated and implied requirements.
Functional vs non-functional requirement?::Functional says what the system does (a student can pay with UPI). Non-functional says how well it does it (the menu loads in under 2 s).
SRS vs URS vs SysRS?::SRS: what the software must do. URS: what users need, in business language. SysRS: the whole system, including hardware and other systems.
Define sequential development model (ISTQB)::A type of software development lifecycle model in which a complete system is developed in a linear way of several discrete and successive phases with no overlap between them.
What does the V-model pair up?::Each development phase with a test level: business requirements with acceptance testing, system requirements with system testing, architecture with integration testing, module design with component testing.
Define iterative development model (ISTQB)::A type of software development lifecycle model in which the component or system is developed through a series of repeated cycles.
State the four Agile Manifesto values::Individuals and interactions over processes and tools; working software over comprehensive documentation; customer collaboration over contract negotiation; responding to change over following a plan.
In SemVer MAJOR.MINOR.PATCH, when do you increment each?::MAJOR for incompatible API changes, MINOR for added functionality in a backward compatible manner, PATCH for backward compatible bug fixes.
Define testing (ISTQB)::The process within the software development lifecycle that evaluates the quality of a component or system and related work products.
Name the four test levels from smallest to largest::Component (unit), integration, system, acceptance.
Define regression testing (ISTQB)::A type of change-related testing to detect whether defects have been introduced or uncovered in unchanged areas of the software.
Product Owner vs Scrum Master?::The Product Owner is accountable for maximizing the value of the product. The Scrum Master is accountable for establishing Scrum as defined in the Scrum Guide.
## [[3. Basics of Programming]]

Compiler vs interpreter?::A compiler translates the whole program before it runs. An interpreter translates and runs it as it goes.
Why is "compiled vs interpreted" blurry?::Java and Python both compile to bytecode first, which is then interpreted or JIT-compiled.
High-level vs low-level language?::High-level hides hardware details (Python, SQL). Low-level maps closely onto CPU instructions (assembly).
Define CRUD (MDN)::Create, Read, Update, Delete: the ways one can operate on stored data.
Why use ? placeholders in SQL?::They pass values separately from the SQL text, which prevents SQL injection.
What turns assembly into machine code?::An assembler. One assembly statement is usually one machine instruction.
Where do INP, LDA and STA come from?::The Little Man Computer, a teaching model from 1965. Real x86 code uses mnemonics like mov, imul and ret.
Flowchart vs pseudocode?::A flowchart draws the algorithm with standard shapes. Pseudocode writes it as structured plain-language steps.
Which flowchart shape means a decision?::A diamond. Capsule means start or end, rectangle a process, parallelogram input or output.
Branching vs looping?::Branching decides which code runs. Looping decides how many times it runs.
while vs do-while?::while checks the condition before each pass (may run zero times). do-while checks after, so it runs at least once.
Why avoid GoTo?::Dijkstra's 1968 letter "Go To Statement Considered Harmful" led to structured programming. Use if/else, loops and functions instead.
Does JavaScript const make an object unchangeable?::No. It locks the name, not the object. Use Object.freeze to stop changes.
Are C++ vector elements slower to access than array elements?::No. They are contiguous like an array. The extra cost is occasional reallocation when capacity runs out.
Define OOP (MDN)::An approach in which data is encapsulated within objects and the object itself is operated on, rather than its component parts.
