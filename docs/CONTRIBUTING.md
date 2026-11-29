# Contributing to VoidX OS

Thank you for your interest in contributing to VoidX OS!

## Getting Started

1. Fork the repository
2. Clone your fork
3. Create a feature branch: `git checkout -b feature/my-feature`
4. Make your changes
5. Test your changes
6. Submit a pull request

## Development Setup

### Requirements
- Arch Linux (or Arch-based distro) for building
- Rust toolchain (rustup)
- `archiso` package for ISO building

### Building

```bash
# Install dependencies
make install-deps

# Build the desktop shell
make shell

# Build the full ISO
make iso
```

## Project Areas

| Area | Language | Directory |
|------|----------|-----------|
| Desktop Shell | Rust | `shell/` |
| Build System | Bash | `build/` |
| Installer | Bash | `installer/` |
| Compat Layers | Bash | `compat/` |
| Configuration | TOML | `config/`, `shell/assets/` |
| Documentation | Markdown | `docs/` |

## Code Style

- **Rust**: Follow `rustfmt` defaults
- **Bash**: Use `shellcheck` for linting
- **Commits**: Use conventional commits (`feat:`, `fix:`, `docs:`, etc.)

## License

By contributing, you agree that your contributions will be licensed under GPL-3.0.
