builder = EmployeeSeedBuilder.new

puts "Resetting employees before seeding #{builder.target_count} records..."

ActiveRecord::Base.transaction do
	Employee.delete_all

	builder.each_batch do |batch|
		Employee.insert_all!(batch)
	end

	ActiveRecord::Base.connection.reset_pk_sequence!("employees")
end

puts "Seeded #{Employee.count} employees across #{CountryCatalog.codes.size} countries."
