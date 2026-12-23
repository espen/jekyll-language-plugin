# Frozen-string-literal: true
# Encoding: utf-8

module Jekyll
  class LanguageDocument < Document
    include LanguageProperties

    alias_method :url_template_orig, :url_template
    alias_method :url_placeholders_orig, :url_placeholders

    def url_template
      return "/:language" + url_template_orig if !language.nil?
      url_template_orig
    end

    # A drop cannot answer for a dotted name such as :t.slug, so a URL with
    # translations in it is made from a hash, as a page's is.
    def url_placeholders
      @url_placeholders ||= begin
        drop = Drops::LanguageUrlDrop.new(self)
        keys = translation_keys_in_url
        keys.empty? ? drop : drop.to_h.merge(url_translations(keys))
      end
    end

    private

    # The translations a URL names, the longest first: :t.slug must not be
    # filled in where the URL says :t.slug_long
    def translation_keys_in_url
      [url_template, data['permalink']].join.scan(/:t\.([\w-]+)/).flatten.uniq.sort_by { |key| -key.length }
    end

    def url_translations(keys)
      language_data = @site.languageData ||= LanguagePlugin::LanguageData.new(@site)
      translations = (language_data.get(subset, language) unless language.nil? || subset.nil?) || {}

      keys.map do |key|
        value = translations[key]
        # A URL with a part missing is another page's URL, or the language's
        # front page: better no site than that
        if value.is_a?(Enumerable) || value.to_s.strip.empty?
          raise Errors::FatalException, "#{relative_path} (#{language}): no translation of #{subset}.#{key}, which its URL #{url_template} needs"
        end
        ["t.#{key}", value.to_s]
      end.to_h
    end
  end
end
