class FixClinicsStatusDefault < ActiveRecord::Migration[8.1]
  def change
    change_column_default :clinics, :status, from: nil, to: 0
    change_column_null :clinics, :status, false, 0
  end
end