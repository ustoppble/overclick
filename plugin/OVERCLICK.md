# Working through an OverClick board

> The board's MCP server is `overclick` (tools `mcp__overclick__*`); `overclock`
> is the IDE — one letter apart, different systems. Never guess the prefix.

OverClick is the task board where people decide and validate work and agents
execute it. The board stores the contract and the evidence; the actual work
happens in the repository or system named by the card.

## Non-negotiable loop

Every work activity needs a card before execution. This includes plans, specs,
bugs, features, refactors, and deployments.

1. Let the board find the project: pass `repo` to `task_create` (the git
   remote of the repository the work lives in, or the path you work in)
   instead of calling `project_list` first; the answer's `project` says which
   one it chose and how. Always send `repo`; never send `project_id` as a
   fallback to get past a refusal, that is how cards from different
   repositories end up mixed in one board. Send `project_id` only when the
   card really belongs to another project than the repository you work in
   (it wins over `repo`). When the refusal says no project matches, create
   the project with `project_create` passing `repo_url` (the git remote, or a
   `file://` path for a repository without a remote) and retry with the same
   `repo`. A card filed in the wrong project moves with `task_update`
   passing `project_id`; it gets the destination's id and the old id keeps
   resolving.
2. Search before creating a card. For work with more than one card, create or
   select a mission and attach every card to it.
3. A card is born without a harness: `o_que`, `por_que` and
   `como_confirmo` are the whole contract, and they stay required. Write
   `como_confirmo` as a list of `{step, expected}` or as text, one
   `step → expected` per line. Leave out what the board already has: `origem`
   defaults to your token (send `reportado_por` when a person asked), and the
   mission's context reaches the executor through the briefing, so do not
   paste it into the card. The board records which harness ran a card and
   never decides one; that choice belongs to the Overclock app.
4. Call `task_claim` before touching the work. Declare the real CLI, exact
   model, effort and current session identifier: that is what the card records
   as the harness that ran it. The returned briefing is the self-contained
   execution contract.
5. Follow the card's confirmation steps. Register the prescribed branch with
   `branch_register` before editing when the work lives in Git.
6. Commit and push the branch before `task_deliver`. Cite the full commit ID in
   delivery evidence so the remote-check hook can confirm it.
7. Call `task_deliver` with a truthful summary, evidence, branch, the first
   verification command or location, and the measured usage. With this plugin
   on Claude Code, omit `usage`: its `task_deliver` hook measures this session's
   transcript from the claim and fills it in. Elsewhere, run the usage recipe
   from the claim briefing and send what it prints. Usage you send always wins.
8. Stop at `feito`. Only a human marks the work `validado`.

Never silently replace a requested execution mechanism. If the card cannot be
finished, call `task_release` with the real reason. For a dead executor or an
exhausted model context, create a continuation with `supersedes` and
`inherit: true`; this closes the old attempt while retaining its measured cost.
Use `task_heartbeat` during long runs. A card whose reason to exist went away is
discarded with `task_update {status: "descartado", comment: <reason>}` (manage
token); if another executor still holds a live claim on it, the refusal says to
release that claim first.

## Mission orchestration telemetry

A mission's planning and dispatch work is measured separately from card
execution. It belongs to one `mission_attempt`, not to a synthetic card. If you
are the mission orchestrator, follow this cycle:

1. At mission start, call `mission_attempt_start` with the `mission_id`, an
   optional primary `project_id`, the effective CLI/model/session, and the
   transcript reference. Save the returned `attempt_id`, sequence `0`, and the
   server start time; this starts the measurement window.
2. After every dispatch round—including a round that created no card—call
   `mission_report_usage` with `checkpoint: "rodada"`. Send a cumulative
   snapshot from the attempt start, never a delta. Increase `sequence` for
   each new snapshot; retrying the same payload and sequence is safe.
3. When the mission closes, send one final report with
   `checkpoint: "final"` and `result: "success"` or `"abandoned"`. The final
   snapshot is required for successful orchestration to enter trusted totals;
   an abandoned attempt remains auditable but stays out of those totals.
4. Report usage per model with `segments`, plus active `duration_ms`, `turns`,
   and `estimated`:

   ```json
   {
     "mission_id": "<mission>",
     "attempt_id": "<attempt>",
     "sequence": 2,
     "checkpoint": "rodada",
     "usage": {
       "segments": [
         {"model": "gpt-5.6-sol", "input": 70000, "output": 8000, "cache_read": 15000, "cache_write": 0}
       ],
       "duration_ms": 370000,
       "turns": 5,
       "estimated": false
     }
   }
   ```

   If the CLI does not expose exact counters, never send zero to mean “I do
   not know”. Use an honest estimate with `estimated: true`; if no honest
   estimate exists, leave usage unreported so the board can show `not reported`.
   `unpriced` means a segment has no price, while `estimated` qualifies an
   approximation; neither state is silently converted to `$0`.

If the orchestrator's session also executes a card, declare the shared session
and keep the scopes distinct. The board marks overlapping usage as `suspect`
instead of counting the same session twice. Card deliveries report only that
card's execution; planning and dispatch tokens belong to the mission attempt.
A mission attempt has no card branch, PR, reviewer, or `task_deliver` of its
own. Only the human validates the resulting card work and mission outcome.

## Card contract

A card states what changes from the user's point of view, why that matters, and
binary confirmation steps with expected outcomes. Include its origin. A vague
card is not ready to execute.

Do not create a duplicate when `task_search` finds the same work. Do not hide a
failed check in delivery evidence. A merge is not human validation.

## Runtime routing

The board does not route models. Which CLI, model and effort run a piece of
work is decided outside it (in Overclock, the per-task Harness table,
`overclock_list kind: harness`); the board records what actually ran, from the
claim, and what it cost, from the delivery. Do not embed private model menus,
people's names, internal instance addresses, or organization-specific policies
in this package.

## Commands

- `/overclick:board` shows open work and claims owned by the current token.
- `/overclick:claim <id>` claims one card and returns its briefing.
- `/overclick:card <id>` opens the self-contained card.
- `/overclick:deliver` verifies, pushes, measures usage, and delivers the
  current card.
- `/overclick:release <tag>` stamps the current card with an exact release tag.

## Updating the plugin

Re-run `install.sh`. It keeps its own persistent checkout of this package and
fetches the latest version from there before reinstalling; there is no
separate update command.

## Hook defaults

`SessionStart`, the post-delivery remote check, and local claim-marker updates
are enabled by default on clients with hook support. The stop guard and the
claim guard are installed but default to off. Enable the blocking guards in the
private OverClick config written by the installer:

```text
enforce_stop=1
enforce_claim=1
```

The stop guard blocks exit while this token owns an executing card. The claim
guard lets reads and investigation pass, but requires
an active claim before any mutation. A successful
`task_claim` writes the card ID and claim time to `.overclick/claim.json` for a
fast local check; `task_deliver` and `task_release` remove it. When that marker is
missing, a pending mutation checks the board before it blocks with
`claima um card no board antes: task_claim {id}`. Neither opt-in changes the card
contract or grants permission to deploy.

### What the claim guard actually covers

Until 0.2.6 the guard was matched on the tool names `Edit|Write|Bash` and
decided from that name. On Windows the shell tool is called `PowerShell`, so it
matched nothing: `mkdir`, `git commit` and `[System.IO.File]::WriteAllText`
all ran with the guard turned on and no claim behind them (issue #72). Since
0.2.7 the guard is matched on **every** tool and fails closed:

- **Editor tools** (`Edit`, `Write`, `NotebookEdit`, and equivalents) require a
  claim, decided on the tool name — exact, nothing to interpret.
- **Any tool carrying a shell command** — `Bash`, `PowerShell`, `pwsh`, a shell
  exposed by an MCP server, a name that does not exist yet — requires a claim
  unless the command is *provably read-only*: every segment starts with a verb
  on the read allowlist (`ls`, `cat`, `grep`, `git status|log|diff|show`,
  `Get-*`, `Test-Path`, `Select-String`, `dir`, `type`, …), with no redirection
  to a file, no command substitution, and no .NET call. Anything else — an
  unknown verb, an unknown dialect, a command the guard cannot even read — is
  treated as a mutation. This is why `[System.IO.File]::WriteAllText`, which no
  write-shaped regex would recognise, is blocked: it is not on the read
  allowlist.
- **Any tool carrying a file body** (a `content`/`path` pair, a patch, a diff)
  requires a claim, whatever it is called.
- **Board tools** (`task_*`, `mission_*`, `project_*`, …) always pass: claiming
  a card is how the guard is meant to be satisfied.

The known limit: a tool with no shell command and no file body — an arbitrary
MCP call that mutates something through its own API — is not gated. Gating it
would mean blocking every MCP read in the session, including the board itself.
The guard covers the working tree, not every side effect a tool can have.

The cost of matching every tool is one short-lived `node` process per tool call
while `enforce_claim=1`. With the flag off — how the plugin ships — the guard
exits on the config read without inspecting anything. That trade was taken
deliberately: a matcher that lists shell names by hand cannot fail closed,
because the hole it left was a shell name nobody had listed.

Codex does not have a supported client-side equivalent for the claim guard, so
the installer does not add this rule to Codex. Its coverage remains server-side:
claim leases expire when abandoned, and the delivery verification introduced by
OCL-23 rejects unverifiable delivery evidence. This limitation is why the guard
must not be described as universal enforcement.

Antigravity (`agy`) runs every hook through `hooks/antigravity.sh`, which
translates its dialect into the shared scripts. Three behaviours differ there:
the board snapshot rides on `PreInvocation` gated to the first model call,
because Antigravity has no `SessionStart`; the post-delivery remote check runs
*before* `task_deliver` and answers `ask` instead of reporting afterwards,
because Antigravity's `PostToolUse` carries no tool response and therefore has
no way to tell the model anything; and the claim marker is written from the call
arguments, for the same reason. Antigravity also leaves `workspacePaths` empty
in print mode, so the repository is recovered from the path the call itself
mentions — set `OVERCLICK_WORKSPACE` to pin it when a session edits nothing
under the repository root.

The motivating incident happened on 2026-08-19: a Kimi worker executed OCL-37
without claiming it, leaving the card `aberto` while real work was already in
progress and therefore invisible to the board.

## Dispatching

Listing to scan the queue is the default: `task_list` rows carry only the
operational minimum (short_id, title, type, status, priority, cost). A card
carries no planned harness to dispatch by: whoever dispatches picks the
executor outside the board, and the executor receives the full contract when
it claims the card. Other groups exist for less common needs:
`include: ["ids"]` for uuids, `["refs"]` for mission_id/project_id/
branch/claimed_by, `["delivery"]` for commit/delivery flags/revisado/
devolve_para, or `["all"]` for every group at once. Same `include` semantics
apply to `task_search`.

When another executor receives a card, send only:

```text
Execute card <ID> on the OverClick board.
```

The claim briefing already carries the contract, mission context, branch
convention, and usage recipe. Put any newly discovered run-wide rule
on the card or mission before dispatching instead of duplicating it in the
prompt.

## Shared markdown is a live document

When changing one section or list line of a project context or mission
objective, call `project_update`/`mission_update` with `context_ops` (or
`objective_ops`); never resend the whole blob for a one-line change. The board
applies granular operations to the current value, preserving concurrent edits.
Send `context`/`objective` only for an intentional full rewrite, optionally
guarded with `expected_len` or `expected_hash`.

## Protected main

When the project repository protects its default branch, deliver on the card
branch and open a pull request; send `pull_request_url` in `task_deliver`. The
orchestrator (with the owner's approval) merges — never push to the protected
branch directly.
