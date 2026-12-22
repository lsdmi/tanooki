# frozen_string_literal: true

module Attachments
  # Sends public image blob redirects to the first-party CDN.
  module PublicCdnBlobRedirect
    def show
      expires_in ActiveStorage.service_urls_expire_in
      redirect_to Attachments::PublicCdn.blob_redirect_url(@blob, disposition: params[:disposition]),
                  allow_other_host: true
    end
  end
end
