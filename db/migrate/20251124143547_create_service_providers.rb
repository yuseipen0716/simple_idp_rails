class CreateServiceProviders < ActiveRecord::Migration[8.0]
  def change
    create_table :service_providers do |t|
      t.string :name
      t.string :issuer
      t.string :acs_url
      t.string :slo_url
      t.string :metadata_url

      t.timestamps
    end
  end
end
