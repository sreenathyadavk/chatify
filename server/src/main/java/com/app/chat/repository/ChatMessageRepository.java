package com.app.chat.repository;

import com.app.chat.model.ChatMessage;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.mongodb.repository.MongoRepository;
import java.util.List;

public interface ChatMessageRepository extends MongoRepository<ChatMessage, String> {
    List<ChatMessage> findBySenderIdAndReceiverId(String senderId, String receiverId);

    List<ChatMessage> findByReceiverIdAndSenderId(String receiverId, String senderId);

    Page<ChatMessage> findBySenderIdAndReceiverIdOrReceiverIdAndSenderId(
            String senderId, String receiverId, String receiverId2, String senderId2, Pageable pageable);

    ChatMessage findFirstBySenderIdAndReceiverIdOrReceiverIdAndSenderIdOrderByTimestampDesc(
            String senderId, String receiverId, String receiverId2, String senderId2);
}
