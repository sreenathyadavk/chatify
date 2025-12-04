# Contributing to Chatify

First off, thank you for considering contributing to Chatify! 🎉

## Code of Conduct

This project and everyone participating in it is governed by respect and professionalism. Please be kind and constructive.

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the issue list as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

- **Use a clear and descriptive title**
- **Describe the exact steps which reproduce the problem**
- **Provide specific examples to demonstrate the steps**
- **Describe the behavior you observed after following the steps**
- **Explain which behavior you expected to see instead and why**
- **Include screenshots if possible**

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

- **Use a clear and descriptive title**
- **Provide a step-by-step description of the suggested enhancement**
- **Provide specific examples to demonstrate the steps**
- **Describe the current behavior and explain the expected behavior**
- **Explain why this enhancement would be useful**

### Pull Requests

1. Fork the repo and create your branch from `main`
2. If you've added code that should be tested, add tests
3. If you've changed APIs, update the documentation
4. Ensure the test suite passes
5. Make sure your code follows the existing code style
6. Issue that pull request!

## Development Process

### Setup Development Environment

```bash
# Clone your fork
git clone https://github.com/YOUR_USERNAME/chatify.git
cd chatify

# Configure environment
cp .env.example .env
# Edit .env with your local settings

# Start backend
cd server
mvn spring-boot:run

# Start frontend (in another terminal)
cd client
npm install
npm run dev
```

### Code Style

#### Backend (Java)
- Follow Java coding conventions
- Use meaningful variable names
- Add comments for complex logic
- Keep methods small and focused
- Use Lombok annotations where appropriate

#### Frontend (Vue/JavaScript)
- Use Vue 3 Composition API
- Follow Vue style guide
- Use TypeScript-style JSDoc comments
- Keep components small and reusable
- Use Pinia for state management

### Commit Messages

- Use the present tense ("Add feature" not "Added feature")
- Use the imperative mood ("Move cursor to..." not "Moves cursor to...")
- Limit the first line to 72 characters or less
- Reference issues and pull requests liberally after the first line

Examples:
```
Add user authentication feature
Fix WebSocket reconnection bug
Update README with deployment instructions
```

### Testing

```bash
# Backend tests
cd server
mvn test

# Security validation
./validate-security.sh
```

## Project Structure

```
chatify/
├── server/              # Spring Boot backend
│   ├── src/main/
│   │   ├── java/
│   │   └── resources/
│   └── pom.xml
├── client/              # Vue 3 frontend
│   ├── src/
│   │   ├── components/
│   │   ├── views/
│   │   └── stores/
│   └── package.json
├── nginx/               # Nginx configuration
├── docs/                # Documentation and screenshots
└── docker-compose.yml   # Docker orchestration
```

## Recognition

Contributors will be recognized in:
- README.md acknowledgments section
- GitHub contributors page
- Release notes for significant contributions

## Questions?

Feel free to open an issue for questions or discussions!

Thank you for contributing! 🚀
