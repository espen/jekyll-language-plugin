# Frozen-string-literal: true
# Encoding: utf-8

module Jekyll
  module LanguagePlugin
    module Tags
      class LanguageTag < Liquid::Tag
        def initialize(tag_name, markup, tokens)
          super
          p = Liquid::Parser.new(markup)
          @key_markup = p.expression
          @key = Liquid::Expression.parse(@key_markup)

          @params = Array.new
          if p.consume?(:colon)
            loop do
              exp = p.expression
              @params.push([exp, Liquid::Expression.parse(exp)])
              break if !p.consume?(:comma)
            end
          end
        end

        def render(context)
          key = context.evaluate(@key)
          raise Liquid::SyntaxError.new("Invalid language key expression: #{@key_markup}") if key.nil?

          tokens = @params.map do |exp, param|
            token = context.evaluate(param)
            raise Liquid::SyntaxError.new("Invalid parameter expression: #{exp}") if token.nil?
            token
          end

          Jekyll::LanguagePlugin::LiquidContext.get_language_string(context, key, tokens)
        end
      end
    end
  end
end

Liquid::Template.register_tag('t', Jekyll::LanguagePlugin::Tags::LanguageTag)
