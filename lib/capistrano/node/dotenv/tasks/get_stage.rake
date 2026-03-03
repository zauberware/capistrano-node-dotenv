# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers

  rake_roles = fetch(:rake_roles, :app)
  task :get_stage do
    on roles(rake_roles) do
      raise 'The file does not exist.' unless remote_file_exists?

      puts capture "cat #{dotenv_remote_path}"
    end
  end

  desc 'shows the content of the remote .env file for the current stage'
  task show: :get_stage
end
