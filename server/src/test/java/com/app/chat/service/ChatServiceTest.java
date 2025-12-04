package com.app.chat.service;

import com.app.chat.model.ChatMessage;
import com.app.chat.repository.ChatMessageRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
public class ChatServiceTest {

    @Mock
    private ChatMessageRepository chatMessageRepository;

    @InjectMocks
    private ChatService chatService;

    @Test
    public void saveMessage_shouldReturnSavedMessage() {
        ChatMessage message = new ChatMessage();
        message.setSenderId("user1");
        message.setReceiverId("user2");
        message.setContent("Hello");

        when(chatMessageRepository.save(message)).thenReturn(message);

        ChatMessage saved = chatService.save(message);

        assertEquals("user1", saved.getSenderId());
        assertEquals("Hello", saved.getContent());
    }
}
