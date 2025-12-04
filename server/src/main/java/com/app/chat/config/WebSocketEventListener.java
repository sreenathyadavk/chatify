package com.app.chat.config;

import com.app.chat.security.jwt.JwtUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.event.EventListener;
import org.springframework.messaging.simp.SimpMessageSendingOperations;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.messaging.SessionConnectedEvent;
import org.springframework.web.socket.messaging.SessionDisconnectEvent;

import java.util.Map;

import com.app.chat.model.User;
import com.app.chat.repository.UserRepository;
import java.util.Optional;

@Component
public class WebSocketEventListener {

    private static final Logger logger = LoggerFactory.getLogger(WebSocketEventListener.class);

    @Autowired
    private SimpMessageSendingOperations messagingTemplate;

    @Autowired
    private UserRepository userRepository;

    @EventListener
    public void handleWebSocketConnectListener(SessionConnectedEvent event) {
        StompHeaderAccessor headerAccessor = StompHeaderAccessor.wrap(event.getMessage());

        if (event.getUser() != null) {
            String username = event.getUser().getName();
            logger.info("User Connected: " + username);

            // Update DB and Broadcast full user info
            Optional<User> userOpt = userRepository.findByUsername(username);
            if (userOpt.isPresent()) {
                User user = userOpt.get();
                user.setStatus("Online");
                userRepository.save(user);

                Map<String, Object> payload = Map.of(
                        "type", "JOIN",
                        "id", user.getId(),
                        "username", user.getUsername(),
                        "email", user.getEmail(),
                        "status", "Online");
                messagingTemplate.convertAndSend("/topic/public", payload);
            }
        }
    }

    @EventListener
    public void handleWebSocketDisconnectListener(SessionDisconnectEvent event) {
        StompHeaderAccessor headerAccessor = StompHeaderAccessor.wrap(event.getMessage());
        if (event.getUser() != null) {
            String username = event.getUser().getName();
            logger.info("User Disconnected: " + username);

            // Update DB
            Optional<User> userOpt = userRepository.findByUsername(username);
            if (userOpt.isPresent()) {
                User user = userOpt.get();
                user.setStatus("Offline");
                userRepository.save(user);
            }

            messagingTemplate.convertAndSend("/topic/public", Map.of("type", "LEAVE", "username", username));
        }
    }
}
