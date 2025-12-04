# Chatify API Documentation

## Authentication

### Register
- **URL**: `/api/auth/register`
- **Method**: `POST`
- **Body**:
  ```json
  {
    "username": "user1",
    "email": "user1@example.com",
    "password": "password"
  }
  ```

### Login
- **URL**: `/api/auth/login`
- **Method**: `POST`
- **Body**:
  ```json
  {
    "username": "user1",
    "password": "password"
  }
  ```
- **Response**:
  ```json
  {
    "token": "jwt-access-token",
    "refreshToken": "refresh-token",
    "id": "user-id",
    "username": "user1",
    "email": "user1@example.com",
    "roles": ["ROLE_USER"]
  }
  ```

### Refresh Token
- **URL**: `/api/auth/refresh`
- **Method**: `POST`
- **Body**:
  ```json
  {
    "refreshToken": "refresh-token"
  }
  ```

## Chat

### Get All Users
- **URL**: `/api/chat/users`
- **Method**: `GET`
- **Headers**: `Authorization: Bearer <token>`

### Get Chat History
- **URL**: `/api/chat/history/{userId}/{otherUserId}`
- **Method**: `GET`
- **Headers**: `Authorization: Bearer <token>`

## WebSocket

- **Endpoint**: `/ws`
- **Subscribe**: `/user/{userId}/queue/messages`
- **Send**: `/app/chat`
- **Payload**:
  ```json
  {
    "senderId": "user-id",
    "receiverId": "other-user-id",
    "content": "Hello!"
  }
  ```
