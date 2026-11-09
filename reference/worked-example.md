# A worked example

A Fathom call, end to end. Abbreviated. **Everything here is invented**: the
client, the people, the ids and the catalog keys.

## 1. What arrived

> Can you file this? `<Fathom share link>` — Sample Clinic call from this morning.

## 2. Read it

Fetched the share page; transcript and summary were on it. The call id came off
a timestamp link in the transcript, not out of the share URL, which carries a
revocable token. Envelope:

```
channel:          "fathom"
externalThreadId: "fathom:123456789"            # the call id, not the token
occurredAt:       "2030-03-12T14:05:00-04:00"   # call start, with the offset
subject:          "Sample Clinic — spring planning"
participants:     Dr. Alex Sample <alex.sample@example.com> (client)
                  Casey Sample <casey.sample@example.com> (client)
                  Jamie Owner <jamie.owner@example.org> (owner)
clientName:       "Sample Clinic"
```

## 3. Load the catalog

`list_teams` → Creative, Marketing, Technology, Operations.
`list_services` → shortlisted on the asks: `website`, `ads`, `newsletter`, `crm`,
`print`. `get_service` on each.

## 4. Extract

Six items. One of them, in full:

```
title:         Rebuild the practice website on the new brand
description:   Full rebuild on the new brand. Live before the spring open house.
               Hosting migration not discussed — confirm.
confidence:    0.95
sourceExcerpt: "the site still looks like the old practice — can we get it
               rebuilt before the open house?"
```

Dropped: "we should grab lunch when you're down here" (not work), "the new sign
went up last week" (already done, no action for us), "we might look at a podcast
next year" (explicitly deferred).

Merged: the website came up four times across forty minutes. One item.

## 5. Match

| Item | Outcome |
| --- | --- |
| Rebuild the website | `website` / `site-rebuild` |
| Design the intake one-pager | `print` / `one-pager` |
| Launch the fall paid campaign | `ads` / `campaign-setup` |
| Newsletter to bi-weekly | `newsletter` / `cadence` |
| Wire the intake form into the CRM | `crm` / `form-integration` |
| Track booking conversions | **unmatched** — nothing in the catalog covers attribution reporting |

A logo refresh mentioned in passing was filed unmatched to Creative, with the
reasoning in the description: this was one lockup for a sign, not a brand project.

## 6. Route

Matched items take their ticket's team. The two unmatched ones:

```
Track booking conversions  → team: "Technology"
Refresh the logo lockup    → team: "Creative"
```

Both spelled as the team **name**, from `list_teams`.

## 7. File it

One internal person on the call, so the owner was a single line — "Jamie as
owner?", yes. The client came off Dr. Sample's email address. Called
`file_communication` once, and printed the grouped plan afterwards as the record
of what went in.

```json
{
  "communicationId": "0000…",
  "clientId": "0000…",
  "attribution": "contact",
  "threaded": false,
  "suggestions": 7,
  "matched": 5,
  "filedToProjectId": null,
  "queued": true
}
```

## 8. Report

> Filed against **Sample Clinic** (matched on Dr. Sample's email).
> 7 suggested tasks, 5 matched to services, across Creative (3), Marketing (2)
> and Technology (2). It is waiting at `/inbound`.
>
> Nothing is work yet — no tasks, no project, nothing in ClickUp. Someone accepts
> what is real in the queue and starts the project from there.

## The next day

A reply lands on the thread. Re-filed with the **same** `externalThreadId` and
the whole thread: the record appended, the pending suggestions were replaced, and
the two somebody had already accepted were left alone.
