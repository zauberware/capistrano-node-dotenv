# frozen_string_literal: true

module Capistrano
  module Node
    module Dotenv
      module Helpers
        def remote_file_exists?
          test("[ -f #{dotenv_remote_path} ]")
        end

        def remote_backup_exists?
          count_remote_files.positive?
        end

        def rollback_remote_backup
          latest_backup = latest_remote_backup
          puts "mv #{dotenv_remote_path.parent.join(latest_backup)} #{dotenv_remote_path}"
          execute :mv, dotenv_remote_path.parent.join(latest_backup), dotenv_remote_path
          execute :ls, '-la', dotenv_remote_path.parent
        end

        def latest_remote_backup
          command = "ls -a1t #{dotenv_remote_path.parent} | grep -E '#{backup_regex}' | head -n 1"
          capture(command).strip
        end

        def backup_regex
          # filename we are looking for "#{dotenv_remote_path.basename}-yyyy-mm-dd-HH-MM-SS.bak"
          "#{dotenv_remote_path.basename}-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]{2}-[0-9]{2}-[0-9]{2}.bak"
        end

        def count_remote_files
          command = "ls -a1 #{dotenv_remote_path.parent} | grep -E '#{backup_regex}' | wc -l"
          capture(command).to_i
        end

        def create_remote_backup
          backup_file = "#{dotenv_remote_path.basename}-#{Time.now.strftime('%Y-%m-%d-%H-%M-%S')}.bak"
          # puts "cp #{dotenv_remote_path} #{dotenv_remote_path.parent.join(backup_file)}"
          execute :cp, dotenv_remote_path, dotenv_remote_path.parent.join(backup_file)
        end

        def cleanup_remote_backups
          number_of_backups = count_remote_files
          return unless number_of_backups > 5

          diff = number_of_backups - 5
          # remove older backups and keep the latest 5
          command = "ls -a1t #{dotenv_remote_path.parent} | grep -E '#{backup_regex}' | tail -n #{diff}"

          capture(command).split("\n").each do |file|
            execute "rm #{dotenv_remote_path.parent.join(file)}"
          end
        end

        def local_dotenv(_env)
          @local_dotenv ||= YAML.load(ERB.new(File.read(dotenv_local_path)).result)

          @local_dotenv || {}
        end

        def local_yaml
          YAML.safe_load_file(dotenv_local_path) || {}
        end

        def dotenv_env
          fetch(:dotenv_env).to_s
        end

        def dotenv_content
          local_dotenv(dotenv_env).to_yaml
        end

        def configs(yaml, env)
          env_str = env.to_s
          stage_yml = yaml[env_str]&.sort.to_h
          global_yml = remove_nested(yaml)&.sort.to_h

          other_stages_yml = stages.each_with_object({}) do |f, hash|
            f_str = f.to_s
            next if f_str == env_str

            hash[f_str] = yaml[f_str]&.sort.to_h
          end.compact

          [global_yml, stage_yml, other_stages_yml]
        end

        def remove_nested(hash)
          hash.each_with_object({}) do |(key, value), new_hash|
            new_hash[key] = value unless value.is_a?(Hash)
          end
        end

        def sort_with_nested(hash)
          hash.each_with_object({}) do |(key, value), new_hash|
            new_hash[key] = value.is_a?(Hash) ? sort_with_nested(value) : value
          end.sort.to_h
        end

        def compare_hashes(hash1, hash2)
          all_keys = hash1.keys | hash2.keys # Union of all keys from both hashes
          all_keys.each_with_object({}) do |key, changes_hash|
            old_value = hash2[key].nil? ? 'nil' : hash2[key].to_s
            new_value = hash1[key].nil? ? 'nil' : hash1[key].to_s

            changes_hash[key] = { old: old_value, new: new_value } if old_value != new_value
          end.tap { |changes| return changes.empty? ? nil : changes }
        end

        # selection helpers
        def ask_to_overwrite(question)
          answer = ''
          until %w[y n].include?(answer)
            print "#{question}? (y/N): "
            answer = $stdin.gets.strip.downcase
          end
          answer == 'y'
        end

        # info helpers

        def print_changes(changes, message)
          return unless changes

          puts "#{message}:\n\n"
          changes.each do |key, diff|
            puts "#{key}: #{diff[:old]} => #{diff[:new]}"
          end
          puts "\n"
        end

        # error helpers

        def check_git_tracking_error
          puts
          puts "Error - please remove '#{fetch(:dotenv_local_path)}' from git:"
          puts
          puts "    $ git rm --cached #{fetch(:dotenv_local_path)}"
          puts
          puts 'and gitignore it:'
          puts
          puts "    $ echo '#{fetch(:dotenv_local_path)}' >> .gitignore"
          puts
        end

        def check_config_present_error
          puts
          puts "Error - '#{dotenv_env}' config not present in '#{fetch(:dotenv_local_path)}'."
          puts 'Please populate it.'
          puts
        end

        def check_dotenv_file_exists_error
          puts
          puts "Error - '#{fetch(:dotenv_local_path)}' file does not exists, and it's required."
          puts
        end

        # file helpers
        def write_to_file(file, content)
          File.write(file, content)
        end

        def write_combined_yaml(yamls_combined)
          if yamls_combined.empty?
            info 'No data to write.'
          else
            # write to new file
            info 'writing to config/application.yml'
            write_to_file(dotenv_local_path, yamls_combined.to_yaml)
          end
        end
      end
    end
  end
end
