# frozen_string_literal: true

# Keeps tmp/propshaft-dev-manifest.json aligned with app/javascript, app/assets/stylesheets and
# app/assets/builds (tailwindcss:watch). Without this, Propshaft's Static resolver
# emits stale digested URLs while the asset server rejects them → 404 and no CSS.
module PropshaftDevManifest
  MANIFEST_SUFFIX = 'propshaft-dev-manifest.json'
  WATCHED_TREES = %w[app/javascript app/assets/builds app/assets/stylesheets app/assets/images vendor/javascript].freeze

  module_function

  def refresh_if_stale!
    return unless Rails.env.development?

    manifest_path = Rails.application.config.assets.manifest_path
    return unless manifest_path.to_s.end_with?(MANIFEST_SUFFIX)

    if stale?(manifest_path)
      refresh!(manifest_path)
    else
      reload_if_rewritten!(manifest_path)
    end
  end

  def refresh!(manifest_path = Rails.application.config.assets.manifest_path)
    attempts = 0
    begin
      write_manifest!(manifest_path)
    rescue Errno::ENOENT
      # Parallel tests may delete a sibling worker's temp build between scan and open.
      attempts += 1
      raise if attempts > 2

      retry
    end
    reset_resolver!(manifest_path)
    manifest_path
  end

  def write_manifest!(manifest_path)
    load_path = fresh_load_path

    manifest_path.dirname.mkpath
    File.write(manifest_path, load_path.manifest.to_json)
  end

  # Another process (tests, rails runner, rake) may have rewritten the manifest, which makes it fresh
  # on disk while this process still resolves digests from the copy it parsed earlier.
  def reload_if_rewritten!(manifest_path)
    reset_resolver!(manifest_path) unless @resolver_manifest_mtime == manifest_path.mtime
  end

  def reset_resolver!(manifest_path)
    Rails.application.assets.instance_variable_set(:@resolver, nil)
    @resolver_manifest_mtime = manifest_path.mtime
  end

  def stale?(manifest_path)
    return true unless manifest_path.exist?
    return true if manifest_missing_assets?(manifest_path)

    manifest_mtime = manifest_path.mtime
    # A new or updated gem can bring its own assets (engines such as mission_control-jobs).
    return true if Rails.root.join('Gemfile.lock').mtime > manifest_mtime

    WATCHED_TREES.any? { |tree| stale_tree?(Rails.root.join(tree), manifest_mtime) } ||
      tailwind_digest_stale?(manifest_path)
  end

  def manifest_missing_assets?(manifest_path)
    manifest = JSON.parse(manifest_path.read)
    missing_assets_in_tree?(Rails.root.join('app/assets/images'), manifest)
  rescue JSON::ParserError
    true
  end

  def missing_assets_in_tree?(root, manifest)
    return false unless root.directory?

    root.glob('**/*').any? do |path|
      next unless path.file?

      logical_path = path.relative_path_from(root).to_s
      !manifest.key?(logical_path)
    end
  end

  def stale_tree?(root, manifest_mtime)
    return false unless root.directory?

    root.glob('**/*').any? { |path| path.file? && path.mtime > manifest_mtime }
  end

  # Tailwind can finish writing while the manifest is rebuilt from a cached digest.
  # The CSS is then older than the manifest, so mtime checks miss it and pages keep
  # a digested URL that 404s.
  def tailwind_digest_stale?(manifest_path)
    asset = fresh_load_path.find('tailwind.css')
    return false unless asset

    JSON.parse(manifest_path.read).dig('tailwind.css', 'digested_path') != asset.digested_path
  rescue JSON::ParserError
    true
  end

  def fresh_load_path
    load_path = Rails.application.assets.load_path
    load_path.cache_sweeper.execute_if_updated
    load_path.send(:clear_cache)
    load_path
  end
end
