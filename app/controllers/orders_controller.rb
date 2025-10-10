class OrdersController < ApplicationController
  def create
    service = Orders::CreateOrderService.new(
      customer_name: params[:customer_name],
      items: params[:items] || []
    )

    result = service.call

    if result.success?
      render json: { message: "Order created", order_id: result.order.id }, status: :created
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  def show
    order = Order.includes(:order_items).find(params[:id])
    render json: {
      id: order.id,
      customer_name: order.customer_name,
      items: order.order_items.map { |oi|
        { product_id: oi.product_id, product_name: oi.product.name, quantity: oi.quantity, unit_price: oi.unit_price }
      },
      total_amount: order.total_amount
    }
  end

  def index
    orders = Order.order(created_at: :desc).limit(50).includes(:order_items, :order_items => :product)
    render json: orders.map { |o| format_order(o) }
  end

  private

  # Formatuje zamówienie w przyjazny JSON
  def format_order(order)
    {
      id: order.id,
      customer_name: order.customer_name,
      total_amount: order.total_amount,
      created_at: order.created_at.strftime("%Y-%m-%d %H:%M:%S"),
      items: order.order_items.map do |oi|
        {
          product_id: oi.product_id,
          product_name: oi.product.name,
          quantity: oi.quantity,
          unit_price: oi.unit_price,
          subtotal: (oi.unit_price * oi.quantity).round(2)
        }
      end
    }
  end
end
