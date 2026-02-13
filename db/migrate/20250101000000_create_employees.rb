class CreateEmployees < ActiveRecord::Migration[7.1]
  def change
    create_table :employees do |t|
      t.string :username, null: false, index: { unique: true }
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :middle_name
      t.string :full_name
      t.date :birth_date
      t.string :email, null: false
      t.string :phone
      t.string :mobile_phone
      t.string :position
      t.string :department
      t.string :company
      t.date :hire_date
      t.date :fire_date
      t.boolean :active, default: true
      t.string :distinguished_name
      t.datetime :last_sync_at
      t.datetime :last_sign_in_at
      t.timestamps
    end
    
    add_index :employees, :email
    add_index :employees, :department
    add_index :employees, :position
  end
end
