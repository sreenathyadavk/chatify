#!/bin/bash

# Security Validation Script
# Run this before deploying to production

echo "🔍 Chatify Security Validation"
echo "================================"
echo ""

ERRORS=0
WARNINGS=0

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ CRITICAL: .env file not found!"
    echo "   Run: cp .env.example .env"
    echo "   Then configure with secure credentials"
    ((ERRORS++))
else
    echo "✅ .env file exists"
    
    # Check if .env has default values
    if grep -q "CHANGE_THIS" .env; then
        echo "❌ CRITICAL: .env contains default placeholder values!"
        echo "   Update MONGO_PASSWORD and JWT_SECRET with secure values"
        ((ERRORS++))
    else
        echo "✅ .env appears to be configured"
    fi
    
    # Check JWT secret length
    JWT_SECRET=$(grep "^JWT_SECRET=" .env | cut -d'=' -f2)
    if [ -n "$JWT_SECRET" ]; then
        JWT_LENGTH=${#JWT_SECRET}
        if [ $JWT_LENGTH -lt 43 ]; then
            echo "⚠️  WARNING: JWT_SECRET is too short ($JWT_LENGTH chars)"
            echo "   Minimum 256 bits (43 base64 chars) recommended"
            echo "   Generate with: openssl rand -base64 64"
            ((WARNINGS++))
        else
            echo "✅ JWT_SECRET length is adequate ($JWT_LENGTH chars)"
        fi
    else
        echo "❌ CRITICAL: JWT_SECRET not set in .env"
        ((ERRORS++))
    fi
    
    # Check MongoDB password
    MONGO_PASS=$(grep "^MONGO_PASSWORD=" .env | cut -d'=' -f2)
    if [ -n "$MONGO_PASS" ]; then
        PASS_LENGTH=${#MONGO_PASS}
        if [ $PASS_LENGTH -lt 16 ]; then
            echo "⚠️  WARNING: MONGO_PASSWORD is weak ($PASS_LENGTH chars)"
            echo "   Minimum 16 characters recommended"
            echo "   Generate with: openssl rand -base64 32"
            ((WARNINGS++))
        else
            echo "✅ MONGO_PASSWORD length is adequate ($PASS_LENGTH chars)"
        fi
    else
        echo "❌ CRITICAL: MONGO_PASSWORD not set in .env"
        ((ERRORS++))
    fi
fi

# Check if .gitignore exists and includes .env
if [ ! -f .gitignore ]; then
    echo "❌ CRITICAL: .gitignore not found!"
    echo "   .env file may be committed to Git!"
    ((ERRORS++))
elif ! grep -q "^\.env$" .gitignore; then
    echo "❌ CRITICAL: .gitignore doesn't exclude .env!"
    echo "   Add '.env' to .gitignore immediately"
    ((ERRORS++))
else
    echo "✅ .gitignore properly configured"
fi

# Check if .env is tracked by git
if git ls-files --error-unmatch .env 2>/dev/null; then
    echo "❌ CRITICAL: .env is tracked by Git!"
    echo "   Run: git rm --cached .env"
    echo "   Then commit the removal"
    ((ERRORS++))
else
    echo "✅ .env is not tracked by Git"
fi

# Check for hardcoded credentials in docker-compose.yml
if grep -q "root:root" docker-compose.yml; then
    echo "⚠️  WARNING: docker-compose.yml may contain hardcoded credentials"
    echo "   Ensure all credentials use environment variables"
    ((WARNINGS++))
else
    echo "✅ No obvious hardcoded credentials in docker-compose.yml"
fi

# Check if Spring Boot Actuator is in pom.xml
if grep -q "spring-boot-starter-actuator" server/pom.xml; then
    echo "✅ Spring Boot Actuator dependency found"
else
    echo "⚠️  WARNING: Spring Boot Actuator not found in pom.xml"
    echo "   Health checks may not work"
    ((WARNINGS++))
fi

# Check if HTTPS is configured (basic check)
if grep -q "listen 443" nginx/nginx.conf 2>/dev/null; then
    echo "✅ HTTPS appears to be configured in nginx"
else
    echo "⚠️  WARNING: HTTPS not configured"
    echo "   For production, configure SSL/TLS certificates"
    echo "   See DEPLOYMENT.md for instructions"
    ((WARNINGS++))
fi

echo ""
echo "================================"
echo "Summary:"
echo "  ❌ Critical Errors: $ERRORS"
echo "  ⚠️  Warnings: $WARNINGS"
echo ""

if [ $ERRORS -gt 0 ]; then
    echo "🔴 DEPLOYMENT BLOCKED: Fix critical errors before deploying!"
    exit 1
elif [ $WARNINGS -gt 0 ]; then
    echo "🟡 DEPLOYMENT ALLOWED: Address warnings for better security"
    exit 0
else
    echo "🟢 SECURITY VALIDATION PASSED: Ready for deployment!"
    exit 0
fi
