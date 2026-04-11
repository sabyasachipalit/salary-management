module CountryCatalog
  COUNTRIES = {
    "AU" => { name: "Australia", currency_code: "AUD" },
    "CA" => { name: "Canada", currency_code: "CAD" },
    "DE" => { name: "Germany", currency_code: "EUR" },
    "GB" => { name: "United Kingdom", currency_code: "GBP" },
    "IN" => { name: "India", currency_code: "INR" },
    "NL" => { name: "Netherlands", currency_code: "EUR" },
    "SG" => { name: "Singapore", currency_code: "SGD" },
    "US" => { name: "United States", currency_code: "USD" }
  }.freeze

  module_function

  def all
    COUNTRIES.map do |country_code, details|
      details.merge(code: country_code)
    end
  end

  def codes
    COUNTRIES.keys
  end

  def currency_for(country_code)
    details_for(country_code)&.fetch(:currency_code)
  end

  def name_for(country_code)
    details_for(country_code)&.fetch(:name)
  end

  def details_for(country_code)
    return if country_code.blank?

    COUNTRIES[country_code.to_s.upcase]
  end
end