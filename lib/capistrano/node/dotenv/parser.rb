# frozen_string_literal: true

module Capistrano
  module Node
    module Dotenv
      module Parser
        def parse_dotenv(content, stage_name)
          global_env = {}
          stage_env  = {}
          current_section = :stage
          markers_found = false

          content.each_line do |line|
            new_section, is_marker = resolve_section_marker(line.strip, stage_name)
            if is_marker
              current_section = new_section
              markers_found = true
              next
            end

            collect_dotenv_pair(line.strip, global_env, stage_env, current_section, markers_found)
          end

          build_dotenv_result(global_env, stage_env, stage_name)
        end

        def resolve_section_marker(stripped, stage_name)
          return [:global, true] if stripped.match?(/\A#\s*Begin\s+global\s+envs\b/i)
          return [nil, true]     if stripped.match?(/\A#\s*End\s+global\s+envs\b/i)
          return [nil, true]     if stripped.match?(/\A#\s*End\s+.+?\s+envs\b/i)

          stage_begin = stripped.match(/\A#\s*Begin\s+(.+?)\s+envs\b/i)
          if stage_begin
            section = stage_begin[1].strip.casecmp(stage_name.to_s).zero? ? :stage : nil
            return [section, true]
          end

          [nil, false]
        end

        def collect_dotenv_pair(stripped, global_env, stage_env, current_section, markers_found)
          parsed_line = parse_dotenv_line(stripped)
          return unless parsed_line

          key, value = parsed_line
          if markers_found
            global_env[key] = value if current_section == :global
            stage_env[key]  = value if current_section == :stage
          else
            stage_env[key] = value
          end
        end

        def build_dotenv_result(global_env, stage_env, stage_name)
          global_env.sort.to_h.merge(stage_name.to_s => stage_env.sort.to_h)
        end

        def parse_dotenv_line(line)
          return nil if line.empty? || line.start_with?('#')

          stripped = line.sub(/\Aexport\s+/, '')
          key, raw_value = stripped.split('=', 2)
          return nil if key.nil? || raw_value.nil?

          parsed_key = key.strip
          value = raw_value.strip

          if value.start_with?('"') && value.end_with?('"')
            value = value[1..-2]
            value = value.gsub('\\n', "\n").gsub('\\"', '"').gsub('\\\\', '\\')
          elsif value.start_with?("'") && value.end_with?("'")
            value = value[1..-2]
          else
            value = value.sub(/\s+#.*\z/, '').strip
          end

          [parsed_key, value]
        end

        def generate_dotenv_content(global_env_hash, env_hash)
          date = Time.now.strftime('%Y-%m-%d %H:%M:%S')
          global_start = "# Begin global envs #{date}\n"
          global_end = "# End global envs #{date}\n"
          stage_start = "# Begin #{fetch(:dotenv_env) || fetch(:stage)} envs #{date}\n"
          stage_end = "# End #{fetch(:dotenv_env) || fetch(:stage)} envs #{date}\n"

          content = global_start
          global_env_hash.each do |key, value|
            content += "#{key}=#{value}\n"
          end
          content += global_end
          content += stage_start
          env_hash.each do |key, value|
            content += "#{key}=#{value}\n"
          end
          content += stage_end
          content
        end
      end
    end
  end
end
