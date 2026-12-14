import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'data/portfolio_data.dart';
import 'pages/home.dart';
import 'pages/projects.dart';
import 'pages/blog.dart';
import 'pages/blog_post.dart';
import 'pages/privacy.dart';
import 'pages/terms.dart';
import 'pages/admin.dart';

class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      classes:
          'min-h-screen bg-[#020204] text-[#F4F4F6] font-sans antialiased selection:bg-[#AB4AFF] selection:text-white',
      [
        Router(routes: [
          Route(
            path: '/',
            title:
                'Mohamed Ilham | Senior Mobile Engineer & Flutter Specialist',
            builder: (context, state) => const Home(),
          ),
          Route(
            path: '/projects',
            title: 'Projects | Mohamed Ilham',
            builder: (context, state) => const ProjectsPage(),
          ),
          Route(
            path: '/blog',
            title: 'Blog | Mohamed Ilham',
            builder: (context, state) => const Blog(),
          ),
          Route(
            path: '/blog/read',
            title: 'Article | Mohamed Ilham',
            builder: (context, state) => const BlogPostPage(slug: ''),
          ),
          Route(
            path: '/privacy',
            title: 'Privacy Policy | Mohamed Ilham',
            builder: (context, state) => const PrivacyPage(),
          ),
          Route(
            path: '/terms',
            title: 'Terms and Conditions | Mohamed Ilham',
            builder: (context, state) => const TermsPage(),
          ),
          Route(
            path: '/adminim',
            title: 'Admin Console | Mohamed Ilham',
            builder: (context, state) => const AdminPage(),
          ),
          // Statically pre-rendered routes for each blog post in SSG mode
          for (var post in defaultSiteData.blog)
            Route(
              path: '/blog/${post.slug}',
              title: '${post.title} | Mohamed Ilham',
              builder: (context, state) => BlogPostPage(slug: post.slug),
            ),
        ]),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [];
}
