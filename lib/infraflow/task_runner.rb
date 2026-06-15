# frozen_string_literal: true

module Infraflow
  # TaskRunner
  #
  # Turns a requested task into an ordered execution plan and runs it. This is
  # the heart of InfraFlow: it resolves a task's transitive dependencies,
  # detects cycles, orders the work (topological sort), and then invokes each
  # task's action — delegating any real command execution to a
  # {CommandExecutor} and any output to a {Logger}.
  #
  # The runner performs no I/O itself. It depends on its collaborators through
  # constructor injection so that they can be swapped freely — a fake executor
  # in unit tests, an SSH or container executor in the future — without changing
  # the runner.
  #
  # Collaborators:
  # - reads {Task}s from a {TaskRegistry};
  # - delegates side effects to a {CommandExecutor};
  # - emits progress through a {Logger}.
  #
  # @example
  #   runner = Infraflow::TaskRunner.new(
  #     registry: registry,
  #     executor: executor,
  #     logger: logger
  #   )
  #   runner.run("deploy")
  #
  # @note Behaviour is stubbed at the foundation phase. Dependency resolution,
  #   cycle detection, and execution are implemented in later milestones.
  class TaskRunner
    # @param registry [TaskRegistry] catalogue of tasks to run.
    # @param executor [CommandExecutor] boundary for running commands.
    # @param logger [Logger] sink for progress output.
    def initialize(registry:, executor:, logger:)
      @registry = registry
      @executor = executor
      @logger = logger
    end

    # Resolve the dependencies of the named task and execute the resulting plan.
    #
    # @param name [String, Symbol] the task to run.
    # @return [void]
    # @raise [NotImplementedError] until implemented in a later milestone.
    def run(name)
      raise NotImplementedError, "TaskRunner#run is not implemented yet"
    end
  end
end
