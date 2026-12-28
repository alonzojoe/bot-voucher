# Bot Voucher

A macOS script that watches the Shopee app on the user's own iPhone through iPhone Mirroring and claims a target voucher when it appears.

## Hard rules for the bot

- The user types every PIN and password themselves. At those screens the bot stops and alerts them.
- When Shopee shows a verification or captcha screen, the bot stops and alerts the user.
- Cover the address, phone number and names in a screenshot before saving it as a test fixture.

## Commits

One small change per commit, in the order the work was done. The message is a single subject line, `<type>: <what changed>`, lower case, in plain English a teammate would say, e.g. `feat: read a voucher's discount from the product page`. The types are the branch types below.

The user is the only author. Commits, pull requests, issues and comments carry their words alone, with no `Co-Authored-By` trailer, no "Generated with" line and no other mention of Claude.

## Branch names

Name every new branch `<type>/<short-kebab-description>`, e.g. `feat/claim-voucher`. The type joins with `/` because git rejects `:` in branch names.

Types: `feat` (new feature), `fix` (bug fix), `docs`, `chore` (maintenance, dependencies), `perf`, `refactor`, `test`, `build`, `ci`, `style` (formatting only), `revert`.

## Pull requests

`main` only changes through merged pull requests. Each feature starts on a new branch off `main`, and every commit for it lands on that branch. When the last commit is pushed, open one pull request and merge it into `main` with a merge commit straight away.

Title: `<Type>: <What changed>`, using a branch type above, with the type and the first word after the colon both capitalised, e.g. `Feat: Claim a target voucher`, `Fix: Resolve misread price`.

Description: plain English sentences, written the way a person would explain the change to a teammate. Use only commas and full stops for punctuation, leaving out parentheses, slashes, quotation marks and em dashes. End with what was tested and what was not.

A feature branch opens with its plan. The first commit, `docs: plan <feature>`, adds `docs/specs/NNNN-<name>.md` with the sections Problem, Solution, Decisions, Tests and Not in this change. New terms go into `GLOSSARY.md` in the next commit. The last commit records in the plan how the change held up in testing.

## Issues

Specs and issues live in GitHub Issues for `alonzojoe/bot-voucher`, through the `gh` CLI. A spec that is ready to build carries the `ready-for-agent` label.

## Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root, each created when first needed. Name domain concepts with the glossary's terms.
