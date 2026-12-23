require 'jekyll'
require 'jekyll-language-plugin'

Jekyll.logger.log_level = :error

module SpecSite
  # A site that has been reset but not read, with `lang` as its language data
  def site_with(lang, config = {})
    site = Jekyll::Site.new(Jekyll.configuration({
      'source' => File.expand_path('fixtures', __dir__),
      'language_data' => 'data.lang.%%'
    }.merge(config)))
    site.data = { 'lang' => lang }
    site
  end
end

RSpec.configure do |config|
  config.include SpecSite
end
