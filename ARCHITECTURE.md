# Chatify Architecture

## Overview

Chatify follows a microservices-ready architecture, fully containerized with Docker.

```mermaid
graph TD
    User[User Browser] -->|HTTP/WS| Nginx[Nginx Reverse Proxy]
    Nginx -->|/api, /ws| Backend[Spring Boot Backend]
    Nginx -->|/| Frontend[Vue 3 Frontend (Static)]
    Backend -->|Data| MongoDB[MongoDB Database]
```

## Components

1.  **Nginx**: Acts as the entry point (Reverse Proxy). It serves the frontend static files and proxies API/WebSocket requests to the backend.
2.  **Spring Boot Backend**: Handles business logic, authentication, and WebSocket connections.
3.  **Vue 3 Frontend**: Single Page Application (SPA) for the user interface.
4.  **MongoDB**: NoSQL database for storing users, messages, and tokens.

## Data Flow

1.  **Login**: User sends credentials -> Nginx -> Backend -> MongoDB (Verify) -> Backend (Generate JWT) -> User.
2.  **Chat**: User sends message (WS) -> Nginx -> Backend (STOMP) -> Backend (Save to MongoDB) -> Backend (Push to Receiver via WS) -> Receiver.
