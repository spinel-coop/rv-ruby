# frozen_string_literal: true

require "fileutils"
require "json"
require "open3"
require "yaml"

module WorkflowTestHelper
  def workflow_from(path)
    @workflows ||= {}
    @workflows[path] ||= YAML.load_file(path)
  end

  def write_fixture(path, content)
    full = File.join(@repo, path)
    FileUtils.mkdir_p(File.dirname(full))
    File.write(full, content)
  end

  def git(*args)
    out, err, status = Open3.capture3("git", *args, chdir: @repo)
    raise "git #{args.join(' ')} failed: #{err}" unless status.success?

    out.strip
  end

  def commit_edits(paths, message)
    paths.each do |path|
      File.open(File.join(@repo, path), "a") { |file| file.puts "# #{message}" }
    end
    git("add", "--", *paths)
    git("commit", "--quiet", "-m", message)
    git("rev-parse", "HEAD")
  end

  def delete_path(path, message)
    git("rm", "--quiet", path)
    git("commit", "--quiet", "-m", message)
  end

  def outputs_from(path)
    outputs_from_text(File.read(path))
  end

  def outputs_from_text(text)
    text.lines(chomp: true).to_h do |line|
      key, value = line.split("=", 2)
      [key, value]
    end
  end

  def json_output(outputs, key)
    JSON.parse(outputs.fetch(key))
  end
end
