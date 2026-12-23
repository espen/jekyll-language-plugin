require 'spec_helper'

describe Jekyll::LanguagePlugin::Loaders::JekyllDataLoader do
  let(:english) do
    {
      'title' => 'Hello',
      'home' => { 'title' => 'Home', 'intro' => 'Welcome', 'slug' => 'start' },
      'about' => { 'slug' => 'about-us', 'title' => 'About' },
      'contact' => { 'title' => 'Contact' }
    }
  end
  let(:site) { site_with('en' => english) }
  let(:loader) { described_class.new(site) }

  it 'gets a translation by its key' do
    expect(loader.get('title', 'en')).to eq('Hello')
    expect(loader.get('home.intro', 'en')).to eq('Welcome')
    expect(loader.get(['home', 'intro'], 'en')).to eq('Welcome')
  end

  it 'gets nothing for a key there is no translation of' do
    expect(loader.get('home.missing', 'en')).to be_nil
    expect(loader.get('missing.title', 'en')).to be_nil
  end

  it 'puts slug first in a hash of translations, and keeps the rest in order' do
    expect(loader.get('home', 'en').keys).to eq(%w[slug title intro])
    expect(loader.get('about', 'en').keys).to eq(%w[slug title])
    expect(loader.get('contact', 'en').keys).to eq(%w[title])
  end

  it 'leaves the site data as it was' do
    loader.get('home', 'en')
    expect(site.data['lang']['en']['home'].keys).to eq(%w[title intro slug])
  end

  # Every {% t %} goes through here: a copy or a sort of the whole language
  # for each of them is most of the time a large site takes to build.
  it 'looks translations up in the language data itself, not in a copy' do
    expect(loader.get_language_data('en')).to equal(english)
  end

  it 'raises when the language has no data' do
    expect { loader.get('title', 'no') }.to raise_error(Jekyll::LanguagePlugin::PluginError, /language no at data\.lang\.no/)
  end

  it 'replaces the placeholders in order' do
    site.data['lang']['en']['count'] = '%% of %% left'
    expect(loader.get_with_placeholders('count', [2, 5], 'en')).to eq('2 of 5 left')
  end
end
