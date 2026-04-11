module Api
  module V1
    class SalaryInsightsController < ApplicationController
      def show
        country_code = params.require(:country_code).to_s.upcase

        unless CountryCatalog.details_for(country_code)
          return render json: {
            error: "validation_failed",
            messages: ["Country code is not supported"]
          }, status: :unprocessable_entity
        end

        render json: {
          data: SalaryInsightsCalculator.new(
            country_code: country_code,
            job_title: params[:job_title]
          ).call
        }
      end
    end
  end
end