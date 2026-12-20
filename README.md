# warrant-gate

A local check of five C functions used by Errand and Notary. The manual
command is strict. Each consumer also reports its own result at the end
of `make check`. Use `make check-required` before submitting a local change
to enforce the affected checks. All three paths use working files and
local compiler binaries. Only change selection reads Git. There are no
hooks to install and no cached verdicts.

## Run it

Use the pinned Warrant host (TinyCC on arm64 Darwin) with four sibling
directories named `warrant-gate`, `warrant-lang`, `errand-lang` and
`notary-lang`. Run these commands from `warrant-gate`.

```text
make build
build/warrant-gate list
build/warrant-gate explain nl_carry
build/warrant-gate check --all
```

`make verify` builds and runs the joint check. Use `check errand` for
the five Errand functions or `check notary` for the four generated
Notary functions. A single-consumer check gives no result about the
other compiler. `make check` also runs the tests and format checks.

A complete verification exits zero and ends in `PASS 5 functions` or
`PASS 4 functions`. An earlier `MATCH`, `PROVED` or `CHECKED` line only
describes that step. Treat every nonzero exit as a failed check.
Ordinary blocks exit 1 and invalid usage exits 2. Interrupts and host
runtime failures can have other exit codes.

## Advisory checks in Errand and Notary

`make build` here builds both `build/warrant-gate` and
`build/warrant-advisory`. Use trusted siblings with the names below.
After all ordinary checks succeed, each consumer's `make check` runs the
launcher from its own root. The launcher checks the directory name and
runs the strict command from the adjacent `warrant-gate` directory.

| Consumer | Strict command to diagnose a warning | Successful advisory |
|---|---|---|
| Errand | `build/warrant-gate check errand` | `PASS 5 functions` |
| Notary | `build/warrant-gate check notary` | `PASS 4 functions` |

Only a zero exit and the expected final summary give a pass. For
`FAILED or INCONCLUSIVE`, run the command above and read the first
`BLOCK` or host diagnostic. Rebuild a changed compiler and check the pins.
A signal, a 120-second launcher timeout or more than 16 KiB on either
stream also prevents a pass. For `UNAVAILABLE`, check the layout, executables
and build steps below. A symlink in place of the gate directory could
select a different checkout, so the launcher skips it.

Both warnings leave a successful consumer check successful. Ordinary
failures still stop the recipe before the advisory. `make build` in the
consumers has no Warrant dependency.

## Required checks for pending changes

Run `make check-required` in the consumer you are changing. It first runs
that consumer's full `make check`, including its advisory. An ordinary
failure stops there. After success, the recipe runs the current
[Errand source](required.lang) with a mandatory exit status. A warning or
even a successful advisory cannot discharge this separate check.

The same target in `warrant-gate` runs just the selection and enforcement
step. Use it to diagnose a failure or check a change to the gate itself.
All required targets run the Errand checkout's `build/langc`, which the
gate checks for freshness on affected selections. The gate's `LANGC`
build override has no effect on this step. Both entry points inspect **all
four sibling checkouts**. If both consumers need their ordinary suites, run
the target in each one. Keep the siblings and the pinned host ready as
described below. Rebuild changed compilers with `make build` in their own
roots first.

The [selector](selection.lang) compares each Git working tree and index
with its own current `HEAD`. It includes staged and unstaged changes and
nonignored untracked files. It reads NUL-delimited names with rename
detection off, so a move includes the old path and the new one. It does
not compare committed branches or watch ignored build artifacts for
changes. The following rules combine across roots. A joint selection
checks both emitters byte for byte before proving the shared functions.

| Pending change | Required selection |
|---|---|
| Either `src/c99.c` or a shared IR fixture from the registry | Errand and Notary |
| Errand `src/run/cmd_proc.c` or gate `laws/deadline.lang` | Errand |
| Other consumer files under `src/`, `domain/`, `gen/`, `vendor/`, or the root `Makefile` or `PIN` | Both for Errand, which hosts the gate. Notary for Notary |
| Notary `docs/openapi.yaml`, `llms.txt` or `.well-known/ai-donate.json` (embedded assets) | Notary |
| Other gate or Warrant changes except the root `README.md`, including proof inputs, profiles and tools | Errand and Notary |
| Other changes such as an edit to a consumer guide | Unaffected |

`UNAFFECTED working tree` exits zero without a proof. For affected inputs,
`REQUIRED` names the producers. Only the strict check and a stable second
inspection can produce the final `VERIFIED working tree` line. Look for
that line and a zero exit. The regular strict CLI and the advisory retain
their own output and exit contracts. Run the strict CLI for an unconditional
check, including after a commit.

The required path fails on a missing or linked sibling, invalid Git root,
hidden index entries, conflicts, mixed staged and unstaged versions of
one path, and incomplete or ambiguous discovery. A staged or unstaged
deletion must leave the path absent on both inspections. An ignored
replacement, a directory, a dangling symlink or a symlinked parent
directory there also blocks the check. Resolve partial staging before
retrying. Git runs without inherited repository or index overrides.

For an affected selection the gate queries `make -q -f Makefile build/langc`
for each selected producer and the Errand host. It repeats the query
before reporting success. Errand's process runner hosts Notary checks too.
Its deadline helper is a proof input for Errand only. A Notary-only check
still needs a fresh Errand host. Warrant uses its pinned executable and
build inputs. A stale build, missing required tool, failed proof, timeout
or inconclusive result blocks success.

**The proof covers working files only.** It cannot certify a different Git
index or a later commit. The gate compares the heads, visible index paths,
status records, changed input hashes and Errand host before and after
the run. The strict check also rechecks direct inputs and pins. This
assumes stable trusted checkouts, ordinary Git tracking and accurate
Make prerequisites and timestamps. It gives no atomic snapshot.

## Dependencies

Use built, trusted local checkouts. The gate tests use Errand `2d780b6`
and Notary `79c8a68` with the accompanying Makefile changes for build
freshness, plus Warrant `8585b7c`. Run `make build` in both consumers
when adopting those changes. The gate expects each selected language's
`build/langc`. Build the gate with Errand even for Notary-only checks.
Keep the same TinyCC on `PATH` that Warrant pins.

Both consumer Makefiles record the compiler header names in the ignored
file `build/langc.headers`. Errand also records BearSSL source and header
names in `build/bearssl-run/libbearssl.a.inputs`. Missing or changed lists
force a rebuild, even if a header disappeared or a new file has an old
timestamp. Editing the Makefile also invalidates generated domain C, the
linked SQLite objects (`build/probe/sqlite3.o`), Errand's linked BearSSL
build and Notary's embedded assets. These lists record names only. The
checks rely on correct timestamps for edits to existing files and a
consistent toolchain, flags and environment. After changing any of those
assumptions, use a fresh build directory.

On a fresh checkout, follow the language projects' own build instructions.
Prepare Warrant with `make build`, `make check-profile` and `make check-pins`
in its root. Warrant's kernel lock includes the checker executable.
[The registry](registry.lang) pins that lock, the build input manifest,
the profile, two expected goals and [the deadline statement](laws/deadline.lang).
A pin change needs a review of the new statement or toolchain. The gate
never learns a replacement pin from a candidate proof.

## Coverage

| Function | Producer | Input | Obligation |
|---|---|---|---|
| `nl_eq` | Errand and Notary | `test/ir/natops.lang` | Unsigned equality gives 0 or 1 |
| `nl_le` | Errand and Notary | `examples/entries.lang` | Unsigned order includes equality |
| `nl_carry` | Errand and Notary | `test/ir/natops.lang` | Flag the carry from unsigned addition |
| `nl_div` | Errand and Notary | `test/ir/natops.lang` | Return 0 at divisor 0 and the quotient otherwise |
| `add_deadline_ns` | Errand | `src/run/cmd_proc.c` | Clamp a sum that overflows to `UINT64_MAX` |

All arguments are unsigned 64-bit words. [The extractor](extract.lang)
accepts a deliberately narrow three-line definition with a known signature
and a single return expression. A shape change can require extractor review.
It preserves the selected C for the proof. No candidate C is executed.

1. [The driver](verify.lang) invokes each selected compiler on both
   first-order IR fixtures in kit mode. It checks that each emitted function
   matches a unique literal in that checkout's `src/c99.c`. It repeats the
   comparison after preprocessing the writer and both C outputs with the
   pinned TinyCC. Each preprocessed unit must declare `uint64_t` as
   `unsigned long long`, matching the pinned Warrant profile. The joint
   check requires both producers to agree byte for byte.
2. It writes the extracted definitions under Warrant's canonical relative
   names in a private temporary directory. `helperLaw` checks the three
   flags together. `divideLaw` checks the emitted division together with
   a guarded reference. Each proof is made afresh and replayed offline.
   The goal, theorem, assumptions and dependency identities must agree.
3. For Errand the driver extracts the deadline function and checks it
   against its preprocessed definition, including the maximum word expansion.
   It generates fresh `c-terms` and checks them alone and with the pinned
   law appended. The expected count goes from 86 to 87. This produces a
   `CHECKED` result. Warrant has no native replay record for this custom law.
4. The driver rechecks the direct input hashes and Warrant pins before
   reporting success. Each command has a 30-second timeout and bounded
   output. Errand sweeps temporary proof records on exit.

## What a pass covers

A pass concerns those isolated source expressions under Warrant's
sequential C11 profile. It does not prove the enclosing C99 programs,
the choice of helper at every call site, correct execution of a compiled
binary, process scheduling, or the rest of either compiler. The check
assumes trusted executables and stable local checkouts. Comparing direct
inputs at the start and end detects ordinary drift, but gives no atomic
snapshot. Rebuild a changed compiler before running the check. Keep the
regular language test suites.

## Tests and maintenance

- [tests.lang](tests.lang) checks guest `Path` definitions with Errand.
  Errand's JSON `counts.laws` counts `law def`, which guest programs
  cannot use. Check `ok` and complete typing, including the path endpoints.
- [mutations.lang](mutations.lang) checks six altered implementations
  across the five functions and replays two old records against changed
  source. A carry tie exhausts the pinned proof budget. The test separately
  checks the counterexample at (0, 0), where the result changes from 0 to 1.
  An open obligation alone is not a counterexample.
- [cli-tests.lang](cli-tests.lang) runs the built executable against
  temporary sibling files. It requires a specific block for a stale writer,
  changed law, duplicate, missing or disabled deadline, conflicting
  `uint64_t` declaration, changed macro and wrapping deadline. The restored
  files must pass.
- [advisory-tests.lang](advisory-tests.lang) checks the launcher and both
  consumer recipes. It removes build prerequisites from temporary copies
  of the Makefiles, substitutes ordinary tools and checks the exit status
  and output for consumer failure, unavailable tools, a malformed IR
  input and a restored input. The real compilers and strict gate run
  against the private fixtures.
- [required-tests.lang](required-tests.lang) checks the selection and
  result laws. [The integration suite](required-fixtures.lang) uses
  temporary local clones, fresh consumer builds and the pinned Warrant
  files. It exercises build-freshness rules, deletion-absence checks and
  both consumer recipes with isolated prerequisites. It needs Git, the
  host toolchain, the current `check-required` recipes and the
  build-freshness Makefile rules in both working checkouts.
