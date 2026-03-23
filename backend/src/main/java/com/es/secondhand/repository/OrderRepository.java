package com.es.secondhand.repository;

import com.es.secondhand.entity.Order;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface OrderRepository extends JpaRepository<Order, Integer> {
    
    Optional<Order> findByOrderNo(String orderNo);
    
    Page<Order> findByBuyerId(Integer buyerId, Pageable pageable);
    
    Page<Order> findBySellerId(Integer sellerId, Pageable pageable);
    
    Page<Order> findByBuyerIdAndStatus(Integer buyerId, Order.OrderStatus status, Pageable pageable);
    
    Page<Order> findBySellerIdAndStatus(Integer sellerId, Order.OrderStatus status, Pageable pageable);
    
    boolean existsByProductIdAndBuyerIdAndStatusNot(Integer productId, Integer buyerId, Order.OrderStatus status);
}
