# frozen_string_literal: true

module Capistrano
  module Node
    module Dotenv
      require 'capistrano/node/dotenv/paths'
      require 'capistrano/node/dotenv/helpers'
      require 'capistrano/node/dotenv/parser'

      def self.path
        Dir.pwd
      end
      task_files = Dir.glob("#{File.expand_path(__dir__)}/dotenv/tasks/**/*.rake")
      task_files.each do |file|
        load file
      rescue StandardError => e
        puts "Failed to load #{file}: #{e.message}"
      end
    end
  end
end
