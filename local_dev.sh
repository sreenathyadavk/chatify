#!/bin/bash

# 1. Start MongoDB (Requires Docker, or install MongoDB locally)
echo "Starting MongoDB..."
if command -v docker &> /dev/null; then
    docker run -d -p 27017:27017 -e MONGO_INITDB_ROOT_USERNAME=root -e MONGO_INITDB_ROOT_PASSWORD=root --name chat-mongo-dev mongo:latest || docker start chat-mongo-dev
else
    echo "Docker not found. Please ensure MongoDB is installed and running on port 27017 with user 'root' and password 'root'."
fi

# 2. Start Backend
echo "Starting Backend..."
cd server
export SPRING_DATA_MONGODB_URI=mongodb://root:root@localhost:27017/chatdb?authSource=admin
export SERVER_PORT=4000
# Valid Base64 encoded secret (at least 32 bytes decoded)
export JWT_SECRET="TXlTdXBlclNlY3JldEtleUZvckNoYXRpZnlBcHBsaWNhdGlvbjEyMzQ1Njc4OTAxMjM0NTY3ODkw"
./mvnw spring-boot:run &
BACKEND_PID=$!

# 3. Start Frontend
echo "Starting Frontend..."
cd ../client
npm install
npm run dev -- --host &
FRONTEND_PID=$!

# Cleanup on exit
trap "kill $BACKEND_PID $FRONTEND_PID" EXIT

wait
