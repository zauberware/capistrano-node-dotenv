# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  desc 'Compares the remote .env file with the local one and allows to update the local file with remote values'
  task :get do
    if File.exist?(dotenv_local_path)
      local_yml = local_dotenv(dotenv_env)
      local_global_env, local_stage_env, local_rest = configs(local_yml, dotenv_env)
      on release_roles :all do
        unless remote_file_exists?
          puts 'Remote .env file does not exist. Nothing to get.'
          exit
        end
        remote = parse_dotenv(capture("cat #{dotenv_remote_path}"), dotenv_env)
        remote_global_env, remote_stage_env, _remote_rest = configs(remote, dotenv_env)

        differences_global = compare_hashes(remote_global_env, local_global_env || {})
        differences_stage = compare_hashes(remote_stage_env, local_stage_env || {})
        print_changes(differences_global,
                      'Remote env file has extra/different global entries compared to local.')
        if differences_stage
          print_changes(differences_stage,
                        "Remote env file has extra/different entries in #{dotenv_env} section compared to local.")
        end
        puts 'No Differences found between remote and local env file' unless differences_global || differences_stage

        #   puts 'No Differences found between remote and local application.yml' unless differences_global || differences_stage

        #   # ask to overwrite local yml if differences found
        stage_overwrite_local = ask_to_overwrite("Overwrite local env file #{dotenv_env} section") if differences_stage
        global_overwrite_local = ask_to_overwrite('Overwrite local env file globals') if differences_global
        puts 'Nothing written to local env file' unless stage_overwrite_local || global_overwrite_local
        exit unless stage_overwrite_local || global_overwrite_local
        #   stage_overwrite = ask_to_overwrite("Overwrite local application.yml #{figaro_yml_env} section") if differences_stage
        #   global_overwrite = ask_to_overwrite('Overwrite local application.yml globals') if differences_global
        #   puts 'Nothing written to local application.yml' unless stage_overwrite || global_overwrite
        #   exit unless stage_overwrite || global_overwrite
        # compose new yml

        composed_yml = {}
        composed_yml.merge!(local_rest) # local yml is always included to avoid losing any data
        composed_yml.merge!(local_global_env) unless global_overwrite_local
        composed_yml.merge!(remote_global_env) if global_overwrite_local
        composed_yml[dotenv_env.to_s] = stage_overwrite_local ? remote_stage_env : local_stage_env
        puts composed_yml.to_yaml
        #   # write to new file
        write_combined_yaml(composed_yml.sort.to_h)
      end
    else
      invoke 'dotenv:create_local'
    end
  end
end
