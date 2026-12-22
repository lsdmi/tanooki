# frozen_string_literal: true

Rails.application.config.to_prepare do
  ActiveStorage::Blobs::RedirectController.prepend(Attachments::PublicCdnBlobRedirect)
  ActiveStorage::Representations::RedirectController.prepend(Attachments::PublicCdnRepresentationRedirect)
end
