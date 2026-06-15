# frozen_string_literal: true

module Infraflow
  # CommandExecutor
  #
  # The single boundary between InfraFlow and the outside world. Every shell
  # command and every observable side effect flows through this object. Nothing
  # else in the system is permitted to spawn processes directly.
  #
  # Concentrating I/O here is the most important architectural decision in
  # InfraFlow: it keeps the rest of the system pure and deterministic, makes the
  # vast majority of the code trivial to unit-test (collaborators receive a fake
  # executor), and provides the natural seam for future execution backends — an
  # SSH executor, a container executor, or a dry-run executor that only logs —
  # all of which can satisfy the same contract.
  #
  # Contract (target): `#call(command) -> result`, where `result` exposes the
  # command's exit status and captured output, and a failed command is surfaced
  # rather than silently ignored.
  #
  # The executor knows nothing about {Task}s, dependencies, or the DSL; it only
  # knows how to run a command and report what happened.
  #
  # @example
  #   executor = Infraflow::CommandExecutor.new(logger: logger)
  #   executor.call("docker build -t myapp .")
  #
  # @note Behaviour is stubbed at the foundation phase. Process spawning, output
  #   capture, and failure handling are implemented in a later milestone.
  class CommandExecutor
    # @param logger [Logger, nil] sink for command output and diagnostics.
    def initialize(logger: nil)
      @logger = logger
    end

    # Execute a shell command.
    #
    # @param command [String] the command line to run.
    # @return [Object] a result describing exit status and output.
    # @raise [NotImplementedError] until implemented in a later milestone.
    def call(command)
      raise NotImplementedError, "CommandExecutor#call is not implemented yet"
    end
  end
end
