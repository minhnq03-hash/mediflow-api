# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ServiceCatalogSerializer do
  let(:service) { create(:service_catalog) }

  subject(:result) { described_class.render_as_hash(service) }

  it 'includes required fields' do
    expect(result).to include(
      id:            service.id,
      clinic_id:     service.clinic_id,
      name:          service.name,
      base_price:    service.base_price,
      duration:      service.duration,
      status:        service.status
    )
  end
end