// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:portfolio_jaspr/pages/admin.dart' deferred as _admin;
import 'package:portfolio_jaspr/pages/home.dart' deferred as _home;
import 'package:portfolio_jaspr/pages/projects.dart' deferred as _projects;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  clients: {
    'admin': ClientLoader(
      (p) => _admin.AdminPage(),
      loader: _admin.loadLibrary,
    ),
    'home': ClientLoader((p) => _home.Home(), loader: _home.loadLibrary),
    'projects': ClientLoader(
      (p) => _projects.ProjectsPage(),
      loader: _projects.loadLibrary,
    ),
  },
);
