# SAP for a growing business: a cycle company from 5 orders to a warehouse

*Research mode report · 2026-12-07 · Scope: business processes only, no SAP modules or technical detail · Example: a B2B cycle business selling to dealers and fleets · Setting: global, with an India case study · Purpose: learning (no decision, so no verdict or odds section)*

---

## Bottom line

- **SAP** is a German company, founded in 1972, that sells **ERP** (Enterprise Resource Planning) software. An ERP is one shared record of the whole business. Sales, stock, purchasing, people and money all write into the same book, so every team sees the same numbers.
- **A shop with 5 orders does not need SAP.** A notebook and a spreadsheet are enough while the owner can keep the whole business in their head.
- **The need appears when nobody can see the whole business any more:** two branches, a warehouse, hundreds of staff, credit given to dozens of business customers.
- **What SAP really sells is a standard way of running the core business cycles** (sell → get paid, buy → pay, hire → pay staff, record → report), with the software enforcing it.
- **The catch:** switching is expensive and risky. Hershey (1999) and Lidl (2018) show that a badly run switch can cost more than the software saves.

## 1. What SAP is, in plain words

On day one, the whole business lives in the owner's head and one notebook: who ordered what, what is in stock, who owes money. **An ERP is that notebook rebuilt so that 500 people can write in it at once.** Each person sees only their own page, and every entry updates every other page.

- *Enterprise Resource Planning:* planning the company's resources, which are money, stock, people, machines and time.
- *Single source of truth:* without it, sales keeps one list, the warehouse another and accounts a third, and the three never agree. With it, there is one record and every team reads from it.

SAP's own description of itself: software that unites "finance, procurement, HR, supply chain, customer experience" so that every part of the business is connected ([SAP Integrated Report 2025](https://www.lobbyregister.bundestag.de/media/d4/85/879601/SAP-Integrated-Report-2025.pdf)).

## 2. The story: one cycle business, four stages

**The business:** "Pedal & Co." (made up for this note) buys parts such as frames, tyres and chains, assembles cycles, and sells them to two kinds of business customers:
- **Dealers:** retail cycle shops that resell to the public.
- **Fleets:** delivery companies, rental operators and schools that buy in bulk and want servicing.

That makes it **B2B**: few customers, big orders, negotiated prices, and payment on credit (see the [B2B vs B2C note](B2B%20vs%20B2C%20businesses.md)).

| Stage | Size | What breaks | What fixes it |
|---|---|---|---|
| **1. Day one** | Owner + 2 helpers, 4–5 orders | Nothing yet. The owner remembers every order, part and debt. | Notebook, WhatsApp, a spreadsheet. **No SAP.** |
| **2. Busy shop** | ~15 staff, 40 dealers, 3 fleet contracts | **Stock is promised twice:** 200 cycles promised to a delivery firm, but the frames were already promised to dealers. **Cash runs short while sales grow,** because nobody tracks who owes what on 30-day credit. **Wrong prices on invoices,** because every fleet customer has its own price. | Accounting software plus an inventory spreadsheet. They are still separate tools, so someone reconciles them by hand every week. |
| **3. Second branch** | Two cities, ~60 staff | **Two stock registers:** one branch is out of tyres while the other has 500. **No one can say which branch makes money.** The owner can't be in both places, so approvals happen over the phone. | The separate tools start to fail. This is where small and mid-size ERPs come in. |
| **4. Central warehouse** | Hundreds of employees, 30 suppliers, thousands of parts | **Seasonal peaks** (school reopening, summer) need planning months ahead. **Shifts and payroll for 300 people.** **50 trucks a week to dispatch.** **Banks and auditors want reliable numbers** before lending. **"How much did we make on the delivery-firm contract last quarter?"** takes two weeks of spreadsheets to answer. | **This is ERP territory,** and where a system like SAP pays for itself, if the switch is done well. |

**The pattern:** a growing business doesn't fail for lack of software. It fails when information is split across people, places and tools, and nobody can see the whole. ERP exists to close that gap.

## 3. The five core business cycles

Businesses everywhere run the same few end-to-end cycles. These are business process names, not SAP modules, and every ERP is built around them.

```mermaid
flowchart LR
    R((One shared record))
    O[Order to Cash<br/>sell and get paid] --- R
    P[Procure to Pay<br/>buy and pay suppliers] --- R
    M[Plan to Produce<br/>assemble cycles] --- R
    H[Hire to Retire<br/>people and payroll] --- R
    F[Record to Report<br/>books, profit, tax] --- R
```

1. **Order to Cash (selling).** A dealer orders 50 cycles. The system checks stock and the dealer's **credit limit** and reserves the cycles. The warehouse picks, packs and ships them. An invoice goes out, the payment comes in, and anyone who pays late gets chased.
2. **Procure to Pay (buying).** Tyre stock falls below its reorder level. A purchase request goes for approval, and a purchase order goes to the supplier. When the goods arrive they are counted and checked, and the supplier's invoice is matched against the order and the delivery (the **three-way match**). Only then is the supplier paid.
3. **Plan to Produce (making).** The business forecasts demand, plans assembly, issues parts to the floor, and moves finished cycles into stock.
4. **Hire to Retire (people).** Hiring, onboarding, shifts and attendance, payroll, leave and exit.
5. **Record to Report (the truth about money).** Every step above creates its accounting entries automatically. At month end the books close, profit is shown per branch, per customer and per contract, and tax returns and audits draw on the same data.

### One fleet order, everywhere at once

A delivery company orders **200 cycles**:
- **Sales** enters the order once.
- **Stock** for it is reserved, and the warehouse sees the reservation.
- The system finds a **shortage of 120 tyres** and suggests a purchase to **purchasing**.
- The **assembly schedule** updates.
- **Finance** sees the expected revenue and checks the customer's credit.
- On delivery, the **invoice and tax** are created automatically.
- When the money arrives, the **books update** and management can see the profit on that one order.

**Without an ERP,** the same order takes six phone calls, four spreadsheets and about two days, and the numbers still disagree at month end. *(These counts illustrate the point; they are not measured.)*

### Why B2B makes this sharper

- **Credit:** business customers pay in 30, 60 or 90 days, so the company needs credit limits and collections, or it runs out of cash while showing profit.
- **Customer-specific prices** and contracts, with discounts by volume.
- **Bulk orders delivered in parts,** each part needing its own paperwork.
- **Fleet service contracts,** warranty claims and returns.
- **The customer's paperwork:** large buyers send formal purchase orders and expect invoices and delivery notes in a set format.

## 4. Short histories

**ERP, in one paragraph.** Manufacturers began using **MRP** (material requirements planning) software in the 1970s to work out which parts to buy and when. It grew to cover finance and other functions and was renamed **MRP II** (manufacturing resource planning). In the early 1990s, research firm **Gartner coined "ERP"** for the wider category: one integrated system with a central database covering accounting, HR, orders, sales and supply chain. Graphical screens and the web in the 1990s, then the cloud, made it easier to use and cheaper to run ([TechTarget](https://www.techtarget.com/searcherp/feature/ERP-evolution-sees-major-shifts-in-holistic-view-of-business)).

**SAP, in one timeline**

| Year | What happened |
|---|---|
| 1972 | Five former IBM engineers found SAP in Germany. First client: the German branch of chemicals firm ICI, for payroll and accounting. The idea was to process business data in **real time**, with data stored in the system instead of on punch cards. |
| 1979 | **R/2** (the "R" stands for real time) extends the software into materials and production planning. |
| 1992 | **R/3** is released. Its successor, ECC (2004), stays SAP's main product until S/4HANA. |
| 2015 | **S/4HANA**, the current generation, launches. Separately, **SAP Business One** is SAP's product for small firms. |
| 2025 | SAP is headquartered in Walldorf, with **€36.8B revenue** and **more than 110,000 employees**. |

Sources: [Wikipedia: SAP](https://en.wikipedia.org/wiki/SAP) (1972–2015 rows), [SAP Integrated Report 2025](https://www.lobbyregister.bundestag.de/media/d4/85/879601/SAP-Integrated-Report-2025.pdf) (2025 row).

## 5. Case study: the same business in India

*The company is made up; the rules and the industry figures are real.*

**Where:** Pedal & Co. starts in **Ludhiana, Punjab**, where about **90% of India's bicycles** are made. That figure comes from industry representatives quoted in the press, not from official statistics ([The Tribune](https://www.tribuneindia.com/news/ludhiana/cycle-industry-seeks-revival-amid-export-challenges), Jul 2025).

In India, tax rules push a growing B2B firm toward integrated software sooner than growth alone would:

| Stage | What Indian law adds | Why separate tools struggle |
|---|---|---|
| 2 → 3 | **E-way bill:** goods worth more than **₹50,000** need an electronic e-way bill before they move ([CBIC, Rule 138](https://cbic-gst.gov.in/ewaybill-rules.html)). A truck of 20 cycles to a Delhi dealer already qualifies. | Every dispatch needs data from both sales (the invoice) and the warehouse (the consignment). |
| 3 | **A branch in another state** needs its own GST registration, and **stock sent to that branch is taxed** like a sale, even though no money changes hands ([CBIC GST FAQ](https://cbic-gst.gov.in/aces/Documents/faq-on-gst.pdf), 2017). | Every transfer between branches needs a tax invoice, so stock and accounting must stay in step. |
| 3 → 4 | **E-invoicing:** once annual turnover crosses **₹5 crore** (rule in force since 1 Aug 2023), every **B2B invoice** must be registered on the government's Invoice Registration Portal ([GST Council, Notification 10/2023](https://gstcouncil.gov.in/node/4365); [Business Today](https://www.businesstoday.in/latest/economy/story/gst-e-invoicing-mandatory-for-businesses-with-aggregate-turnover-of-rs-5-crore-from-august-1-391659-2023-07-28), Jul 2023). At about ₹10,000 per cycle, that is roughly **5,000 cycles a year**. | Invoices now go through a government system, so billing has to be generated from software, not typed by hand. |

**How the Indian Pedal & Co. would likely grow:** a notebook and WhatsApp at first, then a desktop accounting package such as Tally or Zoho Books, then a mid-size ERP after the second state registration. A full SAP system would come only at warehouse scale. *This path is my illustration, not a measured pattern.*

## 6. The catch: when SAP is the wrong answer

- **Cost and effort.** The money is not only in the software. It goes on consultants, months of setup, cleaning old data, and retraining staff to work the system's way. The surveys are mixed:
  - In a survey of 113 people at 105 SAP customers, only **36%** said their project kept to its original plan, **52%** went over budget, and **48%** missed their business goals. It was a small survey, run by an SAP advisory firm ([Computer Weekly](https://www.computerweekly.com/news/252446965/Lidl-dumps-500m-SAP-project), Aug 2018).
  - Panorama Consulting's broader survey found that most enterprise software projects finish on time and on budget, but a significant share still run over ([Accounting Today](https://www.accountingtoday.com/news/one-third-of-enterprise-software-projects-have-time-cost-overruns-says-report), Mar 2024).
- **Hershey, 1999.** A **$112M** system (SAP plus two other vendors) went live just as Halloween orders were pouring in. Hershey couldn't deliver **$100M** of chocolates, and its stock fell **8%** ([CIO](https://www.cio.com/article/270245/supply-chain-management-supply-chain-hershey-s-bittersweet-lesson.html); [Computerworld](https://www.computerworld.com/article/2772084/10-famous-erp-disasters--dustups-and-disappointments.html)). Lesson: **never switch in your peak season.** For a cycle business, that means not just before schools reopen.
- **Lidl, 2018.** Lidl had gone live with SAP in its Austrian stores in 2015 and planned to roll it out to 10,000 stores. In 2018 it dropped the project, reported at **~€500M**, and went back to its own in-house system. The head of Lidl wrote to staff that the goals couldn't be reached without spending more than the company wanted ([Computer Weekly](https://www.computerweekly.com/news/252446965/Lidl-dumps-500m-SAP-project), Aug 2018). Lesson: **when a company's way of working doesn't fit the software's standard process, someone has to change, and changing the software is the expensive option.**
- **Too early is waste.** At stages 1–2, an ERP adds cost and paperwork that the business doesn't yet need.
- **SAP is one option among many.** Small and mid-size ERPs include SAP Business One, Microsoft Dynamics, Oracle NetSuite, Odoo and Zoho. Large companies mostly choose SAP S/4HANA or Oracle. *These are examples, not a ranking.*

**When to switch:** there is **no credible published base rate** for the size at which a firm should adopt ERP. A practical sign (*estimate*): staff spend hours every week reconciling separate tools, and the owner can't answer "what did we earn on that customer?" within a day.

## Facts, each with its catch

| Fact | The catch | Source, date |
|---|---|---|
| SAP founded 1972 by five ex-IBM engineers; R/2 1979, R/3 1992, S/4HANA 2015 | Wikipedia, a secondary source. SAP's own history pages block automated reading. | [Wikipedia: SAP](https://en.wikipedia.org/wiki/SAP), read 2026-12-07 |
| SAP 2025: €36.8B revenue, >110,000 employees | SAP's own report. Audited figures, but the descriptions of itself are marketing. | [SAP Integrated Report 2025](https://www.lobbyregister.bundestag.de/media/d4/85/879601/SAP-Integrated-Report-2025.pdf) |
| Gartner coined "ERP" in the early 1990s; MRP and MRP II came before it | Exact dates differ slightly between sources (MRP from the 1960s or the 1970s). | [TechTarget](https://www.techtarget.com/searcherp/feature/ERP-evolution-sees-major-shifts-in-holistic-view-of-business) |
| Hershey: $112M system, $100M of orders missed, stock −8% | The $112M was the total project cost, not the loss. CIO called the timing (go-live during the peak season) Hershey's real failure, not the software alone. | [CIO](https://www.cio.com/article/270245/supply-chain-management-supply-chain-hershey-s-bittersweet-lesson.html), [Computerworld](https://www.computerworld.com/article/2772084/10-famous-erp-disasters--dustups-and-disappointments.html) |
| Lidl dropped an SAP project reported at ~€500M | The €500M is a press figure, not one published by Lidl. One retailer's failure doesn't show that SAP fails for everyone. | [Computer Weekly](https://www.computerweekly.com/news/252446965/Lidl-dumps-500m-SAP-project), Aug 2018 |
| India: e-invoicing for B2B above ₹5 crore turnover from 1 Aug 2023 | The threshold has fallen over time (it used to be ₹10 crore) and could fall again. Check the current rule before relying on it. | [GST Council](https://gstcouncil.gov.in/node/4365), May 2023 |
| India: e-way bill above ₹50,000 consignment value | States can set different limits for movement within a state. | [CBIC Rule 138](https://cbic-gst.gov.in/ewaybill-rules.html) |
| India: stock transfers to an out-of-state branch are taxable | From a **2017** CBIC FAQ written against the draft GST law. The principle still holds, but I didn't read the current Act's text. | [CBIC GST FAQ](https://cbic-gst.gov.in/aces/Documents/faq-on-gst.pdf), Mar 2017 |
| Ludhiana makes ~90% of India's bicycles | An industry figure quoted in the press, not official data. Other articles say 75–90%. | [The Tribune](https://www.tribuneindia.com/news/ludhiana/cycle-industry-seeks-revival-amid-export-challenges), Jul 2025 |

## What would change this picture

- **Cheaper, faster cloud ERP for small firms** would move the "when to switch" point earlier, toward stage 2.
- **Lower Indian e-invoicing thresholds** would push small B2B firms onto software sooner.
- **AI agents doing back-office work** could change what an ERP is for. That's a direction to watch, not a measured fact (see the B2B note).

## Could not verify (left out of the conclusions)

- **"~80% of SAP's customers are small and mid-size firms."** Appears in SAP documents in search results, but sap.com blocked automated reading.
- **SAP's total customer count** (figures of 425,000 to 450,000+ appear on third-party pages). No official figure found.
- **"33% of ERP projects go over budget"** (Panorama 2024, via trade press). The full report wasn't reachable, so it is *low confidence*.
- **Pricing for SAP Business One.** Not published, and it varies by partner.
- **The often-repeated story that Lidl's main problem was valuing stock at purchase price, while SAP Retail uses retail price.** Not in the article I read.
- **That neither Lidl nor SAP ever confirmed the €500M figure.** Seen only in search snippets.

## Sources

Wikipedia: SAP (read 2026-12-07) · SAP Integrated Report 2025 · TechTarget on ERP evolution · CIO and Computerworld on Hershey · Computer Weekly on Lidl (Aug 2018) · Accounting Today on Panorama Consulting (Mar 2024) · GST Council Notification 10/2023 (May 2023) · Business Today (Jul 2023) · CBIC e-way bill Rule 138 · CBIC GST FAQ (Mar 2017) · The Tribune (Jul 2025). Links are in the sections and table above.
