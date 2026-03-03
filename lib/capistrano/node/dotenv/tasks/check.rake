# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  desc 'dotenv `application.yml` file checks'
  task :check do
    invoke 'dotenv:check_dotenv_file_exists'
    invoke 'dotenv:check_git_tracking'
    invoke 'dotenv:check_config_present'
  end
end
