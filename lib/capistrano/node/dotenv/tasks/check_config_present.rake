# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  task :check_config_present do
    next unless local_dotenv(dotenv_env).empty?

    check_config_present_error
    exit 1
  end
end
