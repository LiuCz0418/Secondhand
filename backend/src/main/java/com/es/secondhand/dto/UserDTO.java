package com.es.secondhand.dto;

import lombok.Data;

import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Size;

public class UserDTO {
    
    @Data
    public static class RegisterRequest {
        @NotBlank(message = "用户名不能为空")
        @Size(min = 3, max = 50, message = "用户名长度必须在3-50之间")
        private String username;
        
        @NotBlank(message = "密码不能为空")
        @Size(min = 6, max = 20, message = "密码长度必须在6-20之间")
        private String password;
        
        private String email;
        
        private String phoneNumber;
    }
    
    @Data
    public static class LoginRequest {
        @NotBlank(message = "用户名不能为空")
        private String username;
        
        @NotBlank(message = "密码不能为空")
        private String password;
    }
    
    @Data
    public static class LoginResponse {
        private Integer id;
        private String username;
        private String nickname;
        private String avatar;
        private String token;
    }
    
    @Data
    public static class UserInfo {
        private Integer id;
        private String username;
        private String nickname;
        private String avatar;
        private String email;
        private String phoneNumber;
        private Integer creditScore;
        private String creditLevel;
        private String createdAt;
    }
    
    @Data
    public static class UpdateRequest {
        private String nickname;
        private String avatar;
        private String email;
        private String phoneNumber;
    }
}
