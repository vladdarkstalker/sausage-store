@GetMapping
public Iterable<Order> getOrders() {
    return orderService.getAllOrders();
}

@PostMapping
public Order createOrder(@RequestBody Order order) {
    return orderService.create(order);
}

@PutMapping
public void updateOrder(@RequestBody Order order) {
    orderService.update(order);
}
