# teach/ — a behaviour tree, from scratch, in Godot 4

Two standalone Godot 4.7.2 projects and three exercises. **Neither needs
the game they came out of**: open `starter/` or `solution/` on its own.

| | |
|---|---|
| Start here | [`TUTORIAL.md`](TUTORIAL.md) |
| When something breaks | [`DEBUGGING.md`](DEBUGGING.md) — every entry is a failure that really happened |
| Why it is built this way | [`REPORT.md`](REPORT.md) |
| Licence | [MIT](LICENSE). Everything here is greybox rectangles and code; no third-party asset, nothing to attribute |

```bash
# from the repository root
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_e1_composites.gd 60   # FAIL
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_composites.gd 60   # PASS
```

Both projects are **generated** by `../scripts/build_teach_projects.py` from
one source, so the three checks are byte-identical in each and the only
difference between the projects is the exercise stubs. A learner editing
`starter/` should not run that script: it would overwrite their work.

## What this package has not been shown to do

**No learner has worked these exercises.** No tryout was run and the
tutorial has not been followed from a fresh clone by anyone other than its
author. Assignment 9 allows this and requires the label: every claim in
`REPORT.md` about what a learner will find hard is **predicted**.

What *is* established: the three checks fail on the starter on an assertion
and pass on the solution, with no `SCRIPT ERROR` in either; `TEST-REPORT.md`
has the runs. That is a property of the code, not of the teaching.
