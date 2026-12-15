# frozen_string_literal: true

module FeatureRequests
  # Ukrainian labels for FeatureRequest statuses on the reader page and (later) admin.
  module StatusHelper
    LABELS = {
      'submitted' => 'На розгляді',
      'accepted' => 'Прийнято',
      'in_progress' => 'У роботі',
      'done' => 'Зроблено',
      'declined' => 'Відхилено'
    }.freeze

    def feature_request_status_label(status)
      LABELS.fetch(status.to_s, status.to_s)
    end
  end
end
