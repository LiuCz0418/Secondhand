package com.es.secondhand.service.impl;

import com.es.secondhand.dto.ReviewDTO;
import com.es.secondhand.entity.Order;
import com.es.secondhand.entity.Product;
import com.es.secondhand.entity.Review;
import com.es.secondhand.entity.User;
import com.es.secondhand.repository.OrderRepository;
import com.es.secondhand.repository.ProductRepository;
import com.es.secondhand.repository.ReviewRepository;
import com.es.secondhand.repository.UserRepository;
import com.es.secondhand.service.ReviewService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.format.DateTimeFormatter;

@Service
public class ReviewServiceImpl implements ReviewService {
    
    @Autowired
    private ReviewRepository reviewRepository;
    
    @Autowired
    private ProductRepository productRepository;
    
    @Autowired
    private UserRepository userRepository;
    
    @Autowired
    private OrderRepository orderRepository;
    
    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
    
    @Override
    @Transactional
    public ReviewDTO.ReviewInfo createReview(Integer userId, ReviewDTO.CreateRequest request) {
        Product product = productRepository.findById(request.getProductId())
                .orElseThrow(() -> new RuntimeException("商品不存在"));
        
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("用户不存在"));
        
        Review review = new Review();
        review.setProduct(product);
        review.setUser(user);
        review.setRating(request.getRating());
        review.setComment(request.getComment());
        review.setImages(request.getImages());
        // 保存多维度评分
        review.setServiceScore(request.getServiceScore());
        review.setDescScore(request.getDescScore());
        review.setShipScore(request.getShipScore());
        
        if (request.getOrderId() != null) {
            Order order = orderRepository.findById(request.getOrderId())
                    .orElseThrow(() -> new RuntimeException("订单不存在"));
            
            if (!order.getBuyer().getId().equals(userId)) {
                throw new RuntimeException("只能评价自己购买的商品");
            }
            
            if (order.getStatus() != Order.OrderStatus.COMPLETED) {
                throw new RuntimeException("只能评价已完成的订单");
            }
            
            if (reviewRepository.existsByOrderId(request.getOrderId())) {
                throw new RuntimeException("该订单已评价");
            }
            
            review.setOrder(order);
        }
        
        review = reviewRepository.save(review);
        
        // 评价保存后，更新卖家的信用分
        updateSellerCreditScore(product.getSeller(), request.getRating());
        
        return convertToReviewInfo(review);
    }
    
    /**
     * 根据评价更新卖家信用分
     * 5星 +2，4星 +1，3星 不变，2星 -3，1星 -5
     */
    private void updateSellerCreditScore(User seller, Integer rating) {
        int delta = 0;
        switch (rating) {
            case 5: delta = 2; break;
            case 4: delta = 1; break;
            case 3: delta = 0; break;
            case 2: delta = -3; break;
            case 1: delta = -5; break;
        }
        if (delta != 0) {
            int newScore = Math.max(0, Math.min(100, seller.getCreditScore() + delta));
            seller.setCreditScore(newScore);
            userRepository.save(seller);
        }
    }
    
    @Override
    public Page<ReviewDTO.ReviewInfo> getProductReviews(Integer productId, Pageable pageable) {
        return reviewRepository.findByProductId(productId, pageable)
                .map(this::convertToReviewInfo);
    }
    
    @Override
    public Page<ReviewDTO.ReviewInfo> getUserReviews(Integer userId, Pageable pageable) {
        return reviewRepository.findByUserId(userId, pageable)
                .map(this::convertToReviewInfo);
    }
    
    @Override
    public Page<ReviewDTO.ReviewInfo> getSellerReviews(Integer sellerId, Pageable pageable) {
        return reviewRepository.findBySellerId(sellerId, pageable)
                .map(this::convertToReviewInfo);
    }
    
    @Override
    public boolean checkOrderReviewed(Integer orderId) {
        return reviewRepository.existsByOrderId(orderId);
    }
    
    private ReviewDTO.ReviewInfo convertToReviewInfo(Review review) {
        ReviewDTO.ReviewInfo info = new ReviewDTO.ReviewInfo();
        info.setId(review.getId());
        info.setProductId(review.getProduct().getId());
        info.setProductName(review.getProduct().getName());
        info.setRating(review.getRating());
        info.setComment(review.getComment());
        info.setImages(review.getImages());
        info.setServiceScore(review.getServiceScore());
        info.setDescScore(review.getDescScore());
        info.setShipScore(review.getShipScore());
        info.setCreatedAt(review.getCreatedAt().format(DATE_FORMATTER));
        
        ReviewDTO.UserInfo userInfo = new ReviewDTO.UserInfo();
        userInfo.setId(review.getUser().getId());
        userInfo.setUsername(review.getUser().getUsername());
        userInfo.setNickname(review.getUser().getNickname());
        userInfo.setAvatar(review.getUser().getAvatar());
        info.setUser(userInfo);
        
        return info;
    }
}
