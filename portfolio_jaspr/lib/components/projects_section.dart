import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import '../models/portfolio_items.dart';
import '../core/utils/drive_utils.dart';

class ProjectsSection extends StatelessComponent {
  final List<Project> projects;

  const ProjectsSection({required this.projects, super.key});

  @override
  Component build(BuildContext context) {
    final displayProjects = projects.where((proj) => proj.featured).isNotEmpty
        ? projects.where((proj) => proj.featured).toList()
        : projects;

    if (displayProjects.isEmpty) {
      return div([]);
    }

    return section(
      id: 'projects',
      classes: 'py-24 px-6 bg-transparent border-t border-[#1A1A22]/60',
      [
        div(classes: 'max-w-7xl mx-auto space-y-16', [
          // Header
          div(classes: 'space-y-3', [
            span(
              classes:
                  'text-xs font-semibold text-[#AB4AFF] uppercase tracking-wider',
              [Component.text('Portfolio Showcase')],
            ),
            h2(
              classes:
                  'text-3xl sm:text-5xl font-bold tracking-tight text-white',
              [
                Component.text('Featured '),
                span(classes: 'text-[#AB4AFF]', [Component.text('Projects')]),
              ],
            ),
            p(
              classes: 'text-base sm:text-lg text-[#8A8A93] max-w-2xl',
              [
                Component.text(
                  'A curated collection of mobile applications, web architectures, and open-source contributions.',
                ),
              ],
            ),
          ]),

          // Projects Grid (Adaptive columns so 1-2 projects never leave awkward empty voids)
          div(classes: _gridClasses(displayProjects.length), [
            for (var project in displayProjects) _projectCard(project),
          ]),
        ]),
      ],
    );
  }

  String _gridClasses(int count) {
    if (count == 1) {
      return 'grid grid-cols-1 max-w-2xl mx-auto gap-8';
    }
    if (count == 2 || count == 4) {
      return 'grid grid-cols-1 md:grid-cols-2 gap-8';
    }
    return 'grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8';
  }

  String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty || trimmed == '#') return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  Component _projectCard(Project project) {
    final imageUrl = getDriveViewUrl(project.image, width: 900);
    final liveUrl = _normalizeUrl(project.liveUrl);
    final githubUrl = _normalizeUrl(project.githubUrl);
    final initial =
        project.title.trim().isNotEmpty ? project.title.trim()[0].toUpperCase() : 'P';

    return div(
      classes:
          'relative flex flex-col rounded-2xl bg-[#0D0D12]/90 backdrop-blur-md border border-white/[0.08] overflow-hidden hover:border-[#AB4AFF]/50 hover:shadow-[0_0_40px_-10px_rgba(171,74,255,0.28)] hover:-translate-y-1 transition-all duration-300 group',
      [
        // Studio Media Stage (Ambient blurred backdrop + crisp uncropped foreground)
        div(
          classes:
              'relative h-56 sm:h-64 w-full overflow-hidden bg-[#09090D] border-b border-white/[0.06] flex items-center justify-center',
          [
            if (imageUrl.isNotEmpty) ...[
              // Soft ambient color bleed from project artwork
              img(
                src: imageUrl,
                alt: '',
                classes:
                    'absolute inset-0 w-full h-full object-cover scale-125 blur-2xl opacity-35 saturate-150 pointer-events-none select-none',
                attributes: {
                  'aria-hidden': 'true',
                  'loading': 'lazy',
                  'decoding': 'async',
                  'referrerpolicy': 'no-referrer',
                },
              ),
              // Subtle vignette so edges blend into card
              div(
                classes:
                    'absolute inset-0 bg-gradient-to-t from-[#0D0D12] via-[#0D0D12]/20 to-black/20 pointer-events-none',
                [],
              ),
              // Uncropped crisp foreground artwork / app logo
              div(
                classes:
                    'relative z-10 w-full h-full p-5 sm:p-6 flex items-center justify-center',
                [
                  img(
                    src: imageUrl,
                    alt: project.title,
                    classes:
                        'max-h-full max-w-full w-auto h-auto object-contain rounded-xl shadow-2xl group-hover:scale-[1.04] transition-transform duration-500',
                    attributes: {
                      'loading': 'lazy',
                      'decoding': 'async',
                      'referrerpolicy': 'no-referrer',
                    },
                  ),
                ],
              ),
            ] else ...[
              div(
                classes:
                    'absolute inset-0 bg-gradient-to-br from-[#AB4AFF]/15 via-[#09090D] to-[#38BDF8]/10',
                [],
              ),
              div(
                classes:
                    'relative z-10 w-16 h-16 rounded-2xl bg-white/[0.05] border border-white/[0.1] flex items-center justify-center text-2xl font-extrabold text-[#AB4AFF]',
                [Component.text(initial)],
              ),
            ],

            if (project.featured)
              div(
                classes:
                    'absolute top-3.5 right-3.5 z-20 inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-[11px] font-semibold tracking-wide bg-[#0A0A0E]/85 backdrop-blur-md border border-[#AB4AFF]/40 text-[#E9D5FF] shadow-lg',
                [
                  span(
                    classes: 'w-1.5 h-1.5 rounded-full bg-[#AB4AFF]',
                    [],
                  ),
                  Component.text('Featured'),
                ],
              ),
          ],
        ),

        // Content
        div(classes: 'p-6 sm:p-7 flex-1 flex flex-col justify-between space-y-6', [
          div(classes: 'space-y-3.5', [
            h3(
              classes:
                  'text-xl sm:text-2xl font-bold text-white tracking-tight group-hover:text-[#C084FC] transition-colors',
              [Component.text(project.title)],
            ),
            p(
              classes: 'text-sm text-[#9E9EA9] leading-relaxed line-clamp-4',
              [Component.text(project.description)],
            ),
            // Tags
            if (project.tags.isNotEmpty)
              div(classes: 'flex flex-wrap gap-2 pt-2', [
                for (var tag in project.tags)
                  span(
                    classes:
                        'px-2.5 py-1 rounded-lg text-[11px] font-medium bg-white/[0.04] text-[#D4D4DC] border border-white/[0.07] group-hover:border-[#AB4AFF]/20 transition-colors',
                    [Component.text(tag)],
                  ),
              ]),
          ]),

          // Actions
          if (liveUrl.isNotEmpty || githubUrl.isNotEmpty)
            div(classes: 'flex flex-wrap items-center gap-3 pt-4 border-t border-white/[0.07]', [
              if (liveUrl.isNotEmpty)
                a(
                  href: liveUrl,
                  target: Target.blank,
                  classes:
                      'inline-flex items-center gap-1.5 text-xs font-semibold text-white px-4 py-2.5 rounded-xl bg-gradient-to-r from-[#AB4AFF] to-[#8B1FFF] hover:from-[#9732f0] hover:to-[#7812e5] shadow-lg shadow-[#AB4AFF]/20 transition-all',
                  [Component.text('View Project ↗')],
                ),
              if (githubUrl.isNotEmpty)
                a(
                  href: githubUrl,
                  target: Target.blank,
                  classes:
                      'inline-flex items-center gap-1.5 text-xs font-semibold text-[#D4D4DC] hover:text-white px-4 py-2.5 rounded-xl bg-white/[0.04] hover:bg-white/[0.08] border border-white/[0.08] transition-all',
                  [Component.text('Source Code')],
                ),
            ]),
        ]),
      ],
    );
  }
}
