# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  desc 'Rolls back the remote .env file to the previous version if a backup exists'
  task :rollback do
    on release_roles :all do
      unless remote_backup_exists?
        puts 'No backup of remote .env file to rollback.'
        next
      end

      begin
        puts 'Rolling back remote .env file...'
        rollback_remote_backup
        puts 'Rollback completed successfully.'
      rescue StandardError => e
        puts "Error during rollback process: #{e.message}"
      end
    end
  end
end
