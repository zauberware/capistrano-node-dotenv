# frozen_string_literal: true

require 'pathname'

module Capistrano
  module Node
    module Dotenv
      module Paths
        def dotenv_local_path
          Pathname.new fetch(:dotenv_local_path)
        end

        def dotenv_remote_path
          shared_path.join fetch(:dotenv_remote_path)
        end
      end
    end
  end
end
