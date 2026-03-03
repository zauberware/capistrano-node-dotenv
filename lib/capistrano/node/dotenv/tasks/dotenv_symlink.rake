# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  task :dotenv_symlink do
    set :linked_files, fetch(:linked_files, []).push(fetch(:dotenv_remote_path))
  end
  after 'deploy:started', 'dotenv:dotenv_symlink'
end
