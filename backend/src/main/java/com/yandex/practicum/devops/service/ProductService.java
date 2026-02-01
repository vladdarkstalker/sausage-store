package com.yandex.practicum.devops.service;

import com.yandex.practicum.devops.model.Product;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.validation.annotation.Validated;

import javax.validation.constraints.Min;

@Validated
public interface ProductService {

    Page<Product> getProducts(Pageable pageable);

    Product getProduct(@Min(value = 1L, message = "Invalid product ID.") long id);

    Product save(Product product);
}
