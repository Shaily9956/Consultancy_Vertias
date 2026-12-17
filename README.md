# my_app

A new Flutter project.

## API services

API requests live in `lib/services/`. Screens call feature services for
authentication, profiles, certifications and consultation, team details,
certificate uploads, and testimonials. Services return the response status and
body so screens can retain their existing loading and error handling.

Most endpoints, including certificate uploads, use `ApiConfig.baseUrl`;
testimonials currently use a separate API host.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
