# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  task :check_git_tracking do
    next unless system("git ls-files #{fetch(:dotenv_local_path)} --error-unmatch >/dev/null 2>&1")

    check_git_tracking_error
    exit 1
  end
end
