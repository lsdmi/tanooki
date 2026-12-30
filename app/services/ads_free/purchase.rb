# frozen_string_literal: true

module AdsFree
  # Spends one Baka credit and extends the prepaid ads-free pass by twelve months.
  # An active membership already hides ads, so subscribers cannot buy the pass.
  class Purchase
    Result = Data.define(:ok, :ads_free_until, :error)
    DURATION = 12.months
    NO_CREDIT = 'Немає кредитів Баки. Підтримайте проєкт на BuyMeACoffee або відкрийте Магазин у Студії.'
    MEMBERSHIP = 'Реклама вже вимкнена підпискою.'

    def self.call(user:)
      new(user:).call
    end

    def initialize(user:)
      @user = user
    end

    def call
      return failure(NO_CREDIT) if @user.blank?

      @user.with_lock { purchase_under_lock }
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.to_sentence)
    end

    private

    def purchase_under_lock
      @user.reload
      return failure(MEMBERSHIP) if Access.membership?(@user)
      return failure(NO_CREDIT) if @user.site_credits < 1

      previous = @user.ads_free_until
      @user.update!(ads_free_until: pass_end_from(previous))
      spend_or_rollback!(previous)
    end

    def pass_end_from(previous)
      start_from = previous.present? && previous > Time.current ? previous : Time.current
      start_from + DURATION
    end

    def spend_or_rollback!(previous)
      spent = SiteCredits::Apply.call(
        user: @user, delta: -1, reason: 'spend_ads_free', already_locked: true
      )
      return success if spent.ok

      @user.update!(ads_free_until: previous)
      failure(NO_CREDIT)
    end

    def success
      Result.new(ok: true, ads_free_until: @user.ads_free_until, error: nil)
    end

    def failure(message)
      Result.new(ok: false, ads_free_until: @user&.ads_free_until, error: message)
    end
  end
end
