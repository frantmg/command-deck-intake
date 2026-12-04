---
name: pick-client
description: Establish which client something belongs to by picking its ClickUp folder, and turn that folder into a verified client id. Use whenever a client has to be identified - before filing a ticket, before filing a communication whose client could not be derived, or when the user names a practice and you need the real record behind it.
---

# Picking the client

**A client is its ClickUp folder.** That is the identity the whole integration
turns on: the push resolves lists through it, attribution reads it, and the
client's name is ClickUp's, never ours.

So there is exactly one way to name a client here — pick a folder. There is no
free-text client anywhere in the app, and there must not be one here. An automated
caller is the one most likely to create junk clients from typed text, at speed.

## The procedure

```
list_clickup_folders               -> every folder in the clients space
list_clickup_folders(query: "…")   -> narrow it when a name was already given
```

- **A name was given.** Query the folders and **confirm the match** rather than
  assuming it. "Sample Clinic" may be "Sample Clinic & Wellness Institute", and
  there may be two folders that both look right.
- **Several match.** Show them and ask. Never take the first.
- **Exactly one matches, unambiguously.** Say which one you are using; you do
  not need a round trip for an exact hit.
- **Nothing matches.** That practice is not a client yet. Say so, and say the
  fix: **the folder is added in ClickUp first.** Do not create anything, and do
  not fall back to the typed name.
- **No name was given.** List the folders and ask.

A folder with no client record behind it reads exactly like one that has one.
That is deliberate — whether we hold a row is our business, not the user's.

## Turning a folder into a client id

**Look it up first, with a read:**

```
list_clients                         -> the client records already held, each with its ClickUp folder
```

If a record is tied to the chosen folder, use its `clientId` and stop there. Most
clients are already held, so this is the usual path, and it changes nothing, so the
user is not asked to approve anything.

**If no record is tied to that folder**, what happens depends on the workflow:

- **Reporting on a client (`client-report`): stop.** There is nothing in Command
  Deck to report on yet, so say so. Never create a record to report on.
- **Logging a communication or a ticket (`comms`, `ticket`): stop.** Logging writes
  the communication and nothing else, so never create a client here. Say the folder
  exists in ClickUp but the client is not set up in Command Deck yet, that someone
  needs to set it up in the app, and that it can be filed once they have.
- **Building a project from a signed SOW (`sow`)**, create one:

```
create_client({ clickupFolderId })   -> { clientId, name, created }
```

This is a write, so the user may be asked to approve it. That happens once per
client: the first time its folder is used for an SOW. The same folder twice still updates one
record rather than making a second. It **cannot set a name**: the folder's name in
ClickUp is authoritative, always. It can record the details ClickUp does not know
(track, EHR, contacts) if you happen to have them, but never invent those to fill
the call. Neither call touches ClickUp.

Pass the `clientId` you got. That is a verified attribution rather than a hint,
which is the whole point of having asked.

## Do not work around it

If the user insists on a client with no folder, the answer is still no — say
what is missing and where it is fixed. Creating a client from a name is the
exact failure this rule exists to prevent, and it is not improved by being
asked for politely.
