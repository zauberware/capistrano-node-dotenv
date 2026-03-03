# frozen_string_literal: true

namespace :load do
  task :defaults do
    set :dotenv_local_path, 'config/application.yml'
    set :dotenv_remote_path, '.env'
    set :dotenv_env, -> { fetch(:node_env) || fetch(:stage) }
    set :dotenv_remote_backup, false
  end
end
