class ApplicationController < ActionController::API
	rescue_from ActionController::ParameterMissing, with: :render_parameter_missing
	rescue_from ActiveRecord::RecordNotFound, with: :render_record_not_found

	private

	def render_parameter_missing(error)
		render json: { error: "invalid_request", message: error.message }, status: :unprocessable_entity
	end

	def render_record_not_found
		render json: { error: "not_found", message: "The requested resource could not be found." }, status: :not_found
	end
end
