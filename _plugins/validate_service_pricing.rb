# Stop publication if the service pages cannot supply complete USD prices.
# Keep validation outside Liquid, which can otherwise render errors as text.
module ServicePricing
  def self.validate!(price, currency, source)
    valid_amount = (price.is_a?(Integer) || price.is_a?(String)) &&
      /\A(?:[1-9]\d*|[1-9]\d{0,2}(?:,\d{3})+)\z/.match?(price.to_s)

    return if valid_amount && currency == "USD"

    raise Jekyll::Errors::FatalException,
          "Invalid service pricing in #{source}: expected a positive whole-dollar " \
          "price and USD currency; got #{price.inspect} and #{currency.inspect}."
  end
end

Jekyll::Hooks.register :site, :pre_render do |site|
  pages = %w[/advisory-sessions/ /fix-it-fast/ /sentinel/ /masterclasses/].map do |url|
    page = site.pages.find { |candidate| candidate.url == url }
    raise Jekyll::Errors::FatalException, "Missing pricing source: #{url}" unless page

    ServicePricing.validate!(page.data["price"], page.data["currency"], page.path)
    page
  end

  masterclasses = pages.find { |page| page.url == "/masterclasses/" }
  products = masterclasses.data["masterclasses"]
  unless products.is_a?(Array) && products.all? { |product| product.is_a?(Hash) }
    raise Jekyll::Errors::FatalException, "Invalid Masterclass product list."
  end

  custom = products.select { |product| product["id"] == "custom-masterclass" }
  unless custom.size == 1 && custom.first.key?("price")
    raise Jekyll::Errors::FatalException,
          "Expected one Custom Masterclass with id: custom-masterclass and a price."
  end

  products.each do |product|
    price = product.fetch("price", masterclasses.data["price"])
    ServicePricing.validate!(price, masterclasses.data["currency"],
                            "#{masterclasses.path}: #{product['title']}")
  end
end
