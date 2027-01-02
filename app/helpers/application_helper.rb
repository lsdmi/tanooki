# frozen_string_literal: true

# Rails global helper entry point; composes namespaced view helpers.
module ApplicationHelper
  PRODUCTION_URL = Meta::CanonicalUrlHelper::PRODUCTION_URL

  include Attachments::PublicUrlHelper
  include Pagination::PagyHelper
  include Chapters::CommentsDrawerHelper
  include Chapters::ReaderBottomHelper
  include Comments::PresentationHelper
  include Contests::PagesHelper
  include AnnualAwards::NavHelper
  include Notifications::NavBadgeHelper
  include Pokemons::AnalyticsHelper
  include Pokemons::StudioPanesHelper
  include Studio::EpubExportsHelper
  include Studio::InboxTimelineHelper
  include Studio::MenuHelper
  include AiTranslationMarkers::StudioHelper
  include AiTranslationMarkers::PublicHelper
  include ExternalUrls::UrlsHelper
  include FeatureRequests::StatusHelper
  include SiteCredits::DisplayHelper
  include Audiobooks::VisibilityHelper
  include AdsFree::ShopHelper

  include Fictions::FormattingHelper

  include Fictions::CatalogRailHelper
  include Fictions::HotNoveltyHelper
  include Fictions::IndexNavigationHubHelper
  include Fictions::ShowcaseKitUrlsHelper
  include Fictions::TagFieldHelper
  include Fictions::WholeEpubHelper
  include Layout::Helper
  include Meta::CanonicalUrlHelper
  include Meta::CoverUrlsHelper
  include Meta::TagsHelper
  include Root::PrefooterHelper
  include Root::RecentlyUpdatedHelper
  include Root::TalesHelper
  include Root::VideosHelper
  include StructuredData::JsonLdHelper
  include Ui::ComponentHelper
  include Ui::StrokeIconHelper
end
