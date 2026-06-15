# frozen_string_literal: true

module Infraflow
  # Logger
  #
  # The shared, level-aware sink for all of InfraFlow's output. It is a
  # cross-cutting collaborator injected into the components that need to report
  # progress or diagnostics ({TaskRunner}, {CommandExecutor}).
  #
  # Routing all output through one object keeps formatting consistent, keeps bare
  # `puts` calls out of the domain, and gives a single place to introduce
  # alternative sinks later (quiet mode, JSON logs, CI-friendly output) without
  # touching call sites. The logger reports; it never makes control-flow
  # decisions.
  #
  # @example
  #   logger = Infraflow::Logger.new
  #   logger.info("→ build")
  #
  # @note Behaviour is stubbed at the foundation phase. Level handling,
  #   formatting, and output destinations are implemented in a later milestone.
  class Logger
    # @param output [IO] the stream to write to.
    def initialize(output: $stdout)
      @output = output
    end

    # Emit an informational message.
    #
    # @param message [String] the message to record.
    # @return [void]
    # @raise [NotImplementedError] until implemented in a later milestone.
    def info(message)
      raise NotImplementedError, "Logger#info is not implemented yet"
    end

    # Emit a warning message.
    #
    # @param message [String] the message to record.
    # @return [void]
    # @raise [NotImplementedError] until implemented in a later milestone.
    def warn(message)
      raise NotImplementedError, "Logger#warn is not implemented yet"
    end

    # Emit an error message.
    #
    # @param message [String] the message to record.
    # @return [void]
    # @raise [NotImplementedError] until implemented in a later milestone.
    def error(message)
      raise NotImplementedError, "Logger#error is not implemented yet"
    end
  end
end
