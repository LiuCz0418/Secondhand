package com.es.secondhand.service;

import com.es.secondhand.dto.MessageDTO;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.util.List;

public interface MessageService {
    
    MessageDTO.MessageInfo sendMessage(Integer senderId, MessageDTO.SendRequest request);
    
    Page<MessageDTO.MessageInfo> getConversation(Integer userId1, Integer userId2, Pageable pageable);
    
    List<MessageDTO.ConversationInfo> getConversationList(Integer userId);
    
    void markAsRead(Integer userId, Integer senderId);
    
    Long getUnreadCount(Integer userId);
}
