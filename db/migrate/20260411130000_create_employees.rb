class CreateEmployees < ActiveRecord::Migration[8.1]
  def change
    create_table :employees do |table|
      table.string :employee_code, null: false
      table.string :full_name, null: false
      table.string :email, null: false
      table.string :job_title, null: false
      table.string :department, null: false
      table.string :country_code, limit: 2, null: false
      table.decimal :annual_salary, precision: 12, scale: 2, null: false
      table.string :employment_status, null: false, default: "active"
      table.date :hired_on, null: false
      table.timestamps
    end

    add_index :employees, :employee_code, unique: true
    add_index :employees, :country_code
    add_index :employees, :employment_status
    add_index :employees, [:country_code, :job_title]
    add_index :employees, :department
    add_index :employees, "LOWER(email)", unique: true, name: "index_employees_on_lower_email"
  end
end