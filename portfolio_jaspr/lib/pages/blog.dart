import 'dart:convert';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:universal_web/web.dart' as web;

import '../components/ambient_background.dart';
import '../components/footer.dart';
import '../components/navigation.dart';
import '../core/services/firebase_service.dart';
import '../core/utils/drive_utils.dart';
import '../data/portfolio_data.dart';
import '../models/portfolio_items.dart';
import '../models/site_data.dart';

@client
class Blog extends StatefulComponent {
  const Blog({super.key});

  @override
  State<Blog> createState() => _BlogState();
}

class _BlogState extends State<Blog> {
  SiteData _data = defaultSiteData;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      try {
        final cached = web.window.localStorage.getItem('cached_site_data');
        if (cached != null && cached.isNotEmpty) {
          final decoded = jsonDecode(cached) as Map<String, dynamic>;
          final parsed = SiteData.fromJson(decoded);
          if (parsed.blog.isNotEmpty) {
            _data = parsed;
          }
        }
      } catch (_) {}
      _loadFirebaseData();
    }
  }

  void _loadFirebaseData() async {
    try {
      final liveData = await FirebaseService.fetchSiteData();
      if (mounted) {
        setState(() => _data = liveData);
        if (kIsWeb && liveData.profile.heroPhoto.isNotEmpty) {
          try {
            web.window.localStorage.setItem(
              'cached_site_data',
              jsonEncode(liveData.toJson()),
            );
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  String _postRoute(BlogPost post) {
    final isStaticPrerendered =
        defaultSiteData.blog.any((staticPost) => staticPost.slug == post.slug);
    if (isStaticPrerendered) {
      return '/blog/${post.slug}';
    }
    return '/blog/read?slug=${Uri.encodeComponent(post.slug)}';
  }

  @override
  Component build(BuildContext context) {
    final posts = _data.blog.where((post) => post.published).toList();

    return div(
      classes:
          'min-h-screen bg-[#09090B] text-[#FAFAFA] flex flex-col justify-between relative',
      [
        const AmbientBackground(),
        div(
          classes:
              'relative z-10 flex-1 flex flex-col justify-between min-h-screen',
          [
            div([
              const Navigation(),
              main_(
                classes:
                    'pt-32 pb-24 px-6 max-w-6xl mx-auto space-y-12 w-full',
                [
                  // Clean Heading (No eyebrow cliché)
                  div(classes: 'space-y-4 max-w-2xl', [
                    h1(
                      classes:
                          'font-display text-4xl sm:text-5xl lg:text-6xl font-bold tracking-[-0.03em] text-[#FAFAFA]',
                      [Component.text('Articles & Insights')],
                    ),
                    p(classes: 'text-base sm:text-lg text-[#A1A1AA]', [
                      Component.text(
                        'Deep dives into Flutter internals, full-stack Dart architecture, and modern cross-platform engineering.',
                      ),
                    ]),
                  ]),

                  if (posts.isEmpty)
                    div(
                      classes:
                          'p-12 rounded-2xl bg-[#111115] border border-white/[0.08] text-center space-y-2',
                      [
                        h3(
                          classes: 'text-lg font-bold text-white',
                          [Component.text('No published articles yet')],
                        ),
                        p(
                          classes: 'text-sm text-[#A1A1AA]',
                          [
                            Component.text(
                              'Publish articles in the Admin Console to share them here.',
                            ),
                          ],
                        ),
                      ],
                    )
                  else
                    // Posts List
                    div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-8', [
                      for (var post in posts) _buildPostCard(post),
                    ]),
                ],
              ),
            ]),
            const Footer(),
          ],
        ),
      ],
    );
  }

  String _resolveExcerpt(BlogPost post) {
    final explicit = post.excerpt.trim();
    if (explicit.isNotEmpty) return explicit;
    final cleaned = post.content
        .replaceAll(RegExp(r'```[\s\S]*?```'), ' ')
        .replaceAll(RegExp(r'[#*>`]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length <= 160) return cleaned;
    return '${cleaned.substring(0, 157)}...';
  }

  Component _buildPostCard(BlogPost post) {
    final coverUrl = getDriveViewUrl(post.coverImage, width: 800);
    final route = _postRoute(post);
    final excerpt = _resolveExcerpt(post);

    return div(
      classes:
          'flex flex-col rounded-2xl bg-[#111115] border border-white/[0.08] overflow-hidden hover:border-[#38BDF8]/45 transition-colors shadow-[0_12px_32px_-16px_rgba(0,0,0,0.65)] group',
      [
        if (coverUrl.isNotEmpty)
          div(
            classes: 'h-48 w-full overflow-hidden bg-[#09090B]',
            [
              img(
                src: coverUrl,
                alt: post.title,
                classes:
                    'w-full h-full object-cover group-hover:scale-105 transition-transform duration-500',
                attributes: {
                  'loading': 'lazy',
                  'decoding': 'async',
                  'referrerpolicy': 'no-referrer',
                },
              ),
            ],
          ),
        div(
          classes:
              'p-6 sm:p-8 flex-1 flex flex-col justify-between space-y-6',
          [
            div(classes: 'space-y-3', [
              div(
                classes: 'font-mono flex items-center gap-3 text-xs text-[#A1A1AA]',
                [
                  span([Component.text(post.publishedAt)]),
                  span([Component.text('•')]),
                  span(
                    classes: 'text-[#38BDF8] font-medium',
                    [
                      Component.text(
                        post.tags.isNotEmpty ? post.tags.first : 'Article',
                      ),
                    ],
                  ),
                ],
              ),
              h2(
                classes:
                    'font-display text-xl font-bold text-[#FAFAFA] group-hover:text-[#38BDF8] transition-colors',
                [Component.text(post.title)],
              ),
              if (excerpt.isNotEmpty)
                p(
                  classes:
                      'text-sm text-[#B4B4BC] leading-relaxed line-clamp-3',
                  [Component.text(excerpt)],
                ),
            ]),
            div(
              classes: 'pt-4 border-t border-white/[0.07]',
              [
                Link(
                  to: route,
                  classes:
                      'inline-flex items-center gap-2 text-sm font-semibold text-[#38BDF8] hover:underline',
                  child: Component.text('Read full story →'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
