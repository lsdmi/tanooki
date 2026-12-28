# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class ElevenLabsTtsTest < ActiveSupport::TestCase
    test 'tests refuse a live tts call even when a key is present' do
      with_api_key('not-a-real-key') do
        Net::HTTP.stub(:start, ->(*) { flunk('ElevenLabs request') }) do
          error = assert_raises(ElevenLabsTts::Error) { ElevenLabsTts.call('Текст.') }
          assert_match(/local generate/, error.message)
        end
      end
    end

    test 'missing api key raises before any request in local generate' do
      with_api_key('') do
        Rails.stub(:env, ActiveSupport::StringInquirer.new('development')) do
          Net::HTTP.stub(:start, ->(*) { flunk('ElevenLabs request') }) do
            error = assert_raises(ElevenLabsTts::Error) { ElevenLabsTts.call('Текст.') }
            assert_match(/missing/, error.message)
          end
        end
      end
    end

    test 'production refuses a live tts call' do
      with_api_key('not-a-real-key') do
        Rails.stub(:env, ActiveSupport::StringInquirer.new('production')) do
          Net::HTTP.stub(:start, ->(*) { flunk('ElevenLabs request') }) do
            error = assert_raises(ElevenLabsTts::Error) { ElevenLabsTts.call('Текст.') }
            assert_match(/local generate/, error.message)
          end
        end
      end
    end

    private

    def with_api_key(value)
      previous = ENV.fetch('AUDIOBOOKS_TTS_API_KEY', nil)
      ENV['AUDIOBOOKS_TTS_API_KEY'] = value
      yield
    ensure
      if previous
        ENV['AUDIOBOOKS_TTS_API_KEY'] = previous
      else
        ENV.delete('AUDIOBOOKS_TTS_API_KEY')
      end
    end
  end
end
