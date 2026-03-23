package com.es.secondhand.service;

import com.es.secondhand.dto.ReviewDTO;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface ReviewService {
    
    ReviewDTO.ReviewInfo createReview(Integer userId, ReviewDTO.CreateRequest request);
    
    Page<ReviewDTO.ReviewInfo> getProductReviews(Integer productId, Pageable pageable);
    
    Page<ReviewDTO.ReviewInfo> getUserReviews(Integer userId, Pageable pageable);
    
    Page<ReviewDTO.ReviewInfo> getSellerReviews(Integer sellerId, Pageable pageable);
    
    boolean checkOrderReviewed(Integer orderId);
}
