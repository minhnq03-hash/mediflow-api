# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationMailer, type: :mailer do
  it 'có default from email đúng' do
    expect(described_class.default[:from]).to eq('minhnq03@ominext.com')
  end

  it 'dùng mailer layout' do
    expect(described_class._layout).to eq('mailer')
  end
end