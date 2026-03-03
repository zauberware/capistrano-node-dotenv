# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  desc 'Backup remote .env file'
  task :backup do
    on release_roles :all do
      unless remote_file_exists?
        puts 'No remote .env file to backup.'
        next
      end

      begin
        puts 'Creating backup of remote .env file...'
        create_remote_backup
        puts 'Backup created successfully.'

        puts 'Cleaning up remote backups...'
        cleanup_remote_backups
        puts 'Remote backups cleaned up successfully.'
      rescue StandardError => e
        puts "Error during backup process: #{e.message}"
      end
    end
  end
end
