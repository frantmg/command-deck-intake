# One SOW, end to end

**This SOW is invented**: the client, the people, the prices and the catalog keys
are all made up. A real run copies every key from `get_service` in that session.

SOW `SAMPLE-0001`: *Sample Clinic Community Outreach Program*, for Sample Health
LLC. Signed 8 Mar 2030.

## 1. The outline

| | |
| --- | --- |
| Client entity | Sample Health LLC |
| Practice | Sample Clinic, with two locations: Northside and Southside |
| Project | Sample Clinic Community Outreach Program |
| Dates | Effective date left blank; both parties signed 3/8/2030, so `briefDate: 2030-03-08` |
| Phase 1 (Month 1, one-time) | §2.1 brand, §2.2 print and event support, §2.3 marketing onboarding. Three revision rounds per creative deliverable. |
| Phase 2 (Month 2 on) | §3.1 search ads, §3.2 social, §3.3 reporting |
| Media budgets (monthly, client-paid) | Search $1,000 · Social $500 |
| Excluded | §4.1 optional add-on service · §4.2 hourly work, which needs an estimate approved first |
| Pass-through | Event sponsorship, chosen by the client |
| Timeline | March: agreement and rebrand · April: launch · June: first review |
| Client responsibilities (§6) | Admin access to ad accounts and website; a staff contact; approvals within an agreed time; clinical content reviewed |

`dueDate` is **null**. "April" is a month, not a day.

## 2. Client and owner

`list_clickup_folders` is queried with both "Sample Clinic" and "Sample Health".
One folder matches → say which, and use it. Two match, or none → ask. The owner
was not named, so it is asked.

## 5–6. Work items, matched and routed

This is the working table. What the user sees is the same rows split into one
table per team, in the format of **The proposal** in the skill.

| # | Item | SOW | Team | How it is staged |
| --- | --- | --- | --- | --- |
| 1 | Logo update: primary and secondary versions | §2.1 | Creative | `create_task` (creative brief) |
| 2 | Brand standards guide and final logo files | §2.1 | Creative | `create_task` (creative brief) |
| 3 | Stationery templates | §2.2 | Creative | `create_task` (creative brief) |
| 4 | Services flyer | §2.2 | Creative | `create_task` (creative brief) |
| 5 | Search ad campaigns: build, then manage | §2.3, §3.1 | Marketing | scope `ads` → `search-campaign` |
| 6 | Social ad campaigns: build, then manage | §2.3, §3.2 | Marketing | scope `ads` → `social-campaign` |
| 7 | Organic social content | §3.2 | Marketing | scope `content` → `social-posts` |
| 8 | Local listings: rename, then maintain | §2.3, §3.1 | Marketing | `create_task` |
| 9 | Open-house event support | §2.2 | Marketing | `create_task` |
| 10 | Monthly lead and booking report | §3.3 | Technology | `create_task`; routing is a guess |
| 11 | Staff training on lead handling and reporting | §2.3 | Operations | `create_task` |
| 12 | Open Items & Blockers | §6, §2.2 | Operations | always in scope, answered with the §6 responsibilities and the sponsorship choice |

These decisions follow the SOW rules in the skill:

- **Build plus manage is one item** (5, 6, 8). The SOW lists each twice, once in
  setup and once in ongoing services.
- **Not items:** the client's own responsibilities, the optional add-on and hourly
  work, and the sponsorship cost (pass-through, recorded as a dependency on 9).

Scope: `ads`, `content`, plus the blockers ticket, which is always on.
`content.blog-posts` comes in with `content` and is not in the SOW, so it
goes on the **skip on the brief screen** list.

## 7. Two descriptions

**Item 1, Creative** (title `Logo update`; ClickUp shows `Creative: Logo update`):

```markdown
**Objective:**
Introduce the clinic's new brand with an updated logo.

**Specs:**
* Requirements: A primary logo and a secondary version
* Size: N/A
* Fonts: _Not captured_
* Legal: _Not captured_

**Resource:**
* Assets needed: The current logo and source files

**Deliverables:**
* Primary and secondary logo versions, in print and digital formats

**Acceptance:**
* Client approval, within up to three rounds of revisions

**Handoff:** To Creative (brand standards) and Dev (website)
* Package: Final logo files in print and digital formats
```

**Item 8, Marketing** (title `Local listings: rename, then maintain`):

```markdown
Update the local listings for Northside and Southside to the new name ready for the April launch, then keep them current monthly.

**Scope (SOW §2.3, §3.1):** Listings renamed for launch; listings maintained monthly.
**Cadence:** Built in Phase 1, managed monthly from Month 2
**Depends on:** Admin access to the practice's listings (SOW §6)

> "Local listings updated to the new name and maintained monthly." (SOW §3.1)
```

## 9. Brief answers

Only what the SOW states:

| Question | Answer |
| --- | --- |
| `ads.search-campaign.budget` | $1,000/month (client-paid media) |
| `ads.search-campaign.locations` | 2 |
| `ads.social-campaign.budget` | $500/month (client-paid media) |
| Open Items & Blockers | the §6 responsibilities and the sponsorship choice |

Everything else (conversion events, competitors, keyword focus, access status) is
unanswered, and it is reported as a gap.

## 10. What the report leaves open

- Creative gaps: Fonts and Legal on item 1, read from the staged descriptions.
- No launch day: the SOW says April.
- Skip on the brief screen: `content.blog-posts`.
- Not in scope: the optional add-on and hourly work.
- The SOW link field on the project, to be set in the app.
