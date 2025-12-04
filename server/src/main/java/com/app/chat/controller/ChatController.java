package com.app.chat.controller;

import com.app.chat.model.ChatMessage;
import com.app.chat.service.ChatService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
public class ChatController {

    @Autowired
    private SimpMessagingTemplate messagingTemplate;

    @Autowired
    private ChatService chatService;

    @MessageMapping("/chat")
    public void processMessage(@Payload ChatMessage chatMessage) {
        ChatMessage saved = chatService.save(chatMessage);
        messagingTemplate.convertAndSendToUser(
                chatMessage.getReceiverId(), "/queue/messages",
                saved);
    }

    @GetMapping("/chat/history/{userId}/{otherUserId}")
    public ResponseEntity<org.springframework.data.domain.Page<ChatMessage>> findChatMessages(
            @PathVariable String userId,
            @PathVariable String otherUserId,
            @org.springframework.web.bind.annotation.RequestParam(defaultValue = "0") int page,
            @org.springframework.web.bind.annotation.RequestParam(defaultValue = "20") int size) {
        return ResponseEntity.ok(chatService.findChatMessages(userId, otherUserId, page, size));
    }

    @GetMapping("/chat/users")
    public ResponseEntity<List<com.app.chat.dto.UserSummaryDto>> findAllUsers(
            @org.springframework.security.core.annotation.AuthenticationPrincipal com.app.chat.security.services.UserDetailsImpl userDetails) {
        return ResponseEntity.ok(chatService.findAllUsersWithSummary(userDetails.getId()));
    }
}
