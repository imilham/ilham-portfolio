// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:portfolio_jaspr/constants/theme.dart' as _theme;
import 'package:portfolio_jaspr/pages/admin.dart' as _admin;
import 'package:portfolio_jaspr/pages/blog.dart' as _blog;
import 'package:portfolio_jaspr/pages/blog_post.dart' as _blog_post;
import 'package:portfolio_jaspr/pages/home.dart' as _home;
import 'package:portfolio_jaspr/pages/projects.dart' as _projects;
import 'package:portfolio_jaspr/app.dart' as _app;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _admin.AdminPage: ClientTarget<_admin.AdminPage>('admin'),
    _blog.Blog: ClientTarget<_blog.Blog>('blog'),
    _blog_post.BlogPostPage: ClientTarget<_blog_post.BlogPostPage>(
      'blog_post',
      params: __blog_postBlogPostPage,
    ),
    _home.Home: ClientTarget<_home.Home>('home'),
    _projects.ProjectsPage: ClientTarget<_projects.ProjectsPage>('projects'),
  },
  styles: () => [..._theme.styles, ..._app.App.styles],
);

Map<String, Object?> __blog_postBlogPostPage(_blog_post.BlogPostPage c) => {
  'slug': c.slug,
};
