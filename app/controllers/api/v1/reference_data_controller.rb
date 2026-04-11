module Api
  module V1
    class ReferenceDataController < ApplicationController
      def countries
        render json: {
          data: CountryCatalog.all
        }
      end
    end
  end
end