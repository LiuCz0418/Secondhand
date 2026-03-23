package com.es.secondhand.repository;

import com.es.secondhand.entity.Review;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface ReviewRepository extends JpaRepository<Review, Integer> {
    
    Page<Review> findByProductId(Integer productId, Pageable pageable);
    
    Page<Review> findByUserId(Integer userId, Pageable pageable);
    
    // 查询卖家收到的所有评价（通过商品的卖家）
    @Query("SELECT r FROM Review r WHERE r.product.seller.id = :sellerId")
    Page<Review> findBySellerId(@Param("sellerId") Integer sellerId, Pageable pageable);
    
    @Query("SELECT AVG(r.rating) FROM Review r WHERE r.product.id = :productId")
    Double getAverageRatingByProductId(@Param("productId") Integer productId);
    
    // 计算卖家的平均评分
    @Query("SELECT AVG(r.rating) FROM Review r WHERE r.product.seller.id = :sellerId")
    Double getAverageRatingBySellerId(@Param("sellerId") Integer sellerId);
    
    @Query("SELECT COUNT(r) FROM Review r WHERE r.product.id = :productId")
    Long countByProductId(@Param("productId") Integer productId);
    
    boolean existsByOrderId(Integer orderId);
    
    // 检查指定订单是否已评价（通过order关联）
    @Query("SELECT COUNT(r) > 0 FROM Review r WHERE r.order.id = :orderId")
    boolean existsByOrderIdQuery(@Param("orderId") Integer orderId);
}
