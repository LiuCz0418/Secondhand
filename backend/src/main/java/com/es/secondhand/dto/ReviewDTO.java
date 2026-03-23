package com.es.secondhand.dto;

import lombok.Data;

import javax.validation.constraints.Max;
import javax.validation.constraints.Min;
import javax.validation.constraints.NotNull;

public class ReviewDTO {
    
    @Data
    public static class CreateRequest {
        @NotNull(message = "商品ID不能为空")
        private Integer productId;
        
        private Integer orderId;
        
        @NotNull(message = "评分不能为空")
        @Min(value = 1, message = "评分最小为1")
        @Max(value = 5, message = "评分最大为5")
        private Integer rating;
        
        private String comment;
        private String images;
        
        // 多维度评分（可选，1-5分）
        @Min(value = 1) @Max(value = 5)
        private Integer serviceScore;
        
        @Min(value = 1) @Max(value = 5)
        private Integer descScore;
        
        @Min(value = 1) @Max(value = 5)
        private Integer shipScore;
    }
    
    @Data
    public static class ReviewInfo {
        private Integer id;
        private Integer productId;
        private String productName;
        private Integer rating;
        private String comment;
        private String images;
        private String createdAt;
        // 多维度评分
        private Integer serviceScore;
        private Integer descScore;
        private Integer shipScore;
        private UserInfo user;
    }
    
    @Data
    public static class UserInfo {
        private Integer id;
        private String username;
        private String nickname;
        private String avatar;
    }
}
