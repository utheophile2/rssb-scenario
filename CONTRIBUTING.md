# Contributing Guide

Thank you for your interest in contributing to this Kubernetes infrastructure project!

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/YOUR_REPO.git`
3. Create a feature branch: `git checkout -b feature/your-feature-name`

## Development Workflow

### 1. Make Changes

- Make your changes in the appropriate directory
- Follow existing code style and conventions
- Update documentation if needed

### 2. Test Locally

```bash
# Run verification script
./scripts/verify-setup.sh  # Linux/Mac
.\scripts\verify-setup.ps1  # Windows

# Test Terraform
cd terraform
terraform init
terraform validate
terraform plan

# Test Ansible
cd ../ansible
ansible-playbook -i inventory/hosts playbooks/setup-cluster.yml --check

# Test Kubernetes manifests
kubectl apply --dry-run=client -f kubernetes/
```

### 3. Commit Changes

Follow conventional commit format:

```
type(scope): description

[optional body]

[optional footer]
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

Examples:
```
feat(monitoring): add alertmanager deployment
fix(terraform): correct cluster creation script
docs(setup): update installation instructions
```

### 4. Push and Create Pull Request

```bash
git push origin feature/your-feature-name
```

Then create a Pull Request on GitHub with:
- Clear description of changes
- Reference to related issues
- Screenshots (if UI changes)

## Code Standards

### Terraform

- Use consistent formatting: `terraform fmt`
- Document all variables and outputs
- Use meaningful variable and resource names
- Follow naming conventions (snake_case)

### Ansible

- Use `ansible-lint` to check playbooks
- Include idempotent tasks
- Add comments for complex logic
- Use roles for reusable components

### Kubernetes Manifests

- Include proper labels and annotations
- Set resource requests and limits
- Add health checks (liveness, readiness)
- Follow security best practices

### Documentation

- Update README.md if needed
- Add inline comments for complex logic
- Keep architecture diagrams updated

## Testing Requirements

Before submitting a PR, ensure:

- [ ] All existing tests pass
- [ ] New code is tested locally
- [ ] CI/CD pipeline passes
- [ ] Documentation is updated
- [ ] No linting errors

## Review Process

1. Maintainers will review your PR
2. Address any feedback
3. Once approved, your PR will be merged

## Questions?

Feel free to open an issue for questions or discussions!
