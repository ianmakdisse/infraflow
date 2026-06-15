# InfraFlow Architecture

This document describes the architecture of InfraFlow: its principles, its
domain model, the responsibilities of each component, how dependencies flow
between them, where the system is designed to be extended, and the tradeoffs
behind the major decisions.

It describes the **target architecture**. Several components named here exist
today only as documented contracts (skeletons) rather than full
implementations. That is intentional — InfraFlow is built design-first, and this
document is the contract that the implementation grows into.

> Companion reading: the [README](../README.md) covers vision, roadmap, and
> usage. This document covers *how the pieces fit together*.

---

## 1. System overview

InfraFlow turns a **declarative description** of a workflow into a
**deterministic execution plan**, then runs that plan against the outside world
through a single controlled boundary.

At the highest level there are three phases, each owned by a distinct layer:

```text
   DEFINITION                 PLANNING                  EXECUTION
 ┌──────────────┐         ┌──────────────┐         ┌──────────────────┐
 │  Infrafile   │         │ Dependency   │         │ Shell commands,   │
 │  (Ruby DSL)  │  ────▶  │ resolution + │  ────▶  │ real side effects │
 │              │         │ ordering     │         │                   │
 └──────────────┘         └──────────────┘         └──────────────────┘
   InfrafileLoader            TaskRunner               CommandExecutor
        │                         │                         │
        ▼                         ▼                         ▼
   TaskRegistry  ◀───────── reads tasks                  Logger (cross-cutting)
```

The guiding idea: **definition, planning, and execution are strictly
separated.** You can build and inspect the entire plan without running a single
command, and you can run commands without caring how the tasks were defined.

## 2. Architectural principles

1. **Single Responsibility per object.** Each class owns exactly one reason to
   change. `Task` describes work; it does not run it. `TaskRunner` orders work;
   it does not perform I/O. `CommandExecutor` performs I/O; it knows nothing
   about tasks.

2. **Dependencies point inward.** Outer layers (CLI, DSL) depend on inner layers
   (domain). The domain never depends on the CLI or the DSL. This is a
   ports-and-adapters / clean-architecture stance.

3. **One boundary to the outside world.** Every side effect — process
   execution, environment access — funnels through `CommandExecutor`. This makes
   the rest of the system pure, deterministic, and trivially testable.

4. **Definition is data, not behaviour.** A `Task` is an immutable value. The
   DSL produces values; it does not execute them. This separation is what makes
   dry-runs, listing, validation, and visualisation possible.

5. **Explicit collaborators.** Objects receive their collaborators via
   constructor injection rather than reaching for globals or singletons. This
   keeps wiring visible and tests honest.

6. **The DSL is optional sugar.** Anything achievable through the `Infrafile`
   DSL is achievable directly against the domain objects. The DSL is never a
   privileged path into the system.

## 3. Domain model

The domain is intentionally small. Six objects, each with a sharp boundary.

```text
                         ┌───────────────────┐
                         │       Task        │   value object
                         │  name             │   (immutable)
                         │  description      │
                         │  dependencies[]   │
                         │  action (block)   │
                         └─────────▲─────────┘
                                   │ contains many
                         ┌─────────┴─────────┐
                         │   TaskRegistry    │   catalogue
                         │  register(task)   │
                         │  fetch(name)      │
                         │  all              │
                         └─────────▲─────────┘
                                   │ reads
        builds          ┌──────────┴─────────┐         drives
  ┌──────────────┐      │    TaskRunner      │      ┌──────────────────┐
  │InfrafileLoader│────▶│  resolve + run     │─────▶│ CommandExecutor   │
  └──────────────┘      └──────────┬─────────┘      └──────────────────┘
                                   │ logs via
                         ┌─────────▼─────────┐
                         │      Logger        │   cross-cutting
                         └────────────────────┘
```

### Entities and value objects

- **`Task`** is a *value object*: an immutable description of one unit of work —
  its name, optional description, the names of the tasks it depends on, and the
  action to perform. Two tasks with the same attributes are equivalent. A `Task`
  has no knowledge of how or when it runs.

- **`TaskRegistry`** is the *catalogue* (an in-memory aggregate root). It is the
  single source of truth for "which tasks exist." It enforces uniqueness of task
  names and provides lookup by name. It holds no execution state.

The remaining four objects are *services* — they have behaviour but no
identity:

- **`InfrafileLoader`**, **`TaskRunner`**, **`CommandExecutor`**, **`Logger`**.

## 4. Component responsibilities

Each component has one job. The "does NOT" column is as important as the "does."

### `Task`
- **Owns:** the immutable description of a unit of work.
- **Does:** hold `name`, `description`, `dependencies`, and the action.
- **Does NOT:** execute commands, resolve dependencies, or perform I/O.
- **Why:** keeping definition as inert data enables dry-runs, validation, and
  visualisation, and makes every consumer easy to test.

### `TaskRegistry`
- **Owns:** the set of all known tasks.
- **Does:** register tasks, reject duplicate names, look up tasks by name,
  enumerate all tasks.
- **Does NOT:** run tasks or understand dependency order.
- **Why:** separating "what exists" from "what runs" lets the loader, the
  runner, and the CLI all share one authoritative catalogue.

### `InfrafileLoader`
- **Owns:** translation of an `Infrafile` (the DSL) into registered `Task`s.
- **Does:** evaluate the DSL in a controlled context and populate a
  `TaskRegistry`.
- **Does NOT:** run anything, or contain workflow logic itself.
- **Why:** isolating evaluation of untrusted-ish Ruby in one place contains both
  the security surface and the parsing complexity, and keeps the DSL a thin
  adapter over the domain.

### `TaskRunner`
- **Owns:** turning a requested task into an ordered execution plan and running
  it.
- **Does:** resolve transitive dependencies, detect cycles, order tasks, and
  invoke each task's action — delegating actual command execution to
  `CommandExecutor`.
- **Does NOT:** perform I/O directly, parse files, or store task definitions.
- **Why:** dependency resolution is the heart of the tool and deserves a focused,
  heavily tested home with no I/O entanglement.

### `CommandExecutor`
- **Owns:** the boundary to the operating system.
- **Does:** run shell commands, capture stdout/stderr and exit status, and
  surface failures.
- **Does NOT:** know about tasks, dependencies, or the DSL.
- **Why:** funnelling every side effect through one object makes the rest of the
  system deterministic and testable, and provides the natural seam for future
  remote/containerised executors.

### `Logger`
- **Owns:** structured, level-aware output.
- **Does:** emit messages at appropriate levels for humans and machines.
- **Does NOT:** make control-flow decisions.
- **Why:** a shared, injectable logger keeps output consistent and keeps `puts`
  out of the domain.

## 5. Dependency flow

Dependencies flow **inward**, from volatile outer layers toward the stable
domain core. Nothing in the core points back out.

```text
            (most volatile)                         (most stable)
   ┌──────┐   ┌────────────────┐   ┌────────────┐   ┌──────┐
   │ CLI  │──▶│ InfrafileLoader│──▶│TaskRegistry│◀──│ Task │
   └──┬───┘   └────────────────┘   └─────▲──────┘   └──────┘
      │                                  │
      │        ┌────────────┐            │
      └───────▶│ TaskRunner │────────────┘  (reads registry)
               └─────┬──────┘
                     │ injected
            ┌────────┴─────────┐
            ▼                  ▼
   ┌────────────────┐   ┌──────────┐
   │ CommandExecutor│   │  Logger  │
   └────────────────┘   └──────────┘
```

Reading this diagram:

- The **CLI** is the composition root. It wires concrete objects together — it
  constructs the loader, the registry, the executor, the logger, and the runner,
  then hands them to one another.
- `Task` depends on **nothing**. It is the most stable point in the system.
- `CommandExecutor` and `Logger` are injected into `TaskRunner` rather than
  created by it, so they can be swapped (for tests, or for future remote
  execution) without touching the runner.

A typical wiring (composition happens in the CLI) looks like:

```text
logger   = Logger.new
executor = CommandExecutor.new(logger: logger)
registry = TaskRegistry.new
InfrafileLoader.new(registry: registry).load("Infrafile")
runner   = TaskRunner.new(registry: registry, executor: executor, logger: logger)
runner.run("deploy")
```

The flow of control at runtime:

```text
 CLI.run("deploy")
   │
   ├─▶ InfrafileLoader#load           → fills TaskRegistry with Tasks
   │
   ├─▶ TaskRunner#run("deploy")
   │     │
   │     ├─ TaskRegistry#fetch("deploy")
   │     ├─ resolve dependencies → ["build", "deploy"]   (topological order)
   │     ├─ detect cycles                                (fail fast if found)
   │     └─ for each task in order:
   │          ├─ Logger#info("→ build")
   │          └─ CommandExecutor#call("docker build …")  → status + output
   │
   └─▶ exit code derived from execution result
```

## 6. Future extension points

The architecture is designed so that growth happens at the **edges**, behind
stable contracts, never by editing the core.

1. **Alternative executors.** Anything that satisfies the `CommandExecutor`
   contract (`#call(command) -> result`) can replace it: an SSH executor, a
   container executor, a dry-run executor that only logs. The `TaskRunner` is
   indifferent.

   ```text
   TaskRunner ──▶ «CommandExecutor contract»
                       ▲        ▲          ▲
                       │        │          │
                 Local   SSHExecutor  DryRunExecutor   (future)
   ```

2. **Lifecycle hooks.** `before` / `after` / `around` callbacks around task
   execution, registered without modifying `TaskRunner`'s core loop — the basis
   for metrics, notifications, and guards.

3. **DSL verbs.** Today's `run` is one verb. New verbs (`upload`, `template`,
   `env`) can be added to the loader's evaluation context as the DSL grows, or
   contributed by plugins.

4. **Pluggable loaders.** The `Infrafile` is one source of task definitions.
   Other sources (a directory of files, a remote definition) can implement the
   same "populate a `TaskRegistry`" contract.

5. **Output sinks.** Because all output goes through `Logger`, formats (JSON
   logs, quiet mode, CI-friendly output) are added in one place.

## 7. Risks and tradeoffs

Every decision here trades something away. The notable ones:

- **Evaluating a Ruby `Infrafile` is powerful but unsafe-by-nature.** A workflow
  file is executable code with full access to the interpreter.
  - *Mitigation:* evaluation is confined to `InfrafileLoader`, documented as a
    trust boundary, and the DSL surface is kept deliberately small. We treat the
    `Infrafile` like a `Rakefile` or `Gemfile` — trusted, project-local code.

- **Six objects for a tool that "just runs commands" looks heavy.** There is
  upfront structural cost.
  - *Tradeoff accepted:* the cost buys testability and a clear growth path. The
    alternative — one class that parses, plans, and executes — does not survive
    contact with real features (cycles, hooks, remote execution).

- **Immutable `Task`s mean no mutation-based tricks.** You cannot tweak a task
  after definition.
  - *Tradeoff accepted:* immutability buys predictable plans and value equality,
    which matter more than the convenience of mutation.

- **Constructor injection makes wiring verbose.** The CLI must assemble the
  graph explicitly.
  - *Tradeoff accepted:* explicit wiring is readable and test-friendly; a DI
    container or global registry would hide coupling and create singletons we'd
    later fight.

- **Synchronous, single-host execution first.** No parallelism or remote hosts
  in the foundation.
  - *Tradeoff accepted:* correctness and clarity before concurrency. The
    executor contract leaves room to add both later without reshaping the core.

## 8. Why these choices

- **Why a separate `TaskRegistry` instead of a hash inside the loader?** Because
  three independent consumers (loader, runner, CLI) need one authoritative view
  of all tasks. A shared, named aggregate makes that relationship explicit and
  enforces invariants (unique names) in one place.

- **Why is `CommandExecutor` its own object rather than a method on `Task` or
  `TaskRunner`?** Because it is the single most important seam in the system.
  Concentrating all I/O in one injectable object is what lets ~everything else
  be a pure unit test, and it is the hook for every future execution backend.

- **Why model `Task` as an immutable value rather than something that "runs
  itself"?** A self-running task would conflate definition with execution and
  destroy our ability to plan, dry-run, list, and validate without side effects.
  Inert definitions are the foundation of deterministic behaviour.

- **Why document and skeleton the architecture before implementing behaviour?**
  Because the cost of changing structure rises sharply once behaviour and tests
  accrete around it. Getting the boundaries right while they are cheap to move is
  the single highest-leverage thing we can do at the foundation phase.

---

*This document evolves with the system. When a design decision changes, update
the relevant section here in the same commit as the code change, so the
architecture and the implementation never drift apart.*
