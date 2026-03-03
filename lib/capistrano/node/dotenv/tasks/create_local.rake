# frozen_string_literal: true

namespace :dotenv do
  include Capistrano::Node::Dotenv::Paths
  include Capistrano::Node::Dotenv::Helpers
  include Capistrano::Node::Dotenv::Parser

  task :create_local do
    run_locally do
      puts "found #{stages.count} stages"
      yamls_combined = {}
      empty_stages = {}
      stages.each do |f|
        stage = File.basename(f, '.rb')
        puts "download #{stage} .env"
        begin
          res = capture "cap #{stage} dotenv:get_stage"
          yamls_combined.merge!(parse_dotenv(res, stage))
        rescue StandardError
          yamls_combined.merge!(stage => { 'KEY' => 'VALUE' }) # add empty stage to combined yml to avoid losing data from other stages
          empty_stages.merge!(stage => { "#{stage.upcase}_KEY" => 'VALUE' })
          puts "could not get #{stage} .env"
        end
      end

      if empty_stages.count == stages.count
        puts "no .env files found for any stage. creating empty local env file with all stages: #{empty_stages.keys.join(', ')}"
        yamls_combined.merge!({ 'GLOBAL' => 'VALUE' })
        yamls_combined.merge!(empty_stages)
        puts yamls_combined.sort.to_h.to_yaml
      end
      write_combined_yaml(yamls_combined.sort.to_h)
    end
  end
  desc 'Initializes local env file (config/application.yml)'
  task init: :create_local
end
