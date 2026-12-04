# Command Deck Intake

A Claude plugin that turns something a client said — an email thread, a text
message conversation, a Fathom call, a phone call — into a reviewable **inbound
communication with suggested tasks** inside Command Deck, grouped by the team
that would do the work.

A person then opens `/inbound`, accepts what is real, and starts or extends a
project from it. That review is the point of the whole thing.

A signed **Statement of Work** takes the other route: `sow` reads it and builds
the **draft project** it describes, with every task staged and routed to its
team, for a person to review and push.

## What it does

```
email / SMS / Fathom link / phone call
        │
        ├─ read it            normalize into one envelope: channel, thread id,
        │                     time, participants, transcript, summary
        ├─ load the catalog   live services, tickets, teams, categories
        ├─ extract the work   one item per unit of work, each quoting the
        │                     words it came from
        ├─ match              (serviceKey, stepKey) where a ticket covers it
        ├─ route              a team on everything that stayed unmatched
        ├─ brief creative     Creative work in the fixed creative brief format
        ├─ ask what's missing the client, the owner, and when a phone call was
        └─ file it            one file_communication call
                                    │
                              waiting at /inbound
```

And from an SOW:

```
signed SOW (PDF / Word / text)
        │
        ├─ read it            header, deliverables per phase, timeline,
        │                     budgets, exclusions, client responsibilities
        ├─ client + owner     from the ClickUp folders; the owner is asked
        ├─ work items         one per deliverable a single team owns
        ├─ match + route      catalog ticket where one covers it, team otherwise
        ├─ propose            one table per team; waits for your go
        ├─ map team lists     every team used has a list in the client's folder
        └─ build the draft    create_project → set_project_scope →
                              answer_brief_question → create_task → update
                                    │
                              summary screen, for a person to push
```

## What it deliberately cannot do

**A conversation or a ticket ends at `/inbound`. An SOW ends at a draft
project.** Neither reaches ClickUp.

- **It cannot create work from a conversation.** Suggestions land in the review
  queue as proposals, and a person accepts them. Only a signed SOW stages tasks
  directly, because the client has already agreed to them.
- **Only `sow` creates a project, and only as a draft.**
- **It cannot reach ClickUp.** Tasks get there when somebody pushes a project
  summary in the app. No tool in the connector pushes.
- **It cannot invent a client.** A client is its ClickUp folder.
- **It does not edit the catalog.** It reports what is missing instead.

## Install

```bash
/plugin marketplace add frantmg/command-deck-intake
/plugin install intake@command-deck
```

You will be asked for one thing: the **MCP connection URL**. Get it from
**Configuration → Integrations** in Command Deck, by creating a connection with
the **read** and **write** scopes. It is shown once. Treat it like a password,
and revoke it on the same screen if it is ever exposed.

## Use it

```
/intake:comms     …then paste the email, the messages, or a Fathom link
/intake:ticket    …one piece of work you already know about
/intake:sow       …attach or paste a signed SOW
/intake:catalog   …show the live services, tickets and teams
/intake:client-report  …the latest on a client: updates, calls, tasks, projects
```

All three filing skills need a **client** and an **owner**, and ask only when
those are not already known. `comms` also asks when a phone call happened,
`ticket` may ask once about missing creative specifics, and `sow` shows a
proposal and waits for your go.

**Every Creative task** is written in one fixed brief format (Objective, Specs,
Resource, Deliverables, Acceptance, Handoff). Gaps are marked `_Not captured_`,
never guessed.

## What is in here

```
skills/
  comms/                 the conversation pipeline, the hard rules, the report
  ticket/                one known job; client + title + description required
  sow/                   a signed SOW → a draft project with staged tasks
  client-report/         the latest on one client, read-only
  creative-brief/        the fixed format every Creative task is written in
  pick-client/           the ClickUp-folder client picker
  read-communication/    email, SMS, Fathom, phone → one envelope; the dedupe key
  service-catalog/       loading the live catalog; what the shapes mean
  extract-work/          what counts as work, and what a good item looks like
  match-services/        when a ticket covers an ask, and when to leave it alone
  route-teams/           team on the ticket, team name on the suggestion
  file-communication/    the preflight, the call, reading the result
commands/
  catalog.md             thin alias; the skills own everything else
reference/
  ingest-payload.md      the field-by-field contract
  building-a-project.md  what a project needs, and why the queue builds it
  platform-model.md      the platform's rules, and why they exist
  worked-example.md      one invented Fathom call, end to end
  sow-worked-example.md  one invented SOW, end to end
  example-payload.json
scripts/
  file-communication.mjs fallback for when the connector is unavailable
  promote-release.sh     publishes main to the release branch the skill reads
  build-skill.sh         builds dist/deck.skill from the starter
dist/
  deck.skill             the file users download and upload to Claude
loader/
  deck/SKILL.md          the installable starter skill
  instructions.md        what the starter fetches and follows on every run
```

## The standalone skill

`deck` is a single-file skill for places where the plugin cannot be installed.
`loader/deck/SKILL.md` is only a starter: on every run it fetches
`loader/instructions.md` from the `release` branch, which picks the workflow and
fetches its files from the same branch. Users install it once and never need to
reinstall it when the workflows change.

To ship a change to users:

1. Merge it into `main`.
2. Run `scripts/promote-release.sh`. It shows what will go out, asks before
   pushing, and only ever fast-forwards `release` to `main`.

Every installed skill picks it up on its next run. GitHub's raw file cache can
take a few minutes to catch up.

`release` is what every user runs, so protect it on GitHub: only the maintainer
should be able to push to it, and force pushes should be blocked.

### Changing the starter itself

Users only need a new download when `loader/deck/SKILL.md` changes, which should be
rare. When it does:

1. Raise **Starter version** in `loader/deck/SKILL.md`, and **Latest starter
   version** in `loader/instructions.md` to the same number.
2. Run `scripts/build-skill.sh` and commit the new `dist/deck.skill`.
3. Merge and promote as above.

On their next run, anyone on an older starter is asked to update first: Claude
pauses, links `dist/deck.skill` and the upload steps, and carries on with the request
once they reply "done", or "skip" to go ahead without updating. It asks once per
conversation, and never refuses the request over the version. In Claude Code, a
copy installed directly in `~/.claude/skills/deck/` can be updated in place once the
user agrees. `promote-release.sh` refuses to promote if the two version numbers
disagree or `dist/deck.skill` does not match the starter.

## The fallback path

If the MCP connector is unavailable, a prepared payload can be filed directly:

```bash
COMMAND_DECK_URL=https://app.example.com INBOUND_API_TOKEN=… \
  node scripts/file-communication.mjs payload.json

node scripts/file-communication.mjs payload.json --dry-run   # validate locally
```

It has no catalog, so everything filed this way is unmatched and every
suggestion needs its own team.

## Patient and client data

These are healthcare client conversations. Nothing from a transcript belongs in
a log, a commit message, a filename, an analytics payload or a third-party
request, and a suggestion's title and description describe the work, never the
patient.

## Rules for this repository

This repository is public. It holds generic instructions and invented examples
only.

- **Never commit real client material**: no names, contacts, contracts, prices,
  budgets, transcripts, call links or catalog keys from a real account.
- **Write worked examples from scratch** with invented details and `example.com`
  addresses. Do not edit a real document until it looks anonymous.
- **Describe lessons from real runs in general terms.**
- **Never commit credentials**, including connection URLs.
- **Every change goes through a reviewed pull request** and must pass the scan.
