# Report

## Chat summary

Lead with the verdict in one or two sentences, then:

1. **Fix now**, **Fix soon**, **Worth knowing**: one line each with what, why it matters, and new / still open / worse. Omit an empty heading's list but say there is nothing in it.
2. **Open risks:** each ID with its state; one line for all the unchanged ones. Then the outstanding issues that are now fixed.
3. **Pull requests** (when `updates` is in scope): by urgency, each with its reason, then the merge commands in one code block, in the order to run them.
4. **Areas:** one health line per area reviewed.
5. **Not checked:** what and why.
6. Resolved since last time, number ignored, and the commit.

Plain words; name the thing a person would recognise before its resource or entity ID.

## Report file (private repository only)

Path: `docs/reviews/YYYY-MM-DD.md`; add `-<area>` for a single area.

```markdown
# Homelab review, D Mon YYYY

!!! abstract "What this page covers"
Scope, verdict and the number of findings by severity. A dated snapshot, not current state.

## Fix now

| Finding | Area | Status | Evidence | Suggested fix |
| ------- | ---- | ------ | -------- | ------------- |

## Fix soon

## Worth knowing

## Open risks

| ID  | Risk | State | Evidence |
| --- | ---- | ----- | -------- |

## Outstanding issues

| Issue | State | Evidence |
| ----- | ----- | -------- |

## Pull requests

| PR  | What it changes | Urgency | Why merge or not | Check afterwards |
| --- | --------------- | ------- | ---------------- | ---------------- |

## Area health

## Not checked

## Resolved since the last review

## Proposed risk register and docs updates

## Proposed ignore entries

---

**Last verified:** D Mon YYYY, how it was checked.
**Source of truth:** the live systems and commands used.
**Related:** [Risk register](../security/risk-register.md)
```

Never include secret values or document contents. Follow `docs/operations/docs-site.md`, except that a review is a dated snapshot, so counts and history are fine. Its rule to record problems in the risk register is met by the proposed entries; the owner decides what goes in.

## Ignore list

`docs/reviews/ignore.md`:

```markdown
| ID  | Area | What to ignore | Why | Added | Review by |
| --- | ---- | -------------- | --- | ----- | --------- |
```

Match narrowly (a named device or alert, not a whole area).

## First run

Create `docs/reviews/index.md` (what these reports are, with a link to each) and `docs/reviews/ignore.md` with the empty table. Add a `Reviews:` section to `nav:` in `mkdocs.yml`. On the first run, offer likely ignore entries (devices that are normally off) for the user to approve.

## Commit

Do not disturb the private checkout, which may be on another branch with work in progress. Use a temporary worktree:

```sh
docs="$repo/../f9-homelab-docs"
git -C "$docs" fetch origin
git -C "$docs" worktree add --detach <temporary-dir> origin/main
```

Add the report, link it from `docs/reviews/index.md` and `nav:`, and run the strict build from `docs-site.md` if Docker is available (otherwise check the workflow after pushing). Commit as `docs(reviews): homelab review YYYY-MM-DD`, push with `git push origin HEAD:main`, then remove the worktree.
