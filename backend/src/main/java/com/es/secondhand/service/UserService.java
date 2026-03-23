package com.es.secondhand.service;

import com.es.secondhand.dto.UserDTO;
import com.es.secondhand.entity.User;

public interface UserService {
    
    UserDTO.LoginResponse register(UserDTO.RegisterRequest request);
    
    UserDTO.LoginResponse login(UserDTO.LoginRequest request);
    
    UserDTO.UserInfo getUserInfo(Integer userId);
    
    UserDTO.UserInfo updateUser(Integer userId, UserDTO.UpdateRequest request);
    
    User getCurrentUser();
    
    void updateCreditScore(Integer userId, int delta);
}
