# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-02-08

### Added
- Core module for managing Azure Policy definitions from JSON files
- Support for Azure Policy Set Definitions (initiatives) from JSON files
- Automatic recursive discovery of JSON files in nested folder structures
- Support for both subscription and management group scopes
- Automatic resolution of custom policy IDs in initiative references
- Proper destroy ordering with `create_before_destroy` lifecycle
- Comprehensive unit and integration tests
- CI/CD pipeline with linting, validation, and testing
- Examples for default and nested folder structures
