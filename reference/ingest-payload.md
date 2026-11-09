# The ingest payload

One shape, two doors: the `file_communication` MCP tool and the fallback script.

```json
{
  "channel": "fathom",
  "externalThreadId": "fathom:123456789",
  "occurredAt": "2030-03-12T14:05:00-04:00",
  "subject": "Sample Clinic — spring planning",
  "participants": [
    { "name": "Dr. Alex Sample", "handle": "alex.sample@example.com", "role": "client" },
    { "name": "Jamie Owner", "handle": "jamie.owner@example.org", "role": "owner" }
  ],
  "transcript": "…full transcript with speaker labels…",
  "summary": "Spring planning call. Website rebuild and booking tracking for the fall campaign.",
  "clientName": "Sample Clinic",
  "suggestions": [
    {
      "title": "Rebuild the practice website on the new brand",
      "description": "Full rebuild on the new brand. Must be live before the spring open house. Hosting migration not discussed — confirm.",
      "serviceKey": "website",
      "stepKey": "site-rebuild",
      "confidence": 0.95,
      "sourceExcerpt": "the site still looks like the old practice — can we get it rebuilt before the open house?"
    },
    {
      "title": "Track booking conversions from the fall campaign",
      "description": "They want to see bookings attributed to the fall campaign, not just form fills. No tooling named on the call.",
      "team": "Technology",
      "confidence": 0.7,
      "sourceExcerpt": "I want to know how many of those actually turned into booked appointments"
    }
  ]
}
```

## Envelope

| Field | Type | Notes |
| --- | --- | --- |
| `channel` | `"sms" \| "email" \| "fathom" \| "phone" \| "note"` | **Required.** `phone` is an unrecorded phone call; `note` is something written down with no conversation behind it. |
| `externalThreadId` | string, ≤ 400 | The dedupe key, unique per organization. The client is **not** part of it, and a filing naming a different client is refused. Omit it and every post creates a new record. For Fathom it is the numeric call id, never the share token from the URL. |
| `occurredAt` | ISO 8601 **with offset** | When the client said it. Defaults to now, which is wrong for anything forwarded. |
| `participants` | array, ≤ 50, of `{ name, handle, role }` | `handle` is the email address or phone number, and is what attribution matches on. Exactly one carries `role: "owner"`. |
| `subject` | string, ≤ 500 | Null for SMS. |
| `transcript` | string, ≤ 500 000 | The faithful record. |
| `summary` | string, ≤ 10 000 | Optional. |
| `clientId` | uuid | A hint, verified against the organization. |
| `clientName` | string, ≤ 200 | A hint, matched exactly and case-insensitively. |
| `suggestions` | array, ≤ 100 | See below. |

## Suggestion

| Field | Type | Notes |
| --- | --- | --- |
| `title` | string, 1–300 | **Required.** Imperative, specific, no team prefix. |
| `description` | string, ≤ 10 000 | Defaults to `""`. |
| `serviceKey` | string, ≤ 120 | With `stepKey`, makes it *matched*. Both or neither. |
| `stepKey` | string, ≤ 120 | From `get_service`, verbatim. |
| `team` | string, ≤ 120 | The team **name** from `list_teams`. Required on an unmatched suggestion; ignored on a matched one. |
| `confidence` | number 0–1 | What you actually believe. |
| `sourceExcerpt` | string, ≤ 4 000 | The client's own words. What the reviewer checks. |

## The owner

Every communication filed by this plugin carries an owner: the internal team
member accountable for what comes of it. The payload has no owner field, so it
travels as a participant with `role: "owner"`. The platform does not enforce
this, so the plugin does.

## What the platform does with it

- **Attribution** is derived and verified, in order: `clientId` → `clientName`
  (exact) → participant handles against the client's contact email and phone →
  unresolved.
- **A key that names no live ticket is dropped**, and the suggestion becomes
  unmatched. Silently. This is the most common way a payload goes subtly wrong.
- **A matched suggestion inherits its ticket's team**, overriding whatever you
  sent.
- **Suggestions land in the review queue** as proposals. They become tasks when a
  person accepts them at `/inbound`, and reach ClickUp only when a person pushes
  a project summary.
- **Re-filing the same `externalThreadId`** appends to the record and replaces
  the *pending* suggestions. Accepted and dismissed ones are never touched.
- **A thread belongs to one client.** A filing whose thread id is already
  attributed to a *different* client is **refused before anything is written**:
  `That thread (…) is already filed against <client>.` A resolved record is
  corrected by a person in the queue's client picker. Filing one conversation for
  two clients on purpose means putting the client in the thread id, with the
  trade-off in `read-communication`.

## Response

| Field | Meaning |
| --- | --- |
| `communicationId` | the filed record |
| `clientId` | who it was attributed to, or null |
| `attribution` | `hint` \| `name` \| `contact` \| `unresolved` |
| `threaded` | true when it appended to an existing thread |
| `suggestions` / `matched` | counts, after the platform's own validation |
| `filedToProjectId` | set only when it skipped the queue entirely |
| `queued` | true when it is waiting at `/inbound` |
