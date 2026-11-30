#!/usr/bin/env ruby
# frozen_string_literal: true

require 'rspec'

load File.expand_path('mdclip', __dir__)

RSpec.describe MdClip do
  def convert(md) = described_class.convert(md)

  it 'keeps curly apostrophes intact (no mojibake)' do
    r = convert("Here’s the “list.”\n")
    expect(r.plain).to include('Here’s the “list.”')
    expect(r.html).to include('Here’s')
    expect(r.problems).to be_empty
  end

  it 'separates a list from the bold heading right above it' do
    r = convert("**Racing**\n7. Countdown lights.\n8. Leaderboard.\n")
    expect(r.html).to include('<strong>Racing</strong></p>')
    expect(r.html).to include('<ol start="7"')
    expect(r.html.scan('<li>').size).to eq 2
    expect(r.problems).to be_empty
  end

  it 'keeps list numbering across groups' do
    md = "**A**\n1. one\n2. two\n\n**B**\n3. three\n\n**C**\n4. four\n"
    r = convert(md)
    expect(r.html.scan(/<ol[^>]*>/).map { _1[/start="(\d+)"/, 1] }).to eq [nil, '3', '4']
    expect(r.problems).to be_empty
  end

  it 'keeps a single newline as a line break (sign-off)' do
    r = convert("Thanks,\nAnthony\n")
    expect(r.html).to include("Thanks,<br />\nAnthony")
    expect(r.plain.lines.map(&:strip)).to include('Thanks,', 'Anthony')
    expect(r.problems).to be_empty
  end

  it 'pulls out the Subject line' do
    r = convert("Subject: RCC: M1 checklist\n\nHi all,\n")
    expect(r.subject).to eq 'RCC: M1 checklist'
    expect(r.plain).not_to include('Subject')
  end

  describe 'checks' do
    it 'flags garbled characters' do
      expect(described_class.check('x', '<p>Hereâ€™s</p>', 'Hereâ€™s')).to include(/garbled/)
    end

    it 'flags lists merged into a paragraph' do
      source = "**Racing**\n7. a\n8. b\n"
      html = '<p><strong>Racing</strong> 7. a 8. b</p>'
      expect(described_class.check(source, html, 'Racing 7. a 8. b').join).to match(/list items/)
    end

    it 'flags joined lines' do
      expect(described_class.check("Thanks,\nAnthony\n", '<p>Thanks, Anthony</p>', 'Thanks, Anthony'))
        .to include(/lines joined/)
    end
  end

  it 'passes on the real M1 checklist draft, if present' do
    path = File.expand_path('~/Documents/dev/afx/tmp/m1-checklist.md')
    skip 'draft not present' unless File.exist?(path)
    r = convert(File.read(path, encoding: 'UTF-8'))
    expect(r.problems).to be_empty
  end
end
