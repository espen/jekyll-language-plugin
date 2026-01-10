# Frozen-string-literal: true
# Encoding: utf-8

module Jekyll
  module LanguagePlugin
    class LanguageData
      attr_reader :site, :language

      def initialize(site)
        @site = site
        @l_inst_ary = Array.new
      end

      def fallback_language
        @site.config['fallback_language']
      end

      def get(key, language)
        result = inject_loader(language) do |loader|
          loader.get(key, language)
        end

        if result.nil? && should_fallback?(language)
          result = inject_loader(fallback_language) do |loader|
            loader.get(key, fallback_language)
          end
        end

        result
      end

      def get_with_placeholders(key, tokens, language)
        result = inject_loader(language) do |loader|
          loader.get_with_placeholders(key, tokens, language)
        end

        if result.nil? && should_fallback?(language)
          result = inject_loader(fallback_language) do |loader|
            loader.get_with_placeholders(key, tokens, fallback_language)
          end
        end

        result
      end

      def inject_loader(language)
        self.class.loaders.inject(nil) do |result, loader|
          unless l_inst = @l_inst_ary.detect { |l| l.is_a?(loader) }
            l_inst = loader.new(@site)
            @l_inst_ary.push(l_inst)
          end

          l_inst.load(language) unless l_inst.loaded?(language)
          result = yield l_inst
          break result unless result.nil?
        end
      end

      class << self
        def loaders
          @loaders ||= []
        end

        def register_loader(loader)
          loaders.push(loader)
        end
      end

      private

      def should_fallback?(language)
        # Only fallback if:
        # 1. fallback_language is configured (not nil)
        # 2. fallback_language is not empty string
        # 3. current language is different from fallback language (avoid infinite loop)
        fb = fallback_language
        fb && !fb.to_s.empty? && language != fb
      end
    end
  end
end
