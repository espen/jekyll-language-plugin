# Frozen-string-literal: true
# Encoding: utf-8

module Jekyll
  module LanguagePlugin
    module Loaders
      class JekyllDataLoader < BaseLoader
        def initialize(site)
          super
        end

        def get(key, language)
          key = resolve_dot_notation(key)

          data = get_language_data(language)
          slug_first(traverse_hash(data, key))
        end

        # Every translation is looked up in this hash, so it is handed over
        # as it is: no copy and no sorting.
        def get_language_data(language)
          root, *key = language_data_path(language)

          obj = traverse_hash(site.send(root), key)
          raise Jekyll::LanguagePlugin::PluginError.new("Invalid language data configuration. Cannot retrieve data for language #{language} at #{language_data_path(language).join('.')}") if obj.nil?
          obj
        end

        def language_data_path(language)
          @language_data ||= site.config['language_data'].to_s || 'data.lang.%%'
          @language_data_paths ||= {}
          @language_data_paths[language] ||= resolve_dot_notation(@language_data.gsub("%%", language)).freeze
        end
      end
    end
  end
end

Jekyll::LanguagePlugin.register_loader(Jekyll::LanguagePlugin::Loaders::JekyllDataLoader)
