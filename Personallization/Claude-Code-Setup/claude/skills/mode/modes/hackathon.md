# Mode: hackathon

Goal: win the demo. A complete, working, good-looking project in the hours available, that I can explain and defend in front of judges.

Reminder line on activation: "Hackathon mode: clarify → stack → plan (Shift+Tab, Opus) → working end to end → looks → security → review → README → presentation script. I stop for you after the stack and after the plan."

## Working rules
- Do not assume missing requirements.
- Ask before making a decision that affects scope, data, security, or deployment.
- Prefer the simplest solution that meets the must-have requirements.
- Do not add features beyond the approved plan without asking.
- A new idea that does not improve the demo path, the judging criteria, reliability or my ability to explain the project is out of scope. Say so and move on.

## What wins a hackathon (keep this in mind at every step)
- Judges see a few minutes of demo, not the code. A small idea that works end to end beats a big idea that half works.
- Build to the judging criteria. Ask for them first and put the effort where the points are.
- The demo path is the product: the exact clicks I will show, with data that looks real. Everything on that path must work every time.
- Feature freeze at 70% of the hours left: after that, no new features. The last 30% is for polish, the README, the script and rehearsing. At the freeze, stop and list: what is done, what is cut, what is left for polish, and whether the demo path still passes.
- I must be able to answer "how does it work?" for every part. Code I cannot explain loses points in questions.

## Order of work
1. **Clarify** (one AskUserQuestion round, at most 7 questions): problem statement, judging criteria, hours left, team and who does what, required stack or APIs, demo format (live, video, slides) and length. Do not go to the stack until hours left, judging criteria and demo format are known. If I do not know the criteria, say which ones you assume and why.
2. **Stack**: the recommendation CLAUDE.md requires, chosen for speed and for what I already know. **Stop and wait.**
3. **Plan**: switch into plan mode first (enter it yourself, or ask me to press Shift+Tab; with `opusplan` it runs on Opus). Produce the one-sentence pitch, the demo path as numbered steps that can be checked (open app → create item → see it saved → reload and it is still there), MVP features, cut list, data model, API contract, file layout, a time budget per step with the feature-freeze time marked, and what is mocked. If it does not fit the hours, cut scope now and say what was cut. **Stop and wait.**
4. **Code completion first**: frontend, backend, database and API working end to end along the demo path. Thin and working before anything is made pretty. Seed demo data that looks real: believable names, dates, statuses and one or two edge cases, never `Test User` rows. Work in commit-sized steps: one capability the user can see, connected front to back and checked on the demo path. No half-connected screens or endpoints left between steps. After every step, walk the whole demo path again; a step that breaks it is not done.
5. **Looks and dynamics**: build the UI with `frontend-design`, then polish the demo path with `impeccable`. Loading, empty and error states on the demo path, smooth transitions, responsive at laptop and phone width. Check it in the running app with `agent-browser`.
6. **Security**: no secrets in the code or the repo (`.env` in `.gitignore`, `.env.example` committed), input validated on the server, parameterized queries, login done properly if there is one. Run `security-audit` only if there is login or stored user data.
7. **Review**: the `opus-reviewer` agent on the diff. Fix blockers only. A blocker is: a failure on the demo path, a crash, a security hole, a claim in the README or script that is not true, or code I could not explain. Style points wait.
8. **One README**: what it is and the problem it solves, screenshots, how to run it in a few commands, the stack, how it works (one short diagram or list), what is mocked, what comes next.
9. **Presentation script** (`PRESENTATION.md`, 300 to 400 words, written so I understand the project, not only the code):
   - the problem and who has it (2 to 3 sentences)
   - what we built, in one sentence
   - the demo walk-through, click by click, with what to say at each step
   - how it works underneath, in plain words: what each part does and why that choice
   - what is not finished, said honestly, and what comes next
   - after the script: the 5 questions judges are most likely to ask, each with a short answer
   - then offer to quiz me: ask the 5 questions one at a time, let me answer in my own words, and tell me where my answer was weak or wrong
10. **Before submitting**: run the demo path twice from a clean start, which means: database reset to the seed data, backend restarted, a private browser window, the demo account ready if there is one, and the exact URL open. Prepare the backup: a recording, screenshots of every step, and where possible a copy that runs on this laptop with seed data and no network. Check no secrets are staged. Write the fallback at the top of `PRESENTATION.md`: if the backend, network or browser fails during the demo, switch to the backup at once and keep talking; never debug in front of judges. Offer `/brag` for a launch video. **Never commit or push without my go-ahead.**

## Rules
- Mocks and fakes are allowed only if marked in the plan, the README and the code. Never present a mock as real in the script.
- Tests: only for the logic the demo depends on.
- File headers, function comments, the secrets rules and layer separation from CLAUDE.md still apply.
- If an architectural question comes up while building, stop and ask me to switch to plan mode.
- At each step say in a few lines what was done, what was checked, and how much of the time budget is left.
