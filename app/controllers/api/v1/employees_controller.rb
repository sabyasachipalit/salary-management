module Api
  module V1
    class EmployeesController < ApplicationController
      def index
        employees = Employee.filtered(filter_params)
        total_count = employees.count
        paginated_employees = employees.ordered.limit(per_page).offset(offset)

        render json: {
          data: paginated_employees.map(&:as_api_response),
          meta: {
            page: page,
            per_page: per_page,
            total_count: total_count,
            total_pages: (total_count.to_f / per_page).ceil
          }
        }
      end

      def show
        render json: { data: employee.as_api_response }
      end

      def create
        new_employee = Employee.new(employee_params)

        if new_employee.save
          render json: { data: new_employee.as_api_response }, status: :created
        else
          render_validation_errors(new_employee)
        end
      end

      def update
        if employee.update(employee_params)
          render json: { data: employee.as_api_response }
        else
          render_validation_errors(employee)
        end
      end

      def destroy
        employee.destroy!
        head :no_content
      end

      private

      def employee
        @employee ||= Employee.find(params[:id])
      end

      def employee_params
        employee_payload = params[:employee].present? ? params.require(:employee) : params

        employee_payload.permit(
          :full_name,
          :email,
          :job_title,
          :department,
          :country_code,
          :annual_salary,
          :employment_status,
          :hired_on
        )
      end

      def filter_params
        params.permit(:query, :country_code, :job_title, :department, :employment_status)
      end

      def page
        requested_page = params.fetch(:page, 1).to_i
        requested_page.positive? ? requested_page : 1
      end

      def per_page
        requested_page_size = params.fetch(:per_page, 25).to_i
        return 25 unless requested_page_size.positive?

        [requested_page_size, 100].min
      end

      def offset
        (page - 1) * per_page
      end

      def render_validation_errors(record)
        render json: {
          error: "validation_failed",
          messages: record.errors.full_messages
        }, status: :unprocessable_entity
      end
    end
  end
end