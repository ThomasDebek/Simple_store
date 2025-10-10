# app/services/orders/create_order_service.rb
module Orders
  class CreateOrderService
    Result = Struct.new(:success?, :order, :errors)

    # items: [{ product_id: 1, quantity: 2 }, ...]
    def initialize(customer_name:, items:)
      @customer_name = customer_name
      @items = items.map { |it| { product_id: it[:product_id].to_i, quantity: it[:quantity].to_i } }
    end

    def call
      ActiveRecord::Base.transaction do
        order = Order.create!(customer_name: @customer_name)

        @items.each do |item|
          product = Product.find(item[:product_id])
          qty = item[:quantity]

          # Zabezpieczenie przed race conditions: blokujemy wiersz produktu
          product.with_lock do
            if product.stock < qty
              raise StandardError.new("Not enough stock for product #{product.name}")
            end

            product.update!(stock: product.stock - qty)

            order.order_items.create!(
              product: product,
              quantity: qty,
              unit_price: product.price # snapshot ceny w momencie zamówienia
            )
          end
        end

        # wszystko OK
        return Result.new(true, order, nil)
      end
    rescue => e
      # logowanie błędu, zwracamy strukturalny rezultat
      Rails.logger.info "[Orders::CreateOrderService] failed: #{e.class} #{e.message}"
      return Result.new(false, nil, [e.message])
    end
  end
end