# frozen_string_literal: true

module Infraflow
  # InfrafileLoader
  #
  # Translates an `Infrafile` — the Ruby DSL in which users define their
  # workflows — into registered {Task}s. It evaluates the file in a controlled
  # context where DSL verbs such as `task` and `run` are available, and
  # populates a {TaskRegistry} with the resulting definitions.
  #
  # The loader is the adapter between the DSL (an outer, volatile layer) and the
  # domain (the stable core). It is deliberately the *only* place that evaluates
  # `Infrafile` code, which contains both the parsing complexity and the trust
  # boundary in a single, well-documented location.
  #
  # The DSL is a thin translation layer: `task "x" do … end` simply builds a
  # {Task} and registers it. Everything the DSL expresses is also expressible
  # directly against the domain objects, so the core never depends on the DSL.
  #
  # @example
  #   loader = Infraflow::InfrafileLoader.new(registry: registry)
  #   loader.load("Infrafile")
  #
  # @note Behaviour is stubbed at the foundation phase. DSL evaluation and the
  #   set of available verbs are implemented in a later milestone.
  #
  # @note Trust boundary: an `Infrafile` is executable Ruby with full access to
  #   the interpreter. It is treated as trusted, project-local code (like a
  #   `Rakefile` or `Gemfile`), and the DSL surface is kept deliberately small.
  class InfrafileLoader
    # @return [String] the default file name loaded when none is given.
    DEFAULT_FILENAME = "Infrafile"

    # @param registry [TaskRegistry] the catalogue to populate.
    def initialize(registry:)
      @registry = registry
    end

    # Evaluate an Infrafile and register the tasks it defines.
    #
    # @param path [String] path to the Infrafile to load.
    # @return [TaskRegistry] the populated registry.
    # @raise [NotImplementedError] until implemented in a later milestone.
    def load(path = DEFAULT_FILENAME)
      raise NotImplementedError, "InfrafileLoader#load is not implemented yet"
    end
  end
end
