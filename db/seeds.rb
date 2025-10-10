# --- Produkty ---
products = [
  { name: "Laptop",       price: 4500.0, stock: 5 },
  { name: "Mouse",        price: 120.0,  stock: 20 },
  { name: "Keyboard",     price: 250.0,  stock: 10 },
  { name: "Monitor",      price: 900.0,  stock: 8 },
  { name: "USB-C Cable",  price: 35.0,   stock: 50 }
]

products.each do |prod|
  Product.find_or_create_by!(name: prod[:name]) do |p|
    p.price = prod[:price]
    p.stock = prod[:stock]
  end
end

puts "Seeded #{Product.count} products."

# --- Przykładowe zamówienia ---
# użyjemy Service Object, żeby wygenerować "realne" zamówienia
orders_data = [
  { customer_name: "John Doe", items: [{ product_id: Product.find_by(name: "Laptop").id, quantity: 1 },
                                       { product_id: Product.find_by(name: "Mouse").id,  quantity: 2 }] },
  { customer_name: "Anna Smith", items: [{ product_id: Product.find_by(name: "Keyboard").id, quantity: 1 },
                                         { product_id: Product.find_by(name: "Monitor").id,  quantity: 1 }] },
  { customer_name: "Bob Brown", items: [{ product_id: Product.find_by(name: "USB-C Cable").id, quantity: 3 }] }
]

orders_data.each do |order_data|
  result = Orders::CreateOrderService.new(
    customer_name: order_data[:customer_name],
    items: order_data[:items]
  ).call

  if result.success?
    puts "Created order ##{result.order.id} for #{order_data[:customer_name]}"
  else
    puts "Failed to create order for #{order_data[:customer_name]}: #{result.errors.join(', ')}"
  end
end

puts "Seeding complete. Total orders: #{Order.count}"