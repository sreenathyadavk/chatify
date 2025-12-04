package com.app.chat.service;

import com.app.chat.model.ChatMessage;
import com.app.chat.repository.ChatMessageRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;

@Service
public class ChatService {
    @Autowired
    private ChatMessageRepository chatMessageRepository;

    public ChatMessage save(ChatMessage chatMessage) {
        return chatMessageRepository.save(chatMessage);
    }

    public Page<ChatMessage> findChatMessages(String senderId, String receiverId, int page, int size) {
        Pageable pageable = PageRequest.of(page, size, Sort.by("timestamp").descending());
        return chatMessageRepository.findBySenderIdAndReceiverIdOrReceiverIdAndSenderId(
                senderId, receiverId, senderId, receiverId, pageable);
    }

    @Autowired
    private com.app.chat.repository.UserRepository userRepository;

    public List<com.app.chat.model.User> findAllUsers() {
        return userRepository.findAll();
    }

    public List<com.app.chat.dto.UserSummaryDto> findAllUsersWithSummary(String currentUserId) {
        List<com.app.chat.model.User> users = userRepository.findAll();
        List<com.app.chat.dto.UserSummaryDto> summaries = new ArrayList<>();

        for (com.app.chat.model.User user : users) {
            if (user.getId().equals(currentUserId))
                continue;

            ChatMessage lastMsg = chatMessageRepository
                    .findFirstBySenderIdAndReceiverIdOrReceiverIdAndSenderIdOrderByTimestampDesc(
                            currentUserId, user.getId(), currentUserId, user.getId());

            com.app.chat.dto.UserSummaryDto summary = new com.app.chat.dto.UserSummaryDto();
            summary.setId(user.getId());
            summary.setUsername(user.getUsername());
            summary.setEmail(user.getEmail());
            summary.setStatus(user.getStatus());

            if (lastMsg != null) {
                summary.setLastMessage(lastMsg.getContent());
                summary.setLastMessageTimestamp(lastMsg.getTimestamp().toString());
            }

            summaries.add(summary);
        }
        return summaries;
    }
}
