class AddEmployeeManagementIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :employees, [:country_code, :employment_status], name: "index_employees_on_country_and_status"
    add_index :employees, [:country_code, :department], name: "index_employees_on_country_and_department"
    add_index :employees, [:country_code, :created_at, :id], name: "index_employees_on_country_and_created_at"
  end
end