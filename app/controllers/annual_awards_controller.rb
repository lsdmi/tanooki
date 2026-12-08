# frozen_string_literal: true

# «Підсумки року». Public and cacheless: a closed year reads its snapshot row, and an open year answers 404.
class AnnualAwardsController < ApplicationController
  def show
    summary = AnnualAwards::Page.call(year: params[:year])
    return head :not_found unless summary

    @annual_awards_year = summary['year']
    @awards = AnnualAwards::PagePresenter.new(summary, blur_adult: !current_user&.adult_content_acknowledged?)
  end
end
