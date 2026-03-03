# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  include Capistrano::Node::Dotenv::Parser
  desc 'Uploads the local env file to the server and saves it in the shared folder. This task is used to set up the remote .env file for the first time or to update it with local values. It will overwrite the remote .env file if it already exists.'
  task :setup do
    content = local_dotenv(dotenv_env)

    on release_roles :all do
      global_yml, stage_yml, _other_stages_yml = configs(content, dotenv_env)
      dotenv_string = generate_dotenv_content(global_yml, stage_yml)

      execute :mkdir, '-pv', File.dirname(dotenv_remote_path)
      upload! StringIO.new(dotenv_string), dotenv_remote_path
    end
  end
end
