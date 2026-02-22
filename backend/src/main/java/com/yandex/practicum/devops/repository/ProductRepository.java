package com.yandex.practicum.devops.repository;

import com.yandex.practicum.devops.model.Product;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProductRepository extends JpaRepository<Product, Long> {
}
