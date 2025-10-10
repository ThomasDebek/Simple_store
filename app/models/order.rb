class Order < ApplicationRecord
  has_many :order_items, dependent: :destroy
  validates :customer_name, presence: true

  def total_amount
    order_items.sum { |oi| oi.unit_price * oi.quantity }
  end
end
