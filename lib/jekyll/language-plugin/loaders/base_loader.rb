# Frozen-string-literal: true
# Encoding: utf-8

module Jekyll
  module LanguagePlugin
    module Loaders
      class BaseLoader
        attr_reader :site

        def initialize(site)
          @site = site
          @is_loaded = false
        end

        def loaded?(language)
          true
        end

        def load(language)
          true
        end

        def get(key, language)
          nil
        end

        def get_with_placeholders(key, tokens, language)
          res = get(key, language)
          return nil if res.nil?
          res.gsub(/%%/).with_index { |m, i| tokens[i] || m }
        end

        def traverse_hash(hash, keys)
          for key in keys
            return hash unless hash.is_a?(Hash)
            return nil unless hash.key?(key)
            hash = hash[key]
          end
          hash
        end

        # A hash of translations becomes URL placeholders (t.slug, t.title),
        # and the parser needs slug to be the first of them.
        def slug_first(value)
          return value unless value.is_a?(Hash) && value.key?('slug')
          return value if value.first[0] == 'slug'
          { 'slug' => value['slug'] }.merge(value)
        end

        def resolve_dot_notation(keys)
          return keys.split('.') if keys.is_a?(String)
          return [] if !keys.is_a?(Enumerable)

          keys.flat_map do |key|
            resolve_dot_notation(key)
          end
        end
      end
    end
  end
end
