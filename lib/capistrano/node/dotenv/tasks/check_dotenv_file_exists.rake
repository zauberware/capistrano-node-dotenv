# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  task :check_dotenv_file_exists do
    next if File.exist?(dotenv_local_path)

    check_dotenv_file_exists_error
    exit 1
  end
end
