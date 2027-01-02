# frozen_string_literal: true

module Studio
  # Folded-paper facets for the public AI-translation mark: a robot head.
  module OrigamiBotIconPaths
    FACETS = [
      { d: 'M12 0.8 L14.4 3.1 L12 5.4 L9.6 3.1 Z' },
      { d: 'M11.15 5.1 H12.85 V6.8 H11.15 Z', opacity: '0.7' },
      { d: 'M2.2 9.4 H5.3 V13.6 H2.2 Z', opacity: '0.55' },
      { d: 'M18.7 9.4 H21.8 V13.6 H18.7 Z', opacity: '0.55' },
      { d: 'M5.3 5.6 H12 V18.6 H5.3 Z M9 8.8 L11.3 11.2 L9 13.6 L6.7 11.2 Z M9.1 15 H12 V16.6 H9.1 Z',
        opacity: '0.72', fill_rule: 'evenodd' },
      { d: 'M12 5.6 H18.7 V18.6 H12 Z M15 8.8 L17.3 11.2 L15 13.6 L12.8 11.2 Z M12 15 H14.9 V16.6 H12 Z',
        fill_rule: 'evenodd' },
      { d: 'M14.2 5.6 L18.7 5.6 L18.7 9.2 Z', opacity: '0.5' }
    ].freeze
  end
end
