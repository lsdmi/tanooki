# frozen_string_literal: true

module Attachments
  # Processes a representation, then sends public variants to the first-party CDN.
  module PublicCdnRepresentationRedirect
    def show
      expires_in ActiveStorage.service_urls_expire_in
      redirect_to Attachments::PublicCdn.representation_redirect_url(
        @representation, disposition: params[:disposition]
      ), allow_other_host: true
    end
  end
end
