# frozen_string_literal: true

# Pin npm packages by running ./bin/importmap

pin 'application', preload: true
pin 'pwa', preload: true
pin 'turbo_transitions', preload: true
pin 'turbo_cache_hooks', preload: true
pin 'flash_toast', preload: false
pin 'paragraph_report_marks', preload: false
pin 'slim_select_lifecycle', preload: false
pin 'fiction_tag_name', preload: false
pin 'adult_content_disclaimer', preload: false
pin '@hotwired/turbo-rails', to: 'turbo.min.js', preload: true
pin '@hotwired/stimulus', to: 'stimulus.min.js', preload: true
pin '@hotwired/stimulus-loading', to: 'stimulus-loading.js', preload: true
# Flowbite 3.1.2 Turbo build — vendor/javascript/flowbite.turbo.min.js
pin 'flowbite', to: 'flowbite.turbo.min.js', preload: true
pin_all_from 'app/javascript/controllers', under: 'controllers', preload: false
pin 'controllers/chapters_accordion_controller', preload: false
pin 'controllers/note_reference_controller', preload: false
pin 'controllers/sweet_alert_controller', preload: false
pin 'slim-select', to: 'https://cdnjs.cloudflare.com/ajax/libs/slim-select/2.8.2/slimselect.es.min.js',
                   preload: false
pin 'sweetalert2', to: 'https://ga.jspm.io/npm:sweetalert2@11.14.0/dist/sweetalert2.all.min.js',
                   preload: false
pin '@rails/actioncable', to: 'actioncable.esm.js', preload: false
pin_all_from 'app/javascript/channels', under: 'channels', preload: false

# Explicit pins for Action Cable files
pin 'channels/consumer', preload: false
pin 'channels/chat_channel', preload: false
pin 'channels/index', preload: false

# Translation request Stimulus helpers
pin_all_from 'app/javascript/translation_requests', under: 'translation_requests', preload: false
pin 'reader_preferences', preload: false
pin 'reading_resume', preload: false
pin 'reading_progress_rules', preload: false
pin 'guest_reading', preload: false
pin 'guest_reading_store', preload: false
pin 'safe_logo_src', preload: false
pin 'mode_toggler', preload: false
pin 'adblock_detect', preload: false
pin 'adblock_early', preload: true
pin 'cookie_consent', preload: false
pin 'search_analytics', preload: false
pin 'adsense_turbo', preload: false
pin 'font_toggler', preload: false

# Chapter schedule date (UA calendar; native type=date is OS-locale bound)
pin 'flatpickr', to: 'https://esm.sh/flatpickr@4.6.13', preload: false
