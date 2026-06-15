# frozen_string_literal: true

require_relative "lib/infraflow/version"

Gem::Specification.new do |spec|
  spec.name = "infraflow"
  spec.version = Infraflow::VERSION
  spec.authors = ["ian193"]
  spec.email = ["ian@moat.ai"]

  spec.summary = "A Ruby toolkit for defining, orchestrating, and running infrastructure workflows as code."
  spec.description = <<~DESC
    InfraFlow is an infrastructure automation framework that lets you describe
    operational workflows as ordinary Ruby code and execute them through a
    single, predictable CLI. It combines the task model of Rake, the
    remote-operations ergonomics of Capistrano, and the dependency resolution
    of Make.
  DESC
  spec.homepage = "https://github.com/ian193/infraflow"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Uncomment to register a new dependency of your gem
  # spec.add_dependency "example-gem", "~> 1.0"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
