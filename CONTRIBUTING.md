# Contributing to `flutter_timegrid`

Thank you for your interest in contributing to `flutter_timegrid`!

## Setup

1. Ensure you have Flutter `>=3.47.0` and Dart `>=3.13.0` installed.
2. Clone the repository and fetch dependencies:
   ```bash
   git clone https://github.com/AsadAli629/flutter_timegrid.git
   cd flutter_timegrid
   flutter pub get
   ```
3. To run the example app:
   ```bash
   cd example
   flutter pub get
   flutter run
   ```

## Formatting, Analysis, and Tests

Before opening a pull request, please ensure all checks pass:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --exclude-tags golden
```

To run DST transition tests in a DST-observing timezone on Linux/macOS:

```bash
TZ=America/New_York flutter test --tags dst
```

## Pull Request Expectations

- Keep public API changes aligned with [docs/API_DESIGN.md](docs/API_DESIGN.md).
- Add unit or widget tests for all new behavior and bug fixes.
- Add dartdoc comments to all new public classes, methods, and properties (`public_member_api_docs` is enforced).
- Do not introduce new runtime dependencies without prior discussion.
