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
class BlogPostPage extends StatefulComponent {
  final String slug;

  const BlogPostPage({required this.slug, super.key});

  @override
  State<BlogPostPage> createState() => _BlogPostPageState();
}

class _BlogPostPageState extends State<BlogPostPage> {
  SiteData _data = defaultSiteData;
  bool _isLoading = true;
  late String _resolvedSlug;

  @override
  void initState() {
    super.initState();
    _resolvedSlug = component.slug;
    if (kIsWeb) {
      if (_resolvedSlug.isEmpty) {
        _resolvedSlug = Uri.base.queryParameters['slug'] ?? '';
      }
      try {
        final cached = web.window.localStorage.getItem('cached_site_data');
        if (cached != null && cached.isNotEmpty) {
          final decoded = jsonDecode(cached) as Map<String, dynamic>;
          final parsed = SiteData.fromJson(decoded);
          if (parsed.blog.isNotEmpty) {
            _data = parsed;
            _isLoading = false;
          }
        }
      } catch (_) {}
      _loadFirebaseData();
    } else {
      _isLoading = false;
    }
  }

  void _loadFirebaseData() async {
    try {
      final liveData = await FirebaseService.fetchSiteData();
      if (mounted) {
        setState(() {
          _data = liveData;
          _isLoading = false;
        });
        final matched = _findPost(liveData.blog);
        if (matched != null && kIsWeb) {
          web.document.title = '${matched.title} | Mohamed Ilham';
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  BlogPost? _findPost(List<BlogPost> posts) {
    final target = _resolvedSlug.trim();
    if (target.isEmpty) return null;
    for (final post in posts) {
      if (post.slug == target) return post;
    }
    return null;
  }

  @override
  Component build(BuildContext context) {
    final post = _findPost(_data.blog);

    if (post == null && _isLoading) {
      return div(
        classes:
            'min-h-screen bg-[#0A0A0C] text-[#F4F4F6] flex flex-col justify-between relative',
        [
          const AmbientBackground(),
          div(classes: 'relative z-10 flex-1 flex flex-col justify-between', [
            div([
              const Navigation(),
              main_(
                classes:
                    'pt-32 pb-24 px-6 max-w-4xl mx-auto space-y-6 w-full animate-pulse',
                [
                  div(classes: 'h-6 w-32 rounded bg-[#1A1A22]', []),
                  div(classes: 'h-12 w-3/4 rounded-xl bg-[#1A1A22]', []),
                  div(classes: 'h-64 w-full rounded-2xl bg-[#121216]', []),
                ],
              ),
            ]),
            const Footer(),
          ]),
        ],
      );
    }

    if (post == null) {
      return div(
        classes:
            'min-h-screen bg-[#0A0A0C] text-[#F4F4F6] flex flex-col justify-between relative',
        [
          const AmbientBackground(),
          div(classes: 'relative z-10 flex-1 flex flex-col justify-between', [
            const Navigation(),
            main_(classes: 'pt-32 pb-24 px-6 text-center space-y-6', [
              h1(classes: 'text-4xl font-bold text-white', [
                Component.text('Article Not Found'),
              ]),
              p(classes: 'text-[#8A8A93]', [
                Component.text('The requested blog post does not exist.'),
              ]),
              Link(
                to: '/blog',
                classes:
                    'inline-block px-4 py-2 rounded-lg bg-[#2563EB] hover:bg-[#1D4ED8] text-white font-medium',
                child: Component.text('← Back to Blog'),
              ),
            ]),
            const Footer(),
          ]),
        ],
      );
    }

    final coverUrl = getDriveViewUrl(post.coverImage, width: 1200);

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
              article(
                classes:
                    'pt-32 pb-24 px-6 max-w-4xl mx-auto space-y-10 w-full',
                [
                  // Back link
                  Link(
                    to: '/blog',
                    classes:
                        'inline-flex items-center gap-2 text-sm text-[#38BDF8] hover:underline',
                    child: Component.text('← Back to all articles'),
                  ),

                  // Header
                  div(
                    classes: 'space-y-4 border-b border-white/[0.08] pb-8',
                    [
                      div(
                        classes:
                            'font-mono flex flex-wrap items-center gap-3 text-xs text-[#A1A1AA]',
                        [
                          span([Component.text(post.publishedAt)]),
                          span([Component.text('•')]),
                          for (var tag in post.tags)
                            span(
                              classes:
                                  'px-2.5 py-0.5 rounded-full bg-[#111115] text-[#D4D4D8] border border-white/[0.1]',
                              [Component.text(tag)],
                            ),
                        ],
                      ),
                      h1(
                        classes:
                            'font-display text-3xl sm:text-5xl font-bold text-[#FAFAFA] leading-tight tracking-[-0.03em]',
                        [Component.text(post.title)],
                      ),
                      if (post.excerpt.trim().isNotEmpty)
                        p(
                          classes: 'text-lg text-[#A1A1AA]',
                          [Component.text(post.excerpt)],
                        ),
                    ],
                  ),

                  // Cover Image
                  if (coverUrl.isNotEmpty)
                    div(
                      classes:
                          'rounded-2xl overflow-hidden border border-[#1A1A22] shadow-2xl',
                      [
                        img(
                          src: coverUrl,
                          alt: post.title,
                          classes: 'w-full h-auto max-h-[480px] object-cover',
                          attributes: {
                            'loading': 'lazy',
                            'decoding': 'async',
                            'referrerpolicy': 'no-referrer',
                          },
                        ),
                      ],
                    ),

                  // Article Body (Markdown blocks)
                  div(
                    classes:
                        'max-w-none text-base sm:text-lg text-[#C4C4CC] leading-relaxed space-y-5',
                    _buildMarkdownBlocks(post.content),
                  ),
                ],
              ),
            ]),
            const Footer(),
          ],
        ),
      ],
    );
  }

  List<Component> _buildMarkdownBlocks(String content) {
    final lines = content.replaceAll('\r\n', '\n').split('\n');
    final blocks = <Component>[];
    final orderedPattern = RegExp(r'^\d+\.\s+(.*)$');

    int i = 0;
    while (i < lines.length) {
      final line = lines[i];
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        i++;
        continue;
      }

      // Fenced Code Block
      if (trimmed.startsWith('```')) {
        i++;
        final codeLines = <String>[];
        while (i < lines.length && !lines[i].trim().startsWith('```')) {
          codeLines.add(lines[i]);
          i++;
        }
        if (i < lines.length && lines[i].trim().startsWith('```')) {
          i++;
        }
        blocks.add(
          pre(
            classes:
                'p-4 rounded-xl bg-[#121216] border border-[#2A2A36] text-xs sm:text-sm font-mono overflow-x-auto text-emerald-400',
            [code([Component.text(codeLines.join('\n'))])],
          ),
        );
        continue;
      }

      // Headings
      if (trimmed.startsWith('### ')) {
        blocks.add(
          h4(
            classes: 'text-lg sm:text-xl font-bold text-white pt-3',
            _parseInlineMarkdown(trimmed.substring(4).trim()),
          ),
        );
        i++;
        continue;
      }
      if (trimmed.startsWith('## ')) {
        blocks.add(
          h3(
            classes: 'text-xl sm:text-2xl font-bold text-white pt-4',
            _parseInlineMarkdown(trimmed.substring(3).trim()),
          ),
        );
        i++;
        continue;
      }
      if (trimmed.startsWith('# ')) {
        blocks.add(
          h2(
            classes:
                'text-2xl sm:text-3xl font-bold text-white pt-6 border-b border-[#1A1A22] pb-2',
            _parseInlineMarkdown(trimmed.substring(2).trim()),
          ),
        );
        i++;
        continue;
      }

      // Blockquote (clean rounded inset card without one-sided bar)
      if (trimmed.startsWith('> ')) {
        blocks.add(
          blockquote(
            classes:
                'rounded-xl bg-[#111115] border border-white/[0.1] px-5 py-3.5 italic text-[#D4D4D8]',
            _parseInlineMarkdown(trimmed.substring(2).trim()),
          ),
        );
        i++;
        continue;
      }

      // Unordered List
      if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        final items = <Component>[];
        while (i < lines.length) {
          final current = lines[i].trim();
          if (current.startsWith('- ') || current.startsWith('* ')) {
            items.add(
              li(
                classes: 'leading-relaxed',
                _parseInlineMarkdown(current.substring(2).trim()),
              ),
            );
            i++;
          } else {
            break;
          }
        }
        blocks.add(
          ul(
            classes: 'list-disc pl-6 space-y-2 text-[#C4C4CC]',
            items,
          ),
        );
        continue;
      }

      // Ordered List
      if (orderedPattern.hasMatch(trimmed)) {
        final items = <Component>[];
        while (i < lines.length) {
          final match = orderedPattern.firstMatch(lines[i].trim());
          if (match != null) {
            items.add(
              li(
                classes: 'leading-relaxed',
                _parseInlineMarkdown((match.group(1) ?? '').trim()),
              ),
            );
            i++;
          } else {
            break;
          }
        }
        blocks.add(
          ol(
            classes: 'list-decimal pl-6 space-y-2 text-[#C4C4CC]',
            items,
          ),
        );
        continue;
      }

      // Standard Paragraph (collect consecutive non-empty plain lines)
      final paraLines = <String>[trimmed];
      i++;
      while (i < lines.length) {
        final next = lines[i].trim();
        if (next.isEmpty ||
            next.startsWith('#') ||
            next.startsWith('```') ||
            next.startsWith('> ') ||
            next.startsWith('- ') ||
            next.startsWith('* ') ||
            orderedPattern.hasMatch(next)) {
          break;
        }
        paraLines.add(next);
        i++;
      }
      blocks.add(
        p(
          classes: 'text-[#C4C4CC]',
          _parseInlineMarkdown(paraLines.join(' ')),
        ),
      );
    }

    return blocks;
  }

  List<Component> _parseInlineMarkdown(String text) {
    final tokenPattern = RegExp(r'\*\*(.+?)\*\*|`([^`]+)`');
    final children = <Component>[];
    int lastIndex = 0;

    for (final match in tokenPattern.allMatches(text)) {
      if (match.start > lastIndex) {
        children.add(Component.text(text.substring(lastIndex, match.start)));
      }
      if (match.group(1) != null) {
        children.add(
          strong(
            classes: 'font-semibold text-white',
            [Component.text(match.group(1)!)],
          ),
        );
      } else if (match.group(2) != null) {
        children.add(
          code(
            classes:
                'px-1.5 py-0.5 rounded bg-[#18181F] text-[#7DD3FC] font-mono text-sm border border-white/[0.08]',
            [Component.text(match.group(2)!)],
          ),
        );
      }
      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      children.add(Component.text(text.substring(lastIndex)));
    }
    return children.isEmpty ? [Component.text(text)] : children;
  }
}
