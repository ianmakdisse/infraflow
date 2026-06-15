# frozen_string_literal: true

require_relative "infraflow/version"

# Core domain. Load order reflects the dependency direction described in
# docs/architecture.md: the stable value object first, then the catalogue, then
# the services that operate over them.
require_relative "infraflow/logger"
require_relative "infraflow/command_executor"
require_relative "infraflow/task"
require_relative "infraflow/task_registry"
require_relative "infraflow/task_runner"
require_relative "infraflow/infrafile_loader"

# Infraflow
#
# Top-level namespace for the InfraFlow infrastructure automation framework.
#
# The public domain objects are:
# - {Infraflow::Task}            — an immutable description of a unit of work.
# - {Infraflow::TaskRegistry}    — the catalogue of all known tasks.
# - {Infraflow::InfrafileLoader} — builds the registry from an Infrafile (DSL).
# - {Infraflow::TaskRunner}      — resolves dependencies and runs tasks.
# - {Infraflow::CommandExecutor} — the single boundary to the outside world.
# - {Infraflow::Logger}          — cross-cutting, level-aware output.
#
# See docs/architecture.md for how these collaborate.
module Infraflow
  # Base class for all InfraFlow-specific errors. Library code raises subclasses
  # of this so that callers can rescue everything InfraFlow might raise with a
  # single, stable parent.
  class Error < StandardError; end
end
