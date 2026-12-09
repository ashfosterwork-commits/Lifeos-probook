# STILL. OS — roadmap to a complete life, productivity and success manager

As of 9 Dec 2026 · owner: Ash · live copy: https://claude.ai/artifact/MkPiUoDiJJXAiY6vhhGksN

> This file mirrors the live roadmap doc. The weekly scout writes its findings to [`docs/scout/`](scout/); good finds get pulled into this plan.

## Vision

STILL. OS is one calm agent that runs your life, work and goals across a laptop, a phone and a watch, so you decide and it handles the rest. It replaces a dozen apps with one interface: you say what you want, and the screen becomes the workspace for it.

- **One agent, many workspaces.** Ask about money, travel, training or a project and the same screen turns into that workspace. No app switching.
- **Calm by default.** The home screen shows only what needs a decision today: one priority, a few glance cards, what the agent is doing in the background. Everything else waits until asked.
- **Success, not just tasks.** Goals sit above everything. Daily priorities, habits and agent work all trace back to a goal, and weekly reviews show progress toward it.
- **Never miss twice.** Missed habits and slipped tasks come back gently the next day, never as a wall of red.
- **Yours.** Your data lives in your own Cloudflare account and on your devices. The OS is open source NixOS you can rebuild and roll back.
- **One brand.** STILL. with the amber dot, quiet energy, the same palette on installer, lock screen, laptop, phone and watch.

## Where we are today

The foundation is built and its ISO compiles in CI; nothing has run on real hardware yet. The life-manager layer on top does not exist yet.

| Layer | Status |
| --- | --- |
| Base OS: NixOS 26.11 for the HP ProBook 635 Aero G8, Plasma 6 and Hyprland with Dux | Builds green, untested on hardware |
| Installer: automatic partitioning, one y/N, passwords up front, STILL. banner | Builds green, untested on a real disk |
| Disk: LUKS2 with recovery key, Btrfs subvolumes, hourly /home snapshots, hibernation | Builds green, untested |
| Travel: automatic time zone, captive portals, Tailscale, battery profiles | Builds green, untested |
| Brand: STILL. OS name, amber dot, lock screen, installer logo | Done |
| Agent groundwork: Claude Code installed, `~/still/services` folder | Done |
| STILL. core, laptop dashboard, Android launcher, watch app, agent | Designed in mockups only |
| Weekly scout: scheduled search for code, projects and ideas | Running weekly, reports in `docs/scout/` |

Repository: `ashfosterwork-commits/Lifeos-probook`; this roadmap is kept in it as `docs/ROADMAP.md`.

## Decisions

Every choice made so far, newest first; anything here can be reopened, but the plan assumes these.

| Decision | Choice | Why |
| --- | --- | --- |
| Research | A weekly scheduled scout searches everywhere for code, projects and ideas and commits a report to `docs/scout/` | The plan keeps improving without having to ask |
| Watch | Used Google Pixel Watch 3, 45 mm Wi-Fi, from a refurbisher with warranty (about £145) | Cheapest Pixel Watch still updated (to Oct 2027); native with the Pixel 8a; Wear OS app in the same Kotlin and Compose as the phone launcher; feeds Health Connect |
| Watch software | Modified stock Wear OS: a STILL. launcher replaces the home screen, Google and Fitbit apps removed over Wi-Fi ADB, STILL. watch face, tiles and complications; root only later if the launcher hits a wall | No unlock needed and nothing breaks; unlocking risks Wallet, updates and a brick with no USB port; AsteroidOS is an early port with Bluetooth broken |
| Morning check-in | Under 60 seconds, five questions or fewer, tap-able reasons for missed tasks, three taps on the watch | Gives the adaptive brain the "why" that sensors and bank data cannot |
| Check-in base | Modular tracking model from JournalOS (MIT, Laravel) plus Perfice's correlation logic (MIT) | Fits your Laravel background; correlations power the nightly reflection |
| Adaptive brain | Observe, remember, reflect nightly, re-plan weekly, suggest, learn | STILL. must update and suggest new paths, not follow a fixed plan |
| Agent pattern | Cloudflare Agents SDK, with Hermes-style memory files and a self-written skill library | Your Cloudflare stack, plus the most proven open self-improving agent design |
| Money | Starling personal access token, read-only scopes first, live webhooks to the core | Free for personal use, no 90-day reconnect; payments only ever with approval |
| Nudges | ntfy push with Accept, Snooze and Not for me; at most three proactive nudges a day | Interruption budget keeps it calm |
| Licences | MIT and Apache code may be reused; GPL, AGPL and source-available projects are reference only | Keeps a future STILL. product possible |
| Local AI | None on the laptop; rent hosted open-source models if ever needed | The Ryzen 5800U is too slow for useful local models |
| Brand | STILL. OS, amber dot everywhere it is shown; hostname still; user account ash | One product across drinks, OS, laptop, phone and watch |
| Laptop OS | NixOS 26.11 on the HP ProBook 635 Aero G8: encrypted Btrfs, hourly snapshots, hibernation, automatic installer | Built and passing CI; not yet booted on hardware |

## Architecture

The core lives in the cloud, not on the laptop, so the phone keeps working when the lid is shut.

```mermaid
flowchart TB
  laptop["Laptop · STILL. OS<br/>Quickshell dashboard, command bar<br/>local helper: OS changes, files, builds"]
  phone["Phone · Pixel 8a launcher<br/>cards, widgets, voice<br/>notifications, steps and sleep"]
  watch["Watch · Pixel Watch 3<br/>check-in, priority card, workout, nudges"]
  subgraph core["STILL. core · your own Cloudflare account"]
    api["Worker API<br/>cards, workspaces, commands, sign-in"]
    agent["Agent<br/>plans, drafts, acts via the Claude API"]
    data["Data<br/>D1: goals, tasks · Durable Objects: live"]
    jobs["Background jobs<br/>cron: job and fare watch · daily R2 backups"]
  end
  conns["Connections · each with its own revocable token<br/>Email · Calendar · Job boards · Starling · GitHub"]
  laptop <-->|sync, offline cache| core
  phone <-->|sync, offline cache| core
  watch <--> phone
  laptop -.-|Tailscale| phone
  core -->|reads freely · acts outward only after you approve| conns
```

Both devices read and write the same cards, and the Pixel Watch 3 joins through the phone as a third, smaller window (check-in, priority card, workout, nudges); one design-token file generates the laptop (QML/CSS) and phone (Compose Material 3) themes, and each workspace is data the agent fills, laid out in two columns on the laptop and one on the phone.

## Life areas STILL. manages

Seven areas, each a workspace the agent can open, all rolling up to your goals. Phase 1 ships the first three; the rest arrive in later phases.

| Area | What STILL. does | Data it uses | Phase |
| --- | --- | --- | --- |
| Today and goals | Morning check-in, morning brief, one priority, weekly review, goals with progress | Check-in answers, tasks, calendar, habits | 1 |
| Work and income | Remote job watch, applications pipeline, client work, invoices due | Job boards, email, your notes | 1 |
| Health and fitness | Training plan (fitness launcher), adaptive targets, sleep and steps, never-miss-twice habits | Pixel Watch 3 via Health Connect, workout logs, check-in | 1 |
| Projects and businesses | STILL. drinks trials, booking sites, side projects: next actions and status | Project notes, GitHub, your docs | 2 |
| Money | Spending today, budget by category, savings goals, bills and renewals | Starling API and webhooks, receipts | 2 |
| Travel | Trip plans, visas, bookings, checklists, fare watches | Bookings email, maps, your plans | 2 |
| People and learning | Follow-ups, birthdays, messages to reply to, courses and reading | Contacts, messages, notes | 3 |

## Morning check-in

A one-minute check-in each morning on the watch or phone records what sensors cannot: how you feel and why things did or did not get done.

1. **Rested?** One tap from 1 to 5. Sleep hours come from the watch, so they are never asked.
2. **Yesterday's workout?** Done, partly, or skipped; asked only if the plan had one and the watch did not log it.
3. **Unfinished tasks:** for each, one tap on a reason: no time, low energy, blocked, or no longer matters.
4. **Energy and mood now?** One tap each.
5. **Anything on your mind?** Optional voice note on the phone, transcribed.

Rules: five questions at most, skip anything already known, three taps on the watch for the short version, and one deeper question in the Sunday review instead of the daily check-in. Answers feed the nightly reflection, which looks for patterns such as low energy three days running or sleep lining up with skipped workouts.

## Roadmap

Four phases take STILL. from a base OS to a complete life manager by about August 2027; each gate is a usage test, not a feature list.

```mermaid
flowchart TB
  p0["Phase 0 · Foundation (now) · Dec 2026 – Jan 2027<br/>Boot the ISO on the ProBook, fix hardware, install; trim firmware once the Wi-Fi card is known.<br/>Prove snapshots, hibernate and travel networking in daily use."]
  g0{{"Gate: base OS used daily for 2 weeks with no data loss"}}
  p1["Phase 1 · Core and Today · Jan – Mar 2027<br/>STILL. core Worker, card types, laptop dashboard with command bar and workspace templates.<br/>Areas: Today and goals, Work and income, Health and fitness; morning check-in, brief and weekly review."]
  g1{{"Gate: morning brief opened 14 days running and drives the day"}}
  p2["Phase 2 · Phone, watch and more areas · Mar – May 2027<br/>Android launcher on the Pixel 8a, STILL. watch app, notifications, workout and request handoff.<br/>Areas: Projects and businesses, Money, Travel."]
  g2{{"Gate: launcher replaces the phone home screen for 30 days"}}
  p3["Phase 3 · Complete life manager · Jun – Aug 2027<br/>Area: People and learning; goals roll up all seven areas; agent opens workspaces beyond templates.<br/>Quarterly review: progress, habits and income trends in one view."]
  g3{{"Gate: all seven areas live and weekly review done 4 weeks running"}}
  p4["Later · STILL. as a product (optional) · 2027 onward<br/>Onboarding for other people, a hosted core option, STILL. drinks and OS under one brand."]
  p0 --> g0 --> p1 --> g1 --> p2 --> g2 --> p3 --> g3 -.-> p4
```

Dates are targets, not commitments: a phase moves on only when its gate is met.

## Privacy, security and reliability

The agent acts on your behalf, so its limits are set in code, not in prompts.

- **Your data, your account.** The core runs in your own Cloudflare account; no third-party app stores your life data. Secrets live in Worker secrets, never in the repo.
- **Ask before acting outward.** Sending a message, applying for a job, paying, booking or deleting always needs a tap to approve. Reading, drafting and planning do not.
- **Every action logged.** The agent writes what it did and why to an activity log you can open from any card.
- **Least privilege.** Each connection (email, calendar, bank) gets its own scoped token that can be revoked alone.
- **Works offline.** Every device caches today's cards; the laptop stays usable with no signal, and changes sync later.
- **Recoverable.** NixOS generations roll back the OS, snapper snapshots restore files, the core database is backed up daily to R2.
- **Device loss.** Laptop disk is encrypted with a recovery key kept off the device; the phone launcher signs out remotely from the core.

## Risks and open decisions

The biggest risk is building too wide before one loop works end to end; every phase ends with something used daily.

| Risk | Fallback |
| --- | --- |
| Hardware: Wi-Fi, sleep or hibernate fail on the ProBook | Fix from the live USB first; firmware trim waits for `lspci` output |
| Scope: seven areas at once, nothing finished | One area per phase, used daily before the next starts |
| Agent cost: Claude API usage grows with background jobs | Hourly jobs capped; cheaper hosted open-source models for routine summaries |
| Integrations: banks and job boards change or block access | Start with exports and email parsing; open banking later |
| Building solo while travelling, no laptop yet | Everything builds in CI from the phone; laptop needed only for testing |

Open decisions:

- [ ] Name for the agent itself, or simply STILL.
- [ ] Which job boards and email account the work area reads first
- [ ] Keep Plasma long term, or Hyprland plus the STILL. shell only
- [ ] Whether STILL. OS stays personal or becomes a product for others
- [ ] Rename the repo to `still-os` (on hold)

## The adaptive brain

STILL. is not a fixed plan: it runs a loop that watches what actually happens, reflects every night, re-plans every week, and proposes new paths as well as the current one.

```mermaid
flowchart LR
  observe["Observe · always<br/>Starling, health, laptop, calendar, jobs, chats"]
  remember["Remember<br/>update the model of you: facts with dates"]
  reflect["Reflect · nightly<br/>patterns, drift and what is stuck"]
  replan["Re-plan · weekly<br/>rank goals, paths and new opportunities"]
  suggest["Suggest<br/>up to 3 nudges a day, each worth interrupting"]
  learn["Learn<br/>yes, snooze or no tunes what comes next"]
  centre(("Your goals +<br/>model of you"))
  observe --> remember --> reflect --> replan --> suggest --> learn --> observe
  observe -.- centre
  replan -.- centre
```

- **Seeded with what is already known.** First run imports your profile, work history, the "never miss twice / steady beats spectacular" rules and every idea in your portfolio (STILL. drinks, booking sites, The Quiet Engine, fitness launcher, guesthouse plans, job search and more), then a short onboarding chat confirms and corrects it.
- **A model of you that changes.** Each fact carries a date range, so "wants remote work" or "based in Cambodia" can expire without losing history.
- **An opportunity portfolio, re-ranked weekly.** Every idea is scored on fit, time to first income, cost, energy and momentum; STILL. also recommends pausing or dropping ideas, not only adding them.
- **Explore as well as exploit.** About 80% of suggestions push the current path; about 20% are small, time-boxed experiments (a one-week test, a landing page, a single outreach) proposed from your skills and what has worked before.
- **An interruption budget.** At most three proactive nudges a day, each scored on usefulness against the cost of interrupting; delivered as phone notifications with Accept, Snooze and Not for me.
- **Learns from your answers.** Accepted, snoozed and rejected suggestions train what it proposes next; procedures that work are saved as reusable skills.
- **Updates itself.** STILL. can propose changes to its own config and code as pull requests on this repo; CI builds them, you approve, and NixOS can roll back any change.
- **Honest by design.** It says when a plan is not working, never acts outward without approval, and shows why it suggested something.

## Open-source building blocks

Most of STILL. can be assembled from maintained open-source parts; the custom work is the core, the cards and the brand. Researched 9 Dec 2026.

| Area | Project | What STILL. takes from it | Notes |
| --- | --- | --- | --- |
| Money | [domdomegg/starling-bank-mcp](https://github.com/domdomegg/starling-bank-mcp) | Ready-made Starling tools for the agent: balances, transactions, savings goals | Payments need a separate signing key; give it a read-only token. Its HTTP mode has no auth, so keep it behind the core |
| Money | [mattoddie/starling-mcp](https://skills-hub.ai/mcp-servers/io-github-mattoddie-starling-mcp) | Read-only alternative: balances, spending, bills, Spaces | Safer default for phase 2 |
| Money | [iamkanishka/starlingbank-go](https://pkg.go.dev/github.com/iamkanishka/starlingbank-go) | Reference for feed items, spending categories and webhook signature checks | Port the HMAC check to the Worker |
| Money | [fintech-to-ynab Starling guide](https://github.com/syncforynab/fintech-to-ynab/wiki/import:-Starling-Bank) | How to wire Starling personal webhooks for instant transactions | Pattern only |
| Money | [Actual Budget](https://github.com/actualbudget/actual) | Envelope-budget model and category ideas | Local-first; reference, not embedded |
| Agent | [cloudflare/agents](https://github.com/cloudflare/agents) | The STILL. core itself: Durable Object agents with state, scheduling, MCP, email | Fits your Cloudflare stack directly |
| Agent | [OpenClaw](https://github.com/openclaw/openclaw) | Memory-as-files idea, chat channels (WhatsApp, Telegram) | Reference for later; very large project |
| Sync | [TinyBase](https://tinybase.org/guides/integrations/cloudflare-durable-objects) | Offline cache plus sync between laptop, phone and core via Durable Objects | Has a ready Vite template |
| Workspaces | [A2UI](https://github.com/google/A2UI) | Agent describes a workspace as JSON; each device draws it with native components from an approved catalog | 1.0 has web and Android renderers; matches the template approach |
| Design | [Style Dictionary](https://github.com/style-dictionary/style-dictionary) + [sd-compose](https://github.com/C5FR7Q/sd-compose) | One STILL. token file to Compose theme and CSS; QML singletons via a small custom format | |
| Phone | [ARK-launcher](https://github.com/jrs8205/ARK-launcher) | Compose and Material 3 launcher skeleton | Apache-2.0: safe if STILL. becomes a product |
| Phone | [Focus Launcher](https://github.com/mslalith/focus_launcher) / [inkOS](https://github.com/gezimos/inkOS) | Calm, minimal home-screen patterns | GPL-3.0: read for ideas, do not copy code into a closed product |
| Health | [Health Connect codelab](https://developer.android.com/codelabs/health-connect) + [HealthConnect_to_HomeAssistant](https://github.com/AyraHikari/HealthConnect_to_HomeAssistant) | Steps, sleep and workouts into the fitness card; background sync with WorkManager | |
| Habits | [Beaver Habits](https://github.com/daya0576/beaverhabits) / [Neohabit](https://github.com/Vsein/Neohabit) | Streak and "X times in Y days" habit models for never-miss-twice | |
| Check-in | [JournalOS](https://github.com/djaiss/journalOS) | Modular daily tracking (sleep, mood, work, health) | MIT, Laravel |
| Life OS | [Edi Life OS](https://glama.ai/mcp/servers/b1iffca9u3) | Closest existing product: goals, habits, money, projects plus an MCP server | Benchmark for features |
| Work | [JobSpy](https://github.com/speedyapply/jobspy) | Daily remote-job scrape from LinkedIn, Indeed and others, UK included | Python: run as a GitHub Actions cron that posts to the core |

Starling access for personal use is a free personal access token created at developer.starlingbank.com; its licence is for personal, not business, use, so a public STILL. product would need Starling's partner route instead.

## Deeper building blocks

These are the less obvious projects behind the adaptive brain: agents that learn, user models, pattern finders and opportunity scouts. Licence matters if STILL. is ever sold: AGPL and source-available projects are for ideas only.

| Area | Project | What STILL. takes from it | Licence / notes |
| --- | --- | --- | --- |
| Learning loop | [Hermes Agent](https://github.com/NousResearch/hermes-agent) | Writes a reusable skill after hard tasks, improves it in use, keeps `user.md` and `memory.md`, nudges itself to save preferences, built-in cron, Telegram and WhatsApp gateway | MIT. Closest match to a self-improving STILL. agent |
| Reflection | [Letta sleep-time agents](https://docs.letta.com/guides/agents/sleep-time-agents) | A second agent that runs between sessions, consolidates memory and writes lessons while you are away | Pattern for the nightly reflection job |
| User model | [Graphiti](https://github.com/getzep/graphiti) | Facts with validity windows ("wants remote work, as of Dec 2026"), so the model of you changes over time without losing history | Needs Neo4j; copy the idea into D1 tables with valid_from and valid_to |
| Proactivity | [ProactiveAgent](https://github.com/thunlp/ProactiveAgent) and [ProAct](https://arxiv.org/pdf/2605.25971) research | Suggest without being asked; weigh usefulness against interruption cost; learn from accepted and rejected suggestions | Research code; use the scoring rule, not the code |
| Curriculum | [Voyager](https://arxiv.org/abs/2305.16291) | Proposes the next challenge from current skills and stores what worked as a growing skill library | The model for "suggest new things, not just the current path" |
| Life OS harness | [danielmiessler/LifeOS](https://github.com/danielmiessler/LifeOS) | Current state to ideal state hill-climbing; captures who you are and where you are going; modifies itself | Strong reference for the strategy layer |
| Life OS app | [Matixpod/Life_OS](https://github.com/Matixpod/Life_OS) | 12 life domains, an AI score for each day, history compression, 13-tool MCP server, Anthropic SDK | Very close to STILL.; read its schema |
| Life OS app | [Wolfgangrush/lifeos](https://github.com/Wolfgangrush/lifeos) | Peak-energy nudges, nightly summary, Sunday weekly review | Good list of proactive moments |
| Onboarding | [Edwin](https://github.com/bwelker/edwin) | Built on Claude Code; a 15-minute onboarding chat where it learns who you are; a "Briefing Book" by domain | Model for STILL.'s first-run setup |
| Patterns | [PersonaOS](https://serafim-builds.github.io/PersonaOS/) and [AisthOS](https://dev.to/desve/aisthos-the-os-that-grows-with-you-33j2) | Surfaces what is repeating, drifting or stuck; fast, nightly and weekly learning tracks; one portable profile file | MIT; ideas for the reflection outputs |
| Trust | [AgntSpace](https://pypi.org/project/agntspace/) | An editable agreement that sets what the agent may do alone | Model for STILL.'s permission levels |
| Correlations | [Perfice](https://github.com/p0lloc/perfice) | "Mood is better when you sleep longer" style insights, goals over several metrics, Health Connect import | MIT, Svelte; reuse the correlation logic |
| Laptop signals | [ActivityWatch](https://github.com/ActivityWatch/activitywatch) + [aw-watcher-window-hyprland](https://docs.activitywatch.net/en/latest/watchers.html) | Where your laptop time actually goes, via a local REST API | MPL-2.0; add to the NixOS build |
| Screen memory | [screenpipe](https://github.com/screenpipe/screenpipe) | Searchable memory of what you saw and did, through MCP | Now source-available: personal use only. Optional and heavy |
| Money | [favai](https://pypi.org/project/favai/) / Beancount MCP | Plain-text ledger the agent reads and writes; LLM categorises, you confirm, rules learn | Alternative money backend to D1 |
| Scouting | [changedetection.io](https://github.com/dgtlmoon/changedetection.io) / [Huginn](https://github.com/huginn/huginn) | Watch careers pages, prices, grant and competition pages; event chains that trigger agent work | Self-hosted; changedetection has job-page examples |
| Research | [Khoj](https://github.com/khoj-ai/khoj) | Scheduled research automations and personal newsletters | AGPL: ideas only |
| Work | [ApplyPilot](https://pypi.org/project/applypilot/) | Scores jobs 1–10 against your CV, tailors the CV per job, human-in-the-loop before submitting | AGPL; AIHawk's auto-apply is no longer open source |
| People | [Monica](https://github.com/monicahq/monica) | Stay-in-touch intervals, birthdays, notes per person | Laravel, so familiar code; for phase 3 |
| Nudges | [ntfy](https://github.com/binwiederhier/ntfy) | Push to the phone with action buttons (Accept, Snooze, Not for me) | NixOS module `services.ntfy-sh`; Android app open source |

## Next actions

- [ ] Buy a used Pixel Watch 3, 45 mm Wi-Fi, from a refurbisher with warranty; check battery health and that it is off the seller's account
- [ ] Boot the ISO from a USB stick on the ProBook and send `lspci -nnk` output (unlocks hardware fixes and the firmware trim)
- [ ] Install STILL. OS once the live checks pass, and confirm cold boot, sleep, hibernate and Wi-Fi
- [ ] Start phase 1: scaffold the STILL. core on the Cloudflare Agents SDK with the card types, the Today workspace, the morning check-in and seeded profile
- [ ] Create a read-only Starling personal access token, ready for the money card in phase 2
- [ ] Review the weekly scout report in `docs/scout/` and pull good finds into this plan
