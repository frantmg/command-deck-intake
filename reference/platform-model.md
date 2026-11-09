# How Command Deck is put together

Enough of the platform's model to file into it without breaking anything.

## The nouns, and why they are distinct

| | what it is |
| --- | --- |
| **Communication** | something a client said — a call, a text, an email thread. Belongs to a client |
| **Suggested task** | a proposal. Not work, not in ClickUp |
| **Task** | work someone will do. Every one is a commitment |
| **Inbound item** | something that arrived unasked and still needs a decision |

`comms` and `ticket` write a communication and its suggested tasks, never a
task. `sow` writes a draft project and staged tasks, because a signed SOW is
already the confirmation the queue exists to get. Nothing any of them can call
reaches ClickUp.

## A client is its ClickUp folder

The ClickUp folder is the client's identity, and the client's **name is
ClickUp's, never ours**. There is exactly one way to make a client: pick its
folder. There is no free-text client anywhere, and a practice with no folder is
not a client yet.

An automated caller is the one most likely to create junk clients from typed
text, so this plugin supplies attribution *hints* and lets the platform verify
them.

## Nothing unverified becomes work

Model output stays a suggestion until a person accepts it.

Accepting a **matched** suggestion also brings in the catalog scaffolding: the
service enters the project's scope, and tickets the call never mentioned are
marked skipped. That is why one suggestion per real ask is right, and one
suggestion per ticket in a service is wrong.

## Nothing reaches ClickUp from outside the app

Tasks accepted from a communication are **staged**. They reach ClickUp when a
person opens the project summary and pushes. That review is the point: a push is
one batch somebody looked at, not a stream of things that already happened.

## Team is on the ticket, and it is where work goes

One ticket becomes one ClickUp task, and its **team** decides which list inside
the client's ClickUp folder that task is created in. A service is a bundle and
its tickets can belong to different teams.

For a *matched* suggestion, the ticket's team overrides whatever was sent.

**Team is not category.** A category is the scope screen's presentation grouping
and sits on the service. Nothing routes off it.

## Keys are immutable

Brief answers and tasks reference catalog entries by key, so keys never move:
renaming a service changes its label only. Which is why a key must be copied from
`get_service`, never composed.

## The queue has two exits

An inbound item exists while a decision is outstanding. The two exits are: place
it on a project, or dismiss it. Taking a task back off a project returns it to
the queue.

A communication can be filed against a project with **no** tasks accepted at all:
a call that produced no work still belongs somewhere.

## Patient and client data

Neither the transcript nor the summary may reach analytics, error payloads or
logs.
