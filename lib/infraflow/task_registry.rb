# frozen_string_literal: true

module Infraflow
  # TaskRegistry
  #
  # The catalogue of all known {Task}s — the single source of truth for "which
  # tasks exist." It is an in-memory aggregate that enforces task-name
  # uniqueness and provides lookup by name.
  #
  # The registry deliberately knows nothing about execution order or side
  # effects. Separating "what exists" ({TaskRegistry}) from "what runs"
  # ({TaskRunner}) lets multiple collaborators share one authoritative view of
  # the available tasks:
  #
  # - {InfrafileLoader} *writes* to the registry as it evaluates the DSL.
  # - {TaskRunner} *reads* from the registry to resolve dependencies.
  # - The future CLI *reads* from it to list tasks.
  #
  # @example
  #   registry = Infraflow::TaskRegistry.new
  #   registry.register(task)
  #   registry.fetch("build")
  #   registry.all
  #
  # @note Behaviour is stubbed at the foundation phase. Registration,
  #   duplicate-name rejection, and lookup are implemented in a later milestone.
  class TaskRegistry
    def initialize
      @tasks = {}
    end

    # Add a task to the catalogue.
    #
    # @param task [Task] the task to register.
    # @return [Task] the registered task.
    # @raise [NotImplementedError] until implemented in a later milestone.
    def register(task)
      raise NotImplementedError, "TaskRegistry#register is not implemented yet"
    end

    # Look up a task by name.
    #
    # @param name [String, Symbol] the task name.
    # @return [Task] the matching task.
    # @raise [NotImplementedError] until implemented in a later milestone.
    def fetch(name)
      raise NotImplementedError, "TaskRegistry#fetch is not implemented yet"
    end

    # @return [Array<Task>] every registered task.
    # @raise [NotImplementedError] until implemented in a later milestone.
    def all
      raise NotImplementedError, "TaskRegistry#all is not implemented yet"
    end
  end
end
