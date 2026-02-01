package com.yandex.practicum.devops.service;

import com.yandex.practicum.devops.model.Order;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface OrderService {

    Page<Order> getOrders(Pageable pageable);

    Order getOrder(long id);

    Order save(Order order);
}
