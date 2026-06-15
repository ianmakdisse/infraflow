# frozen_string_literal: true

module Infraflow
  # Task
  #
  # An immutable description of a single unit of work in a workflow.
  #
  # A Task is a *value object*: it holds the definition of what should happen
  # (a name, an optional human-readable description, the names of the tasks it
  # depends on, and the action to perform) but it has no knowledge of *how* or
  # *when* it runs. Execution is the responsibility of {TaskRunner}; touching
  # the outside world is the responsibility of {CommandExecutor}.
  #
  # Keeping a Task inert — pure data plus a deferred action — is what allows
  # InfraFlow to build, inspect, validate, and dry-run an execution plan without
  # performing any side effects. It also gives tasks value semantics: two tasks
  # with the same attributes are interchangeable.
  #
  # @example Defining a task directly against the domain (no DSL)
  #   Infraflow::Task.new(
  #     name: "build",
  #     description: "Build the application image",
  #     dependencies: ["test"],
  #     action: -> { run "docker build -t myapp ." }
  #   )
  #
  # Collaborators:
  # - Created by {InfrafileLoader} when evaluating the DSL, or directly in code.
  # - Stored in a {TaskRegistry}.
  # - Ordered and executed by {TaskRunner}.
  #
  # @note Behaviour is intentionally minimal at the foundation phase. Equality,
  #   validation, and freezing semantics are introduced in a later milestone.
  class Task
    # @return [String] the unique name used to reference the task.
    attr_reader :name

    # @return [String, nil] an optional human-readable description.
    attr_reader :description

    # @return [Array<String>] names of tasks that must run before this one.
    attr_reader :dependencies

    # @return [Proc, nil] the work to perform when the task runs.
    attr_reader :action

    # @param name [String, Symbol] the task's unique name.
    # @param description [String, nil] optional human-readable description.
    # @param dependencies [Array<String, Symbol>] names of prerequisite tasks.
    # @param action [Proc, nil] the deferred body of the task.
    def initialize(name:, description: nil, dependencies: [], action: nil)
      @name = name.to_s
      @description = description
      @dependencies = Array(dependencies).map(&:to_s)
      @action = action
    end
  end
end
