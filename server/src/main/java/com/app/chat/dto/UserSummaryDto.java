package com.app.chat.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class UserSummaryDto {
    private String id;
    private String username;
    private String email;
    private String status;
    private String lastMessage;
    private String lastMessageTimestamp;
}
