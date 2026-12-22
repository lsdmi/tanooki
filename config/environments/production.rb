# frozen_string_literal: true

require 'active_support/core_ext/integer/time'

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.enable_reloading = false

  # Eager load code on boot for better performance and memory savings (ignored by Rake tasks).
  config.eager_load = true

  # Full error reports are disabled.
  config.consider_all_requests_local = false

  # Turn on fragment caching in view templates.
  config.action_controller.perform_caching = true

  # Cache assets for far-future expiry since they are all digest stamped.
  config.public_file_server.headers = { 'cache-control' => "public, max-age=#{1.year.to_i}" }

  # App host for url_for / Active Storage (must stay baka.in.ua, not the Spaces CDN).
  config.action_controller.default_url_options = { host: 'baka.in.ua', protocol: 'https' }

  cdn_host = PlatformConfig::ASSET_CDN_HOST
  config.asset_host = proc do |source, _request|
    next unless source

    path = source.start_with?('/') ? source : "/#{source}"
    next unless path.start_with?('/assets/')
    next if path.match?(/\.js(?:\.map)?(?:\?|#|$)/i)

    cdn_host
  end

  # Store uploaded files on the local file system (see config/storage.yml for options).
  config.active_storage.service = :digitalocean
  config.x.chapter_images.service = :digitalocean_chapter_images
  config.x.chapter_images.cdn_host = cdn_host
  config.x.public_images.service = :digitalocean_images
  config.x.public_images.cdn_host = cdn_host

  # Mount Action Cable outside main process or domain.
  # config.action_cable.mount_path = nil
  config.action_cable.url = 'wss://baka.in.ua/cable'
  config.action_cable.allowed_request_origins = [
    'https://baka.in.ua',
    %r{https://baka\.in\.ua.*}
  ]

  # Assume all access to the app is happening through a SSL-terminating reverse proxy.
  config.assume_ssl = true

  # Force all access to the app over SSL, use Strict-Transport-Security, and use secure cookies.
  config.force_ssl = true

  # Skip http-to-https redirect for the default health check endpoint.
  # config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }

  # Log to STDOUT with the current request id as a default log tag.
  config.log_tags = [:request_id]
  config.logger   = ActiveSupport::TaggedLogging.logger($stdout)

  # Change to "debug" to log everything (including potentially personally-identifiable information!)
  config.log_level = ENV.fetch('RAILS_LOG_LEVEL', 'info')

  # Prevent health checks from clogging up the logs.
  config.silence_healthcheck_path = '/up'

  # Don't log any deprecations.
  config.active_support.report_deprecations = false

  # Replace the default in-process memory cache store with a durable alternative.
  config.cache_store = :solid_cache_store

  # Durable job queue in MySQL (same DB as the app; see db/migrate/*_create_solid_queue_tables.rb).
  config.active_job.queue_adapter = :solid_queue

  # Ignore bad email addresses and do not raise email delivery errors.
  # Set this to true and configure the email server for immediate delivery to raise delivery errors.
  # config.action_mailer.raise_delivery_errors = false

  # Set host to be used by links generated in mailer templates.
  config.action_mailer.default_url_options = { host: 'baka.in.ua' }
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.smtp_settings = {
    address: 'smtp.zoho.com',
    port: 587,
    enable_starttls_auto: true,
    user_name: 'support@baka.in.ua',
    password: ENV.fetch('MAILER_PASSWORD'),
    authentication: 'login',
    domain: 'baka.in.ua',
    open_timeout: 10,
    read_timeout: 20
  }

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  config.i18n.fallbacks = true

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false

  # Only use :id for inspections in production.
  config.active_record.attributes_for_inspect = [:id]

  # Tag each SQL statement with the controller and action or job that ran it. MySQL drops comments when grouping
  # digests and keeps them in query_sample_text, which it cuts at 1024 bytes, so the comment goes first.
  config.active_record.query_log_tags_enabled = true
  config.active_record.query_log_tags = %i[controller action job]
  config.active_record.query_log_tags_prepend_comment = true
  config.active_record.cache_query_log_tags = true

  # Prefer platform env (Render/DO); fall back to credentials for local `bin/prod-db runner`.
  config.secret_key_base = ENV['SECRET_KEY_BASE'].presence || Rails.application.credentials.secret_key_base

  # Enable DNS rebinding protection and other `Host` header attacks.
  # config.hosts = [
  #   "example.com",     # Allow requests from example.com
  #   /.*\.example\.com/ # Allow requests from subdomains like `www.example.com`
  # ]
  #
  # Skip DNS rebinding protection for the default health check endpoint.
  # config.host_authorization = { exclude: ->(request) { request.path == "/up" } }
end
