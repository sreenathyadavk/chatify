package com.app.chat;

import com.app.chat.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class ChatApplication {

    @Autowired
    private UserRepository userRepository;

    public static void main(String[] args) {
        SpringApplication.run(ChatApplication.class, args);
    }

    @Bean
    public CommandLineRunner run() {
        return args -> {
            userRepository.findAll().forEach(user -> {
                user.setStatus("Offline");
                userRepository.save(user);
            });
            System.out.println("All users reset to Offline");
        };
    }
}
