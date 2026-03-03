# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  include Capistrano::Node::Dotenv::Parser
  desc 'Compares the remote .env file with the local one and allows to update the remote file with local values'
  task :update do
    local = local_dotenv(dotenv_env)
    local_global_env, local_stage_env, _local_rest = configs(local, dotenv_env)
    on release_roles :all do
      remote = parse_dotenv(capture("cat #{dotenv_remote_path}"), fetch(:dotenv_env))
      remote_global_env, remote_stage_env, _remote_rest = configs(remote, dotenv_env)
      # Compare hashes and handle nil results with empty hashes
      differences_global = compare_hashes(local_global_env, remote_global_env)
      differences_stage = compare_hashes(local_stage_env, remote_stage_env)

      print_changes(differences_global, 'Local application.yml has extra/different global entries compared to remote.')
      if differences_stage
        print_changes(differences_stage, "Local application.yml has extra/different entries in #{dotenv_env} section compared to remote.")
      end

      puts 'No Differences found between remote and local application.yml' unless differences_global || differences_stage

      stage_overwrite_remote = ask_to_overwrite("Overwrite remote #{dotenv_env} section") if differences_stage
      global_overwrite_remote = ask_to_overwrite('Overwrite remote globals') if differences_global

      puts 'Nothing written to remote application.yml' unless stage_overwrite_remote || global_overwrite_remote
      exit unless stage_overwrite_remote || global_overwrite_remote
      global_yaml = global_overwrite_remote ? local_global_env : remote_global_env
      stage_yaml = stage_overwrite_remote ? local_stage_env : remote_stage_env
      # write to new file
      dotenv_string = generate_dotenv_content(global_yaml, stage_yaml)

      invoke 'dotenv:backup'
      # execute :mkdir, '-pv', File.dirname(dotenv_remote_path)
      upload! StringIO.new(dotenv_string), dotenv_remote_path
    end
  end
  # before 'dotenv:update', 'dotenv:backup'
end
