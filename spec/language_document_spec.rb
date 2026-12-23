require 'spec_helper'

describe Jekyll::LanguageDocument do
  let(:lang) do
    {
      'en' => { 'widget' => { 'name' => 'Widget', 'slug' => 'booking-widget', 'slug_long' => 'the-booking-widget' } },
      'no' => { 'widget' => { 'name' => 'Widget', 'slug' => ' ' } }
    }
  end

  def document(permalink, language = 'en')
    site = site_with(lang, 'collections' => { 'things' => { 'output' => true, 'permalink' => permalink } })
    collection = site.collections['things']
    path = File.join(site.source, '_things', 'widget.html')
    document = described_class.new(path, site: site, collection: collection)
    document.read
    document.data['language'] = language
    document
  end

  it 'puts the language first in the URL' do
    expect(document('/:collection/:name/').url).to eq('/en/things/widget/')
  end

  it 'fills in a translation named in the URL' do
    expect(document('/:t.slug/').url).to eq('/en/booking-widget/')
  end

  it 'fills in translations beside the placeholders Jekyll has' do
    expect(document('/:collection/:t.slug/:name:output_ext').url).to eq('/en/things/booking-widget/widget.html')
  end

  it 'tells a translation from a longer one that starts the same' do
    expect(document('/:t.slug/:t.slug_long/').url).to eq('/en/booking-widget/the-booking-widget/')
  end

  it 'raises when the language has no translation for the URL' do
    expect { document('/:t.slug/', 'no').url }.to raise_error(Jekyll::Errors::FatalException, /widget\.html \(no\): no translation of widget\.slug/)
    expect { document('/:t.missing/').url }.to raise_error(Jekyll::Errors::FatalException, /no translation of widget\.missing/)
  end
end
