package com.app.chat.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

@Component
public class RateLimitingFilter extends OncePerRequestFilter {

    private final Map<String, RequestCounter> requestCounts = new ConcurrentHashMap<>();
    private static final int MAX_REQUESTS_PER_MINUTE = 60; // Allow 60 requests per minute
    private static final long TIME_WINDOW = 60000; // 1 minute in milliseconds

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {

        String clientIp = request.getRemoteAddr();
        String requestUri = request.getRequestURI();

        // Apply rate limiting to API endpoints (both /api/ prefixed and direct for
        // local dev)
        if (requestUri.startsWith("/api/") || requestUri.startsWith("/auth/") || requestUri.startsWith("/chat/")) {
            if (isRateLimited(clientIp)) {
                response.setStatus(429); // Too Many Requests
                response.getWriter().write("Too many requests. Please try again later.");
                return;
            }
        }

        filterChain.doFilter(request, response);
    }

    private boolean isRateLimited(String clientIp) {
        long currentTime = System.currentTimeMillis();
        requestCounts.putIfAbsent(clientIp, new RequestCounter(currentTime));

        RequestCounter counter = requestCounts.get(clientIp);
        synchronized (counter) {
            if (currentTime - counter.startTime.get() > TIME_WINDOW) {
                // Reset counter if time window has passed
                counter.startTime.set(currentTime);
                counter.count.set(1);
                return false;
            } else {
                // Increment counter
                if (counter.count.incrementAndGet() > MAX_REQUESTS_PER_MINUTE) {
                    return true;
                }
                return false;
            }
        }
    }

    private static class RequestCounter {
        AtomicLong startTime;
        AtomicInteger count;

        RequestCounter(long startTime) {
            this.startTime = new AtomicLong(startTime);
            this.count = new AtomicInteger(0);
        }
    }
}
