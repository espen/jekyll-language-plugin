# frozen_string_literal: true

require 'bundler/setup'
require 'jekyll'
require 'jekyll-language-plugin'
require 'fileutils'

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  # Create fixtures directory before test run
  config.before(:suite) do
    fixtures_dir = File.expand_path('fixtures', __dir__)
    FileUtils.mkdir_p(fixtures_dir)
    # Create minimal _config.yml for Jekyll
    File.write(File.join(fixtures_dir, '_config.yml'), '')
  end

  # Clean up loaders after each test to avoid state leakage
  config.after(:each) do
    Jekyll::LanguagePlugin::LanguageData.instance_variable_set(:@loaders, nil)
  end
end

# Helper to create a minimal Jekyll site with language data
# Note: This only registers JekyllDataLoader for predictable test behavior.
# The BuiltinDataLoader provides date translations from data/lang/*.yml and
# is not needed for testing the fallback feature.
def create_site_with_translations(translations, config_overrides = {})
  fixtures_dir = File.expand_path('fixtures', File.dirname(__FILE__))

  # Reset loaders and only register JekyllDataLoader for test isolation
  Jekyll::LanguagePlugin::LanguageData.instance_variable_set(:@loaders, nil)
  Jekyll::LanguagePlugin.register_loader(Jekyll::LanguagePlugin::Loaders::JekyllDataLoader)

  config = Jekyll.configuration({
    'source' => fixtures_dir,
    'destination' => File.join(fixtures_dir, '_site'),
    'language_data' => 'data.lang.%%',
    'skip_config_files' => true,
    'quiet' => true  # Suppress Jekyll output during tests
  }.merge(config_overrides))

  site = Jekyll::Site.new(config)
  site.data['lang'] = translations
  site
end
