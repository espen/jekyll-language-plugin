require 'spec_helper'

describe Jekyll::LanguagePlugin::Tags::LanguageTag do
  let(:site) do
    site_with('en' => {
      'title' => 'Hello',
      'count' => '%% of %% left',
      'home' => { 'title' => 'Home' }
    })
  end

  def render(source, page = {}, assigns = {})
    page = { 'language' => 'en' }.merge(page)
    Liquid::Template.parse(source).render!(assigns, registers: { site: site, page: page })
  end

  it 'writes the translation of a key' do
    expect(render("{% t 'title' %}")).to eq('Hello')
  end

  it 'takes the key from a variable' do
    expect(render('{% t key %}', {}, 'key' => 'title')).to eq('Hello')
  end

  it "prefers the translation in the page's subset" do
    expect(render("{% t 'title' %}", 'subset' => 'home')).to eq('Home')
    expect(render("{% t 'count': 1, 2 %}", 'subset' => 'home')).to eq('1 of 2 left')
  end

  it 'fills in the placeholders, from values and variables' do
    expect(render("{% t 'count': 2, total %}", {}, 'total' => 5)).to eq('2 of 5 left')
  end

  it 'gives the same template the values of each render' do
    template = Liquid::Template.parse("{% t 'count': used, total %}")
    registers = { site: site, page: { 'language' => 'en' } }
    expect(template.render!({ 'used' => 1, 'total' => 3 }, registers: registers)).to eq('1 of 3 left')
    expect(template.render!({ 'used' => 2, 'total' => 4 }, registers: registers)).to eq('2 of 4 left')
  end

  it 'raises for a key that has no value' do
    expect { render('{% t key %}') }.to raise_error(Liquid::SyntaxError, /Invalid language key expression: key/)
  end

  it 'raises for a placeholder that has no value' do
    expect { render("{% t 'count': 2, total %}") }.to raise_error(Liquid::SyntaxError, /Invalid parameter expression: total/)
  end

  it 'raises for a key there is no translation of' do
    expect { render("{% t 'missing' %}") }.to raise_error(Jekyll::LanguagePlugin::PluginError, /Key missing not found/)
  end
end
