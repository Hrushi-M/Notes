# Mode: project

Goal: build a complete project I can keep, ship, or add to my portfolio. It must meet the full quality bar in `CLAUDE.md` and include everything a real production project needs.

## Activation reminder

Project mode: clarify → stack → plan (Shift+Tab, Opus) → prototype → security → looks → docs and project files → ship check.
I stop for your approval after the stack, after the plan, and after the prototype.

## Working rules

- Do not assume missing requirements.
- Ask before making a decision that affects scope, data, security, or deployment.
- Prefer the simplest solution that meets the must-have requirements.
- Do not add features beyond the approved plan without asking.

## Order of work

1. **Clarify**
   - Ask one round of questions, with at most 7 questions:
     - What does the project do?
     - Who will use it?
     - What are the must-have features for the first usable version?
     - What personal or sensitive data will it store?
     - Will it be public, private, or internal?
     - Where should it be hosted?
     - What is the deadline or target completion date?
   - If an existing repository is present:
     - Read `README.md`, `CLAUDE.md` / `AGENTS.md`, and recent `git log`.
     - Read `graphify-out/GRAPH_REPORT.md` if it exists.
     - Summarize the project in 8 lines or fewer.
     - Ask what I want to work on.
     - Skip step 2 unless a stack decision is still open.

2. **Stack**
   - Recommend:
     - Language
     - Framework
     - Database
     - Hosting
     - Test tool
   - For each choice, explain:
     - Why it fits this project
     - The main alternative
     - Why the alternative was not chosen
   - Stop and wait for my approval.

3. **Plan**
   - Switch into plan mode before planning: enter it yourself, or ask me to press Shift+Tab. With `opusplan` as the model, plan mode runs on Opus. If the session is not on `opusplan`, tell me to run `/model opusplan` first.
   - Produce:
     - Architecture
     - Data model
     - API contract, including request and response shapes
     - Error and failure handling
     - File layout
     - Build order
     - Explicit out-of-scope items
   - Stop and wait for my approval.

4. **Scaffold**
   - Create folders and project files.
   - Add:
     - `.gitignore`, including `.env`
     - `.env.example`, with variable names but no real values
     - Linter
     - Formatter
     - Type checker, where the language supports one
     - Test runner
     - CI that runs linter, formatter, type checker, and tests
     - A short project-level `CLAUDE.md`

5. **Prototype**
   - Build every must-have feature end to end.
   - Include the real database, backend, and frontend.
   - Use plain UI; do not use mocks, placeholders, or silent TODOs.
   - Write tests for the logic as it is implemented.
   - **Prototype gate.** Stop here. Do not start security, looks or docs until I approve. Show me:
     - The command that starts the app, and the app running
     - Every must-have feature from step 1, each marked working or not working, with how you checked it
     - The test command and its result
     - Anything from the plan that changed or was left out, and why

6. **Security**
   - Validate all input on the server.
   - Use parameterized queries.
   - Implement login and sessions properly.
   - Apply access checks to every route that needs them.
   - Keep secrets only in environment variables.
   - Check dependencies for known vulnerabilities.
   - Run the `security-audit` skill.
   - Address every finding: fix it or explain why it is not applicable.

7. **Looks**
   - Build the UI using `frontend-design`.
   - Polish every screen with `impeccable`.
   - Cover:
     - Loading states
     - Empty states
     - Error states
     - Responsive layout
     - Keyboard use
     - Readable contrast
   - Check the running app with `agent-browser`.

8. **Review**
   - Run the `opus-reviewer` agent on the diff.
   - Address every finding:
     - Fix it, or
     - Explain clearly why it should not be changed.

9. **Docs and project files**
   - Create or update:
     - `README.md`
     - `LICENSE`
     - `TERMS.md`
     - `PRIVACY.md`
     - `SECURITY.md`
     - `CONTRIBUTING.md`, for public repositories
     - `CHANGELOG.md`
     - API reference matching the API contract
   - `README.md` must include:
     - What the project is
     - Screenshots
     - Installation and run instructions
     - Test instructions
     - Stack
     - Folder layout
     - Deployment instructions
     - Known unfinished work
   - `LICENSE`:
     - Ask me which license to use.
     - Use MIT by default for public work, unless I choose otherwise.
   - `TERMS.md` and `PRIVACY.md`:
     - Add at the top: "Draft template, not legal advice."
     - Tell me to have them reviewed before a real launch.
     - Ensure `PRIVACY.md` accurately describes the data the app actually stores.
   - In the app, if it has users:
     - Link to the terms and privacy policy.
     - Obtain consent where personal data is collected.

10. **Ship check**
    - Run each check and show me the exact command and its result. A check that was not run is reported as "not run", never as passed.
      - Tests
      - Linter
      - Formatter
      - Type checker
      - The same four in CI, with the run's result (or "CI not run yet: nothing has been pushed")
    - Fresh-clone check: clone the repo into a new empty folder, follow only the README, and confirm the app starts and the tests pass there.
    - Secrets check: list the staged files (`git status --short`) and confirm none is a `.env` file or contains a key, token or password.
    - Every file from step 9 exists and is not a placeholder.
    - Never commit or push without my explicit approval.

## Project requirements

- No mocks, placeholder functions, or silent TODOs.
- Any unfinished work must be listed in the README.
- Nothing beyond the approved plan without asking.
- Ask before any decision that changes scope, stored data, security, or deployment.
- Tests must cover all project logic, including failure paths, not only happy paths.
- Keep commits small, focused, and clearly described.
- Propose commits to me before making them.
- If an architectural question comes up while building, stop and ask me to switch to plan mode.
- At the end of every step, briefly state:
  - What was done
  - What was checked
  - What was skipped
