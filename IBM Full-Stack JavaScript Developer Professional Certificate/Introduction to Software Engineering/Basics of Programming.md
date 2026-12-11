---
tags:
  - programming
  - programming-languages
  - course/ibm-intro-software-engineering
aliases:
  - Programming basics
  - IBM Software Engineering Module 3
source: "IBM - Introduction to Software Engineering (Coursera), Module 3"
module: 3
created: 2026-12-11
---

# Basics of Programming

How code becomes something a CPU runs (compiled, interpreted, query and assembly languages), how to plan code (flowcharts, pseudocode), and the building blocks every language shares: branching, loops, identifiers, containers, functions and objects.

**Next:** [[Software Architecture, Design, and Patterns]]

> [!abstract] At a glance
> - CPUs only run **machine code**. A **compiler** translates a whole program ahead of time; an **interpreter** runs it as it goes. Most real languages mix both (Java and Python compile to bytecode first).
> - **High-level** languages (Python, SQL) hide the hardware; **low-level** **assembly** maps almost 1:1 onto CPU instructions.
> - Plan before coding: a **flowchart** draws the logic, **pseudocode** writes it in plain steps.
> - Logic = **branching** (if / else / switch) + **looping** (for / while / do-while), driven by **Boolean** conditions.
> - Building blocks: **identifiers** (constants and variables), **containers** (arrays, dynamic arrays), **functions**, and **objects** (data + methods).

```mermaid
flowchart LR
  SRC[Source code]:::key --> TR{Translate how?}
  TR --> COMP[Compiler]
  TR --> INT[Interpreter]
  TR --> ASM[Assembler]
  COMP --> MC[Machine code]:::ok
  INT --> MC
  ASM --> MC
  PLAN[Flowchart / pseudocode] --> SRC
  LOGIC[Branching + loops] --> SRC
  BLOCKS[Variables, arrays, functions, objects] --> SRC
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Running example: CanteenGo (made up)
> The college canteen pre-order app from [[Introduction to Software Development]]. Every code sample here is CanteenGo logic and was run on 2026-12-11 (Python 3.14.10, GCC 16.2.1, Node.js v26.15.0).

---

## Compiled vs interpreted languages

> [!note] Standard definitions
> - **Machine code:** "machine code is data encoded and structured to control a computer's central processing unit (CPU) via its programmable interface." ([Wikipedia](https://en.wikipedia.org/wiki/Machine_code))
> - **Compiling:** "Compiling is the process of transforming a computer program written in a given language into a set of instructions in another format or language. A compiler is a computer program to execute that task." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Compile))
> - **Interpreted:** "Python is an interpreted language, as opposed to a compiled one, though the distinction can be blurry because of the presence of the bytecode compiler." ([Python glossary](https://docs.python.org/3/glossary.html#term-interpreted))
> - **JIT:** "a compilation process in which code is translated from an intermediate representation or a higher-level language (e.g., JavaScript or Java bytecode) into machine code at runtime, rather than prior to execution." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Just_In_Time_Compilation))

> [!success] In simple words
> A **compiler** is a translator who translates the whole book before you read it: slow once, fast every time after. An **interpreter** translates line by line while you read: start at once, but slower. Modern languages blur this: they compile to an in-between **bytecode**, then interpret it or **JIT**-compile the hot parts.

```mermaid
flowchart LR
  C[C source]:::key -->|gcc| EXE[Executable machine code]:::ok
  J[Java source]:::key -->|javac| JB[Bytecode]
  JB -->|JVM + JIT| RUN1[Runs]:::ok
  PY[Python source]:::key -->|CPython| PB[Bytecode]
  PB -->|interpreter loop| RUN2[Runs]:::ok
  JS[JavaScript]:::key -->|V8 engine + JIT| RUN3[Runs]:::ok
  classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
  classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
```

> [!example] Tested: the same CanteenGo function, compiled vs interpreted
> ```c
> /* C: compiled ahead of time with gcc -O1 -S -masm=intel */
> int order_total(int price, int qty) { return price * qty; }
> ```
> GCC's x86-64 output is 3 real CPU instructions:
> ```text
> "order_total":
>     mov   eax, edi      # copy price into the result register
>     imul  eax, esi      # multiply by qty
>     ret                 # return
> ```
> The same function in Python, shown with `dis.dis(order_total)`: CPython compiled it to **bytecode**, which its interpreter then runs:
> ```text
> RESUME                   0
> LOAD_FAST_BORROW_LOAD_FAST_BORROW 1 (price, qty)
> BINARY_OP                5 (*)
> RETURN_VALUE
> ```
> The Python glossary says it directly: "Python source code is compiled into bytecode, the internal representation of a Python program in the CPython interpreter." ([Python glossary](https://docs.python.org/3/glossary.html#term-bytecode))

| | Compiled | Interpreted |
|---|---|---|
| When translated | Before running, once | While running |
| Output | An executable file | No separate file (bytecode may be cached) |
| Speed | Usually faster | Usually slower (JIT narrows the gap) |
| Errors found | Many at compile time | Many only when that line runs |
| Portability | Rebuild per OS/CPU | Runs wherever the interpreter runs |
| Course examples | C, C++, C#, Java | JavaScript, Python, Lua |

> [!warning] Course claims to correct
> - **"Compiled" and "interpreted" describe implementations, not languages.** Java is compiled, but to bytecode: "Java applications are usually compiled to bytecode that can run on any Java virtual machine (JVM)" ([Wikipedia](https://en.wikipedia.org/wiki/Java_(programming_language))). Python is "interpreted", yet compiles to bytecode (tested above).
> - Operating systems are not written "in C#". C# runs on the .NET runtime; the Windows, macOS and Linux kernels are mainly C with some C++ and assembly (general knowledge, not re-checked here).

> [!quote]- ⏭ Outdated, skip: "Android is written in Java" as the reason to learn Java for Android
> Android Developers: since 2019, "Jetpack libraries, Jetpack Compose, samples, and documentation are designed for Kotlin, and Android Studio creates new projects in Kotlin by default." ([Android's Kotlin-first approach](https://developer.android.com/kotlin/first))

> [!tip] ✅ Use today instead
> "If you're looking to build an Android app, start with Kotlin." ([developer.android.com](https://developer.android.com/kotlin/first)). Kotlin is fully interoperable with Java, so existing Java code still works.

## High-level vs low-level languages

> [!note] Standard definitions (Wikipedia: [High-level](https://en.wikipedia.org/wiki/High-level_programming_language), [Low-level](https://en.wikipedia.org/wiki/Low-level_programming_language))
> - "A high-level programming language is a programming language with strong abstraction from the details of the computer."
> - "A low-level programming language is a programming language that provides little or no abstraction from a computer's instruction set architecture, memory or underlying physical hardware"

| | High-level | Low-level |
|---|---|---|
| Reads like | Near-English (`SELECT price FROM menu`) | CPU instructions (`imul eax, esi`) |
| Tied to hardware | No | Yes: one assembly language per CPU family |
| One statement becomes | Many machine instructions | About one machine instruction |
| Course examples | SQL (query), Pascal (structured), Python (object-oriented) | ARM, MIPS and x86 assembly |

## Query languages and SQL

> [!note] Standard definitions
> - **Database:** "A database is a storage system that collects organized data, making it easier to search, structure, and extend." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Database))
> - **SQL:** "SQL (Structured Query Language) is a descriptive computer language designed for updating, retrieving, and calculating data in table-based databases." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/SQL))
> - **CRUD:** "CRUD (Create, Read, Update, Delete) is an acronym for ways one can operate on stored data." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/CRUD))

> [!success] In simple words
> A **query** is a question you send to a database. **Select** queries read data; **action** queries (INSERT, UPDATE, DELETE, CREATE) change it. **NoSQL** databases (MongoDB and others) store documents, key–value pairs or graphs instead of fixed tables.

> [!example] Tested: CanteenGo's menu table, full CRUD (Python's built-in `sqlite3`)
> ```python
> db.execute("CREATE TABLE menu (id INTEGER PRIMARY KEY, item TEXT NOT NULL, price INTEGER NOT NULL)")
> db.executemany("INSERT INTO menu (item, price) VALUES (?, ?)",
>                [("dosa", 60), ("idli", 40), ("coffee", 50)])                 # Create
> db.execute("UPDATE menu SET price = ? WHERE item = ?", (55, "coffee"))       # Update
> db.execute("DELETE FROM menu WHERE item = ?", ("idli",))                     # Delete
> db.execute("SELECT item, price FROM menu WHERE price < ? ORDER BY price", (100,)).fetchall()  # Read
> ```
> Output: `[('coffee', 55), ('dosa', 60)]`

> [!danger] Always use placeholders
> The `?` placeholders send values separately from the SQL text, so a student typing `'; DROP TABLE menu; --` as an item name stays harmless data. Never build SQL by gluing strings together.

> [!quote]- ⏭ Outdated, skip: DMX (Data Mining Extensions) in the list of query languages
> "Data mining was deprecated in SQL Server 2017 Analysis Services and now discontinued in SQL Server 2022 Analysis Services." ([Microsoft Learn](https://learn.microsoft.com/en-us/analysis-services/data-mining/data-mining-ssas))

> [!tip] ✅ Use today instead
> Query the data with SQL, then train models in Python (scikit-learn). See [[Introduction to Machine Learning with Scikit-Learn]].

## Assembly languages

> [!note] Standard definition
> "assembly language … is any low-level programming language with a very strong correspondence between the instructions in the language and the architecture's machine code instructions. Assembly language usually has one statement per machine code instruction (1:1)" ([Wikipedia](https://en.wikipedia.org/wiki/Assembly_language))

> [!success] In simple words
> Assembly gives each CPU instruction a short name (a **mnemonic**, such as `mov` or `imul`) plus **operands** saying which data to use. An **assembler**, not a compiler or interpreter, turns it into machine code. Each CPU family (x86, ARM, RISC-V) has its own.

> [!warning] The course's mnemonics come from a teaching model
> `INP`, `OUT`, `LDA`, `STA`, `ADD` are the instruction set of the **Little Man Computer**, "an instructional model of a computer, created by professor Stuart Madnick in 1965" ([Wikipedia](https://en.wikipedia.org/wiki/Little_Man_Computer); the instruction list matches the [LMC simulator help](https://peterhigginson.co.uk/lmc/help_new.html)). Real x86-64 code looks like the GCC output above (`mov`, `imul`, `ret`).

> [!tip] ✅ Also know: RISC-V
> Alongside the course's ARM, MIPS and x86: "RISC-V is a free and open standard instruction set architecture (ISA)" ([Wikipedia](https://en.wikipedia.org/wiki/RISC-V)). Even MIPS, the company, now builds RISC-V designs ([mips.com](https://mips.com/), Dec 2026).

## Organizing code: flowcharts and pseudocode

> [!note] Standard definitions
> - **Algorithm:** "An algorithm is a self-contained series of instructions to perform a function." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Algorithm))
> - **Flowchart:** "A flowchart is a type of diagram that represents a workflow or process." ([Wikipedia](https://en.wikipedia.org/wiki/Flowchart))
> - **Pseudocode:** "Pseudocode refers to code-like syntax that is generally used to indicate to humans how some code syntax works, or illustrate the design of an item of code architecture. It won't work if you try to run it as code." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Pseudocode))

> [!example] One CanteenGo rule, both ways: "Can this order be placed?"
> ```mermaid
> flowchart TB
>   S([Start]):::key --> IN[/Input: item, qty/]
>   IN --> D1{qty between 1 and 10?}
>   D1 -->|no| ERR[/Show: invalid quantity/]:::risk
>   D1 -->|yes| D2{Item in stock?}
>   D2 -->|no| OUT[/Show: sold out/]:::warn
>   D2 -->|yes| P[Total = price × qty]
>   P --> SHOW[/Show: total/]:::ok
>   ERR --> E([End])
>   OUT --> E
>   SHOW --> E
>   classDef key fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
>   classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
>   classDef warn fill:#ffedd5,stroke:#ea580c,color:#7c2d12
>   classDef risk fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
> ```
> ```text
> READ item, qty
> IF qty < 1 OR qty > 10 THEN
>     SHOW "invalid quantity"
> ELSE IF item is not in stock THEN
>     SHOW "sold out"
> ELSE
>     total ← price of item × qty
>     SHOW total
> END IF
> ```

| Shape | Meaning |
|---|---|
| Rounded capsule | Start / End |
| Rectangle | Process (a calculation or action) |
| Diamond | Decision (yes/no question) |
| Parallelogram | Input or output of data |
| Arrow | Flow to the next step |

| | Flowchart | Pseudocode |
|---|---|---|
| Form | Picture | Structured plain text |
| Best for | Small processes; explaining to non-programmers | Larger programs; close to the final code |
| Editing | Redraw boxes | Edit lines |
| Tools (course) | Microsoft Visio, Lucidchart, draw.io, DrawAnywhere | Any text editor |

> [!tip] ✅ Better alternative: diagrams as code
> The flowchart above is **Mermaid** text, like every diagram in these notes. It lives in Git next to the code, shows up in diffs, and renders on GitHub and in Obsidian. Drag-and-drop tools are still better for free-form whiteboarding.

## Branching and looping

> [!note] Standard definitions
> - **Boolean:** "In computer science, a Boolean is a logical data type that can have only the values true or false." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Boolean))
> - **Condition:** "A condition is a set of rules that can interrupt normal code execution or change it, depending on whether the condition is completed or not." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Conditional))
> - **Loop:** "A loop is a sequence of instructions that is repeated until a certain condition is met." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Loop))
> - **Switch:** "a switch statement is a selection control flow mechanism that changes execution control based on the value of an expression." ([Wikipedia](https://en.wikipedia.org/wiki/Switch_statement))

> [!success] In simple words
> **Branching** decides *which* code runs (if the student has a discount, subtract Rs 10). **Looping** decides *how many times* it runs (once per item in the cart). Both hinge on a true/false question.

> [!example] Tested: CanteenGo checkout (Python)
> ```python
> MAX_QTY = 10
>
> # Return the bill for one order, applying the student discount.
> def order_total(price: int, qty: int, is_student: bool) -> int:
>     if qty < 1 or qty > MAX_QTY:                 # branch: reject bad input first
>         raise ValueError(f"qty must be 1-{MAX_QTY}")
>     total = price * qty
>     if is_student and total >= 100:
>         total -= 10                              # flat Rs 10 off on Rs 100+
>     return total
>
> # Return a pickup message for an order status (match = Python's switch, since 3.10).
> def status_message(status: str) -> str:
>     match status:
>         case "placed":  return "Order received"
>         case "cooking": return "Being prepared"
>         case "ready":   return "Come to counter 2"
>         case _:         return "Unknown status"
>
> cart = [("dosa", 60, 2), ("coffee", 55, 1)]
> bill = 0
> for item, price, qty in cart:                    # for: once per cart line
>     bill += order_total(price, qty, is_student=True)
>
> queue = ["A12", "A13", "A14"]
> while queue:                                     # while: until the queue is empty
>     print(queue.pop(0), "->", status_message("ready"))
> ```
> Output: dosa ×2 = Rs 110 (discount applied), coffee ×1 = Rs 55, **bill Rs 165**; three "Come to counter 2" lines; `status_message("lost")` → "Unknown status"; `order_total(60, 0, False)` raises "qty must be 1-10".

| Construct | Checks the condition | Runs at least once? | CanteenGo use |
|---|---|---|---|
| `if` / `else` | Once | n/a | Apply the student discount |
| `switch` / `match` | Once, against many values | n/a | Order status → message |
| `for` | Before each pass, over a range or collection | No | Each cart item |
| `while` | Before each pass | No | Serve until the queue is empty |
| `do … while` | After each pass | **Yes** | Ask for a PIN, then re-ask if wrong |

> [!question] Did you know?
> Python has no `do … while`: `do` is not a Python keyword (`'do' in keyword.kwlist` → `False`). JavaScript has one; the test loop `do { n++ } while (n < 3)` ran 3 times. Python's `match` arrived with PEP 634 in Python 3.10 ([PEP 634](https://peps.python.org/pep-0634/)).

> [!quote]- ⏭ Outdated, skip: GoTo as a normal branching statement
> Edsger W. Dijkstra, "Go To Statement Considered Harmful", *Communications of the ACM* 11(3), 1968 ([doi:10.1145/362929.362947](https://doi.org/10.1145/362929.362947)), started the move to **structured programming**. Python and JavaScript have no `goto` (tested: `goto` is not a Python keyword, and `goto x;` is a SyntaxError in Node.js).

> [!tip] ✅ Use today instead
> `if` / `else`, loops with `break` / `continue`, early `return` from functions, and exceptions for errors.

## Identifiers: constants and variables

> [!note] Standard definitions
> - **Identifier:** "An identifier is a sequence of characters in the code that identifies a variable, function, or property." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Identifier))
> - **Constant:** "A constant is a value that the programmer cannot change, for example numbers (1, 2, 42)." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Constant))
> - **Variable:** "A variable is a named reference to a value." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Variable))

> [!success] In simple words
> Name things once and use the name everywhere. `MAX_QTY = 10` is a **constant**: change it in one place when the canteen changes the rule. `bill` is a **variable**: it changes as the cart is added up. Hard-coding `10` in five places is the bug waiting to happen.

> [!warning] "Constant" means different things per language
> - **Python** has no enforced constants. PEP 8: "Constants are usually defined on a module level and written in all capital letters with underscores separating words." ([PEP 8](https://peps.python.org/pep-0008/)). It's a convention only.
> - **JavaScript** `const` locks the *name*, not the object. Tested:
>   ```text
>   const menu = { dosa: 60 }; menu.dosa = 70   → { dosa: 70 }   (allowed)
>   menu = {}                                   → TypeError: Assignment to constant variable.
>   Object.freeze(menu); menu.dosa = 1          → { dosa: 70 }   (silently ignored)
>   ```

## Containers: arrays and dynamic arrays

> [!note] Standard definitions
> - **Array:** "An array is an ordered collection of data (either primitive or object depending upon the language). Arrays are used to store multiple values under a single variable name." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Array))
> - **Dynamic array:** "a random access, variable-size list data structure that allows elements to be added or removed." ([Wikipedia](https://en.wikipedia.org/wiki/Dynamic_array))
> - C++'s `std::vector` is specified as a **"contiguous container"** ([C++ draft standard, vector.overview](https://eel.is/c++draft/vector.overview)).

> [!example] Tested: C++ fixed array vs `std::vector`
> ```cpp
> int prices[3] = {60, 40, 50};       // fixed: size set at compile time
> std::vector<int> queue;             // dynamic: grows as you add
> for (int i = 1; i <= 5; ++i) queue.push_back(i);
> ```
> ```text
> push 1 -> size 1, capacity 1
> push 2 -> size 2, capacity 2
> push 3 -> size 3, capacity 4
> push 4 -> size 4, capacity 4
> push 5 -> size 5, capacity 8
> array size 3 | vector elements contiguous: yes
> ```
> The vector reserves spare room (the **capacity**) and doubles it when full, so most `push_back` calls are cheap.

> [!warning] Course mistake: "vectors are slower to access because elements are stored sequentially"
> Vector elements *are* stored side by side (contiguous, per the C++ standard and the test above), so reading `queue[i]` is as direct as reading an array. The real extra costs are occasional re-allocation when capacity runs out, and the unused spare capacity.

| Language | Fixed size | Dynamic size |
|---|---|---|
| C / C++ | `int a[3]` | `std::vector<int>` |
| Java | `int[]` | `ArrayList<Integer>` |
| JavaScript | n/a | `Array` (always dynamic) |
| Python | `tuple` (can't change) | `list` |

## Functions

> [!note] Standard definition
> "A function is a code snippet that can be called by other code or by itself, or a variable that refers to the function. When a function is called, arguments are passed to the function as input, and the function can optionally return a value." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Function))

> [!success] In simple words
> Write a task once, name it, reuse it: `order_total(price, qty, is_student)` takes input, processes it and returns output. **Define** it (`def` in Python, `function` in JavaScript), then **call** it. C and C++ also want it **declared** (a prototype) before use. **Built-in** functions come with the language (`print`, `len`); the rest you write.

> [!example] Applied
> In the checkout test, `order_total` is called once per cart line. When the canteen changes the student discount, one function changes and every caller gets the new rule.

## Objects and object-oriented programming

> [!note] Standard definitions
> - **OOP:** "OOP (Object-Oriented Programming) is an approach in programming in which data is encapsulated within objects and the object itself is operated on, rather than its component parts." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/OOP))
> - **Method:** "A method is a function which is a property of an object." ([MDN](https://developer.mozilla.org/en-US/docs/Glossary/Method))
> - **Procedural programming:** "a programming paradigm, classified as imperative programming, that involves implementing the behavior of a computer program as procedures that call each other." ([Wikipedia](https://en.wikipedia.org/wiki/Procedural_programming))

> [!success] In simple words
> An object bundles **state** (properties: what it *is*) with **behaviour** (methods: what it *does*). A real canteen order has state (id, items, status) and behaviour (add an item, compute the total); a software `Order` object mirrors that.

> [!example] Tested: an `Order` object (Python)
> ```python
> # An object bundles state (properties) and behaviour (methods).
> class Order:
>     # Create an order with an id and an empty item list.
>     def __init__(self, order_id: str):
>         self.order_id = order_id
>         self.items: list[tuple[str, int]] = []
>         self.status = "placed"
>
>     # Add an item and its price to the order.
>     def add(self, item: str, price: int) -> None:
>         self.items.append((item, price))
>
>     # Return the sum of item prices.
>     def total(self) -> int:
>         return sum(price for _, price in self.items)
>
> o = Order("A15"); o.add("dosa", 60); o.add("coffee", 55)
> print(o.order_id, o.status, o.total())    # A15 placed 115
> ```

| | Procedural | Object-oriented |
|---|---|---|
| Organized around | Functions acting on separate data | Objects that hold their own data and methods |
| CanteenGo | `order_total(items)` on a plain list | `order.total()` |
| Good for | Scripts, data pipelines, maths-heavy code | Systems with many interacting "things" (orders, users, menu) |
| Risk | Shared data changed from anywhere | Too many classes and boilerplate |

> [!warning] Common mistake: classes for everything
> A class is worth it when data and the functions on it belong together (an `Order`). A one-off calculation is clearer as a plain function. The course's engineers make the same point: over-structured OOP piles up boilerplate.

## Sources

- MDN glossary: [Compile](https://developer.mozilla.org/en-US/docs/Glossary/Compile), [JIT](https://developer.mozilla.org/en-US/docs/Glossary/Just_In_Time_Compilation), [Database](https://developer.mozilla.org/en-US/docs/Glossary/Database), [SQL](https://developer.mozilla.org/en-US/docs/Glossary/SQL), [CRUD](https://developer.mozilla.org/en-US/docs/Glossary/CRUD), [Algorithm](https://developer.mozilla.org/en-US/docs/Glossary/Algorithm), [Pseudocode](https://developer.mozilla.org/en-US/docs/Glossary/Pseudocode), [Boolean](https://developer.mozilla.org/en-US/docs/Glossary/Boolean), [Conditional](https://developer.mozilla.org/en-US/docs/Glossary/Conditional), [Loop](https://developer.mozilla.org/en-US/docs/Glossary/Loop), [Identifier](https://developer.mozilla.org/en-US/docs/Glossary/Identifier), [Constant](https://developer.mozilla.org/en-US/docs/Glossary/Constant), [Variable](https://developer.mozilla.org/en-US/docs/Glossary/Variable), [Array](https://developer.mozilla.org/en-US/docs/Glossary/Array), [Function](https://developer.mozilla.org/en-US/docs/Glossary/Function), [OOP](https://developer.mozilla.org/en-US/docs/Glossary/OOP), [Method](https://developer.mozilla.org/en-US/docs/Glossary/Method)
- [Python glossary](https://docs.python.org/3/glossary.html) (interpreted, bytecode); [PEP 8](https://peps.python.org/pep-0008/); [PEP 634](https://peps.python.org/pep-0634/)
- Wikipedia: [Machine code](https://en.wikipedia.org/wiki/Machine_code), [Java](https://en.wikipedia.org/wiki/Java_(programming_language)), [High-level](https://en.wikipedia.org/wiki/High-level_programming_language) and [Low-level programming language](https://en.wikipedia.org/wiki/Low-level_programming_language), [Assembly language](https://en.wikipedia.org/wiki/Assembly_language), [Little Man Computer](https://en.wikipedia.org/wiki/Little_Man_Computer), [RISC-V](https://en.wikipedia.org/wiki/RISC-V), [Flowchart](https://en.wikipedia.org/wiki/Flowchart), [Switch statement](https://en.wikipedia.org/wiki/Switch_statement), [Dynamic array](https://en.wikipedia.org/wiki/Dynamic_array), [Procedural programming](https://en.wikipedia.org/wiki/Procedural_programming)
- [Android's Kotlin-first approach](https://developer.android.com/kotlin/first); [Microsoft Learn: Data Mining (SSAS)](https://learn.microsoft.com/en-us/analysis-services/data-mining/data-mining-ssas); [mips.com](https://mips.com/); [LMC simulator help](https://peterhigginson.co.uk/lmc/help_new.html)
- Dijkstra 1968, [doi:10.1145/362929.362947](https://doi.org/10.1145/362929.362947) (checked via Crossref)
- [C++ draft standard: vector.overview](https://eel.is/c++draft/vector.overview)
- Code outputs: run locally on 2026-12-11 (Python 3.14.10, GCC/G++ 16.2.1, Node.js v26.15.0)
- Course structure: [IBM - Introduction to Software Engineering, Coursera](https://www.coursera.org/learn/introduction-to-software-engineering)
