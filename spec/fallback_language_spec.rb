# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Jekyll::LanguagePlugin::LanguageData do
  # Loader reset is handled by create_site_with_translations helper
  # and after(:each) cleanup in spec_helper.rb

  describe 'with fallback_language configured' do
    let(:translations) do
      {
        'en' => {
          'greeting' => 'Hello',
          'farewell' => 'Goodbye',
          'nested' => { 'message' => 'English nested' },
          'welcome' => 'Welcome, %%!'
        },
        'de' => {
          'greeting' => 'Hallo'
          # 'farewell' missing - should fall back to 'en'
          # 'nested.message' missing - should fall back
          # 'welcome' missing - should fall back
        },
        'fr' => {
          'greeting' => 'Bonjour'
          # Test third language fallback
        }
      }
    end

    let(:site) { create_site_with_translations(translations, 'fallback_language' => 'en') }
    let(:language_data) { described_class.new(site) }

    describe '#get' do
      it 'returns translation when key exists in current language' do
        expect(language_data.get('greeting', 'de')).to eq('Hallo')
      end

      it 'falls back when key is missing in current language' do
        expect(language_data.get('farewell', 'de')).to eq('Goodbye')
      end

      it 'falls back for nested keys' do
        expect(language_data.get('nested.message', 'de')).to eq('English nested')
      end

      it 'returns nil when key missing in both current and fallback language' do
        expect(language_data.get('nonexistent', 'de')).to be_nil
      end

      it 'does not fall back when already using fallback language' do
        # Key exists in 'en', so no fallback needed
        expect(language_data.get('farewell', 'en')).to eq('Goodbye')
      end

      it 'returns nil for missing key even in fallback language' do
        expect(language_data.get('nonexistent', 'en')).to be_nil
      end

      it 'works with array key format' do
        # The plugin supports array format for keys: ['nested', 'message']
        expect(language_data.get(['nested', 'message'], 'de')).to eq('English nested')
      end

      it 'falls back for any non-fallback language' do
        # French also falls back to English
        expect(language_data.get('farewell', 'fr')).to eq('Goodbye')
      end
    end

    describe '#get_with_placeholders' do
      it 'falls back with placeholder substitution' do
        expect(language_data.get_with_placeholders('welcome', ['User'], 'de')).to eq('Welcome, User!')
      end

      it 'returns nil when key missing in both languages' do
        expect(language_data.get_with_placeholders('nonexistent', ['x'], 'de')).to be_nil
      end
    end
  end

  describe 'without fallback_language configured' do
    let(:translations) do
      {
        'en' => { 'greeting' => 'Hello', 'farewell' => 'Goodbye' },
        'de' => { 'greeting' => 'Hallo' }
      }
    end

    let(:site) { create_site_with_translations(translations) }
    let(:language_data) { described_class.new(site) }

    it 'returns nil when key is missing (original behavior preserved)' do
      expect(language_data.get('farewell', 'de')).to be_nil
    end

    it 'returns translation when key exists' do
      expect(language_data.get('greeting', 'de')).to eq('Hallo')
    end
  end

  describe 'edge cases' do
    context 'when fallback language equals current language' do
      let(:translations) do
        {
          'en' => { 'greeting' => 'Hello' },
          'de' => {}
        }
      end
      let(:site) { create_site_with_translations(translations, 'fallback_language' => 'de') }
      let(:language_data) { described_class.new(site) }

      it 'does not attempt fallback (avoids infinite loop)' do
        # Requesting 'de' with fallback='de' should not recurse
        expect(language_data.get('greeting', 'de')).to be_nil
      end
    end

    context 'when fallback language data does not exist' do
      let(:translations) do
        {
          'en' => { 'greeting' => 'Hello' },
          'de' => {}
        }
      end
      let(:site) { create_site_with_translations(translations, 'fallback_language' => 'fr') }
      let(:language_data) { described_class.new(site) }

      it 'raises PluginError for missing fallback language data' do
        # JekyllDataLoader.get_language_data raises when language data path invalid
        expect { language_data.get('greeting', 'de') }.to raise_error(Jekyll::LanguagePlugin::PluginError)
      end
    end

    context 'when fallback language is empty string' do
      let(:translations) do
        {
          'en' => { 'greeting' => 'Hello' },
          'de' => {}
        }
      end
      let(:site) { create_site_with_translations(translations, 'fallback_language' => '') }
      let(:language_data) { described_class.new(site) }

      it 'treats empty string as no fallback configured' do
        expect(language_data.get('greeting', 'de')).to be_nil
      end
    end

    context 'when fallback_language is nil' do
      let(:translations) do
        {
          'en' => { 'greeting' => 'Hello' },
          'de' => {}
        }
      end
      let(:site) { create_site_with_translations(translations) } # no fallback_language config
      let(:language_data) { described_class.new(site) }

      it 'returns nil for fallback_language' do
        expect(language_data.fallback_language).to be_nil
      end
    end
  end

  describe '#fallback_language' do
    let(:translations) { { 'en' => {}, 'de' => {} } }

    it 'returns configured fallback language' do
      site = create_site_with_translations(translations, 'fallback_language' => 'en')
      language_data = described_class.new(site)
      expect(language_data.fallback_language).to eq('en')
    end

    it 'returns nil when not configured' do
      site = create_site_with_translations(translations)
      language_data = described_class.new(site)
      expect(language_data.fallback_language).to be_nil
    end
  end
end
