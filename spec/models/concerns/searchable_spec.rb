# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Searchable, type: :model do
  # ─── Module structure ───────────────────────────────────────────────
  describe 'module structure' do
    it 'là một ActiveSupport::Concern' do
      expect(described_class).to be_a(Module)
      expect(described_class.ancestors).to include(ActiveSupport::Concern)
    end
  end

  # ─── Khi được include vào model ─────────────────────────────────────
  describe 'khi include vào model' do
    let(:model_class) do
      Class.new(ApplicationRecord) do
        self.table_name = 'users'
        include Searchable

        def self.name
          'User'
        end
      end
    end

    it 'include PgSearch::Model vào model' do
      expect(model_class.ancestors).to include(PgSearch::Model)
    end

    it 'respond_to pg_search_scope' do
      expect(model_class).to respond_to(:pg_search_scope)
    end
  end
end  