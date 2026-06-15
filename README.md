# InfraFlow

> A Ruby toolkit for defining, orchestrating, and running infrastructure workflows as code.

[![CI](https://github.com/ian193/infraflow/actions/workflows/main.yml/badge.svg)](https://github.com/ian193/infraflow/actions/workflows/main.yml)
[![Ruby](https://img.shields.io/badge/ruby-%3E%3D%203.2-CC342D.svg)](https://www.ruby-lang.org)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE.txt)

InfraFlow is an infrastructure automation framework that lets you describe
operational workflows — builds, releases, provisioning steps, maintenance jobs —
as ordinary Ruby code, then execute them through a single, predictable CLI.

> **Project status: pre-release foundation.** InfraFlow is being built
> deliberately, one well-reasoned layer at a time. The public DSL shown in this
> document describes the *intended* design and is **not yet implemented**. See
> [Current status](#current-status) and the [Roadmap](#roadmap) for what exists
> today.

---

## Table of contents

- [Overview](#overview)
- [Motivation](#motivation)
- [Why InfraFlow exists](#why-infraflow-exists)
- [Core philosophy](#core-philosophy)
- [Design goals](#design-goals)
- [Non-goals](#non-goals)
- [Current status](#current-status)
- [Roadmap](#roadmap)
- [Example future usage](#example-future-usage)
- [Architecture preview](#architecture-preview)
- [Development approach](#development-approach)
- [Testing strategy](#testing-strategy)
- [Future plugin architecture](#future-plugin-architecture)
- [Future DSL vision](#future-dsl-vision)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

InfraFlow combines three ideas that the Ruby ecosystem already loves
individually:

- **The task model of Rake** — named units of work connected by dependencies.
- **The remote-operations ergonomics of Capistrano** — running real commands as
  part of a deployment or maintenance flow.
- **The dependency resolution of Make** — do only what is needed, in the right
  order, once.

The goal is a single tool where a workflow is *defined declaratively* (what
should happen and in what order) but *implemented imperatively* (the body of a
task is plain Ruby). You get the readability of a build file and the full power
of a programming language when you need it.

## Motivation

Most infrastructure automation today is split across mismatched tools:

- Shell scripts that are quick to write but hard to compose, test, or reason
  about as they grow.
- YAML pipelines that are declarative but become unreadable the moment real
  logic, conditionals, or loops are required.
- Heavyweight orchestration platforms that solve large-scale problems but are
  disproportionate for a single project or a small team.

Ruby developers in particular already think in terms of Rake tasks and
Capistrano recipes, yet there is no focused, modern, well-architected tool that
treats *infrastructure workflows* as a first-class domain. InfraFlow aims to be
that tool: small enough to adopt in an afternoon, principled enough to grow with
a system for years.

## Why InfraFlow exists

InfraFlow exists to answer one question well:

> *How do I describe a multi-step infrastructure workflow, with dependencies,
> in a way that is readable, testable, reproducible, and written in a real
> programming language?*

It is **not** trying to replace Terraform, Kubernetes, or your CI provider. It
sits one level above raw shell commands and one level below full orchestration
platforms — the layer where "run these steps, in this order, on this machine"
lives today as a pile of brittle scripts.

## Core philosophy

1. **Workflows are code.** A workflow should be versioned, reviewed, and tested
   like any other source file.
2. **Explicit over implicit.** Dependencies, side effects, and execution order
   are stated plainly, never inferred by magic.
3. **Small, composable objects.** Every responsibility lives in a single,
   testable object with a clear boundary. Nothing is a god-object.
4. **The DSL is a thin layer.** The domain model must be fully usable and
   testable *without* the DSL. The DSL is sugar on top of a solid core, never a
   substitute for it.
5. **Boring on purpose.** Predictable behaviour beats clever behaviour. A tool
   that runs commands against real infrastructure must never surprise its user.

## Design goals

- **Readable definitions.** A new engineer should understand a workflow file at
  a glance.
- **Deterministic execution.** The same inputs produce the same execution plan
  every time.
- **Separation of definition and execution.** Parsing *what* to run is fully
  decoupled from *how* and *when* it runs.
- **Testability at every layer.** Each component can be unit-tested in isolation
  with no real side effects.
- **Extensibility without forks.** New behaviour arrives through documented
  extension points, not by monkey-patching internals.
- **A first-class CLI.** Clear commands, helpful errors, sensible exit codes.

## Non-goals

InfraFlow deliberately does **not** aim to be:

- A configuration-management system (Chef/Puppet/Ansible).
- An infrastructure provisioning/state tool (Terraform/Pulumi).
- A container or cluster runtime (Docker/Kubernetes).
- A CI/CD platform.
- A general-purpose distributed job scheduler.

InfraFlow may *invoke* any of those tools from within a task, but it does not
reimplement them. Keeping the scope narrow is a feature, not a limitation.

## Current status

InfraFlow is in the **foundation phase**. The current focus is architecture,
documentation, and a clean core domain structure — not feature breadth.

| Capability                         | Status         |
| ---------------------------------- | -------------- |
| Gem scaffold (RSpec, RuboCop, CI)  | ✅ Done        |
| Project vision & roadmap           | ✅ Done        |
| Architecture documentation         | ✅ Done        |
| Core domain skeleton               | 🚧 In progress |
| Task definition & registry         | ⏳ Planned     |
| Dependency resolution              | ⏳ Planned     |
| Command execution                  | ⏳ Planned     |
| `Infrafile` DSL loader             | ⏳ Planned     |
| CLI front-end                      | ⏳ Planned     |
| Plugin system                      | 🔮 Future      |

> The code currently defines **structure and contracts**, not behaviour. This is
> intentional — see [Development approach](#development-approach).

## Roadmap

The roadmap is organised into milestones rather than dates. Each milestone is a
coherent, releasable increment.

**Milestone 0 — Foundation _(current)_**
- Documented vision, roadmap, and architecture.
- Core domain objects defined with clear responsibilities and contracts.

**Milestone 1 — Domain behaviour**
- `Task` value semantics and validation.
- `TaskRegistry` registration and lookup.
- Dependency graph resolution with cycle detection in `TaskRunner`.

**Milestone 2 — Execution**
- `CommandExecutor` running real shell commands with captured output and status.
- Structured, level-aware `Logger`.

**Milestone 3 — Definition**
- `InfrafileLoader` evaluating an `Infrafile` into a populated `TaskRegistry`.
- A minimal but ergonomic DSL (`task`, `run`, `depends_on`).

**Milestone 4 — CLI**
- `infraflow <task>` entry point, task listing, dry runs, helpful errors.

**Milestone 5 — Extensibility**
- A documented plugin API and lifecycle hooks.

## Example future usage

> ⚠️ **Illustrative only.** This API is the design target for Milestones 3–4 and
> does not run today.

Define a workflow in an `Infrafile`:

```ruby
task "build" do
  run "docker build -t myapp ."
end

task "deploy", depends_on: ["build"] do
  run "docker compose up -d"
end
```

Then run it:

```bash
infraflow deploy
```

InfraFlow resolves `deploy`'s dependencies, runs `build` first, and executes
each task's commands in order:

```text
→ build
  $ docker build -t myapp .
→ deploy
  $ docker compose up -d
✓ deploy completed in 4.2s
```

## Architecture preview

InfraFlow is layered so that each concern can evolve independently. A full
treatment lives in [`docs/architecture.md`](docs/architecture.md); the shape is:

```text
        ┌─────────────────────────────────────────────┐
        │                    CLI                       │  user-facing
        └───────────────────────┬─────────────────────┘
                                 │
        ┌───────────────────────▼─────────────────────┐
        │   InfrafileLoader  ──▶  TaskRegistry         │  definition
        └───────────────────────┬─────────────────────┘
                                 │
        ┌───────────────────────▼─────────────────────┐
        │   TaskRunner  ──▶  CommandExecutor           │  execution
        └───────────────────────┬─────────────────────┘
                                 │
        ┌───────────────────────▼─────────────────────┐
        │                  Logger                      │  cross-cutting
        └─────────────────────────────────────────────┘
```

- **`Task`** — an immutable description of a unit of work.
- **`TaskRegistry`** — the catalogue of all known tasks.
- **`InfrafileLoader`** — turns an `Infrafile` into registered tasks.
- **`TaskRunner`** — resolves dependencies and orchestrates execution.
- **`CommandExecutor`** — the single place that touches the outside world.
- **`Logger`** — structured output, shared across layers.

## Development approach

InfraFlow is built **architecture-first**. Each commit is a deliberate, reviewed
step:

1. Decide and document the design before writing behaviour.
2. Introduce objects as contracts (clear responsibilities, documented
   collaborators) before filling in logic.
3. Add behaviour behind tests, one responsibility at a time.

This favours long-term maintainability over short-term feature velocity. The
payoff is a codebase that newcomers can read top-to-bottom and trust.

```bash
bin/setup          # install dependencies
bundle exec rake   # run the default task (specs + RuboCop)
bin/console        # interactive prompt with InfraFlow loaded
```

## Testing strategy

- **Unit tests** cover each domain object in isolation. Because the core is
  decoupled from I/O, the vast majority of tests run with no real side effects.
- **`CommandExecutor` is the seam.** All interaction with the outside world goes
  through one object, so it can be stubbed/faked in tests and exercised
  carefully in a small number of integration tests.
- **Contract tests** ensure collaborators honour the interfaces they depend on.
- **RuboCop** enforces a consistent style; **CI** runs the full suite on every
  push and pull request.

The architectural guideline is simple: *if something is hard to test, the design
is wrong, not the test.*

## Future plugin architecture

Once the core is stable, InfraFlow will expose a small, documented extension
surface so capabilities can be added **without modifying the core**:

- **Custom command executors** — e.g. run commands over SSH, in a container, or
  against a remote host, by providing an object that satisfies the
  `CommandExecutor` contract.
- **Lifecycle hooks** — `before`/`after`/`around` task callbacks for logging,
  metrics, notifications, or guards.
- **DSL extensions** — additional verbs beyond `run` (e.g. `upload`, `template`)
  contributed by plugins.

Plugins will depend only on published contracts, never on internal
implementation details. This keeps the core free to evolve.

## Future DSL vision

The DSL is intended to feel inevitable to a Ruby developer — close to Rake, but
focused on workflows:

```ruby
# Infrafile (illustrative, not yet implemented)

task "test" do
  run "bundle exec rspec"
end

task "build", depends_on: ["test"] do
  run "docker build -t myapp:#{ENV.fetch('TAG', 'latest')} ."
end

task "deploy", depends_on: ["build"] do
  run "docker compose up -d"
end
```

Crucially, the DSL is a **thin translation layer**: `task "x" do … end` simply
constructs a `Task` and registers it. Everything the DSL can express is also
expressible directly against the domain objects, which keeps the core honest and
fully testable without parsing any files.

## Contributing

Contributions are welcome — especially design feedback at this early stage.

1. Open an issue to discuss substantial changes before writing code; alignment
   on design matters more than patches at this phase.
2. Fork the repository and create a topic branch.
3. Run `bundle exec rake` and make sure specs and RuboCop pass.
4. Keep commits focused and write a clear commit message explaining the *why*.
5. Open a pull request describing the change and its rationale.

Please note that this project is released with a Contributor Code of Conduct. By
participating you agree to abide by its terms.

## License

InfraFlow is available as open source under the terms of the
[MIT License](LICENSE.txt).
