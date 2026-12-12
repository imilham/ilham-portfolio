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
      classes: 'py-20 px-6 bg-transparent border-t border-[#1A1A22]/60',
      [
        div(classes: 'max-w-7xl mx-auto space-y-12', [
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
      return 'grid grid-cols-1 max-w-xl gap-6';
    }
    if (count == 2 || count == 4) {
      return 'grid grid-cols-1 md:grid-cols-2 gap-6';
    }
    return 'grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6';
  }

  String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty || trimmed == '#') return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  String _extractHost(String url) {
    if (url.isEmpty) return '';
    final host = Uri.tryParse(url)?.host ?? '';
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  Component _projectCard(Project project) {
    final imageUrl = getDriveViewUrl(project.image, width: 320);
    final liveUrl = _normalizeUrl(project.liveUrl);
    final githubUrl = _normalizeUrl(project.githubUrl);
    final hostLabel = _extractHost(liveUrl);
    final initial =
        project.title.trim().isNotEmpty ? project.title.trim()[0].toUpperCase() : 'P';

    return div(
      classes:
          'relative flex flex-col justify-between gap-5 p-5 sm:p-6 rounded-2xl bg-[#111116]/90 backdrop-blur-md border border-[#1E1E28] hover:border-[#AB4AFF]/50 hover:shadow-[0_0_30px_-10px_rgba(171,74,255,0.25)] transition-all duration-300 group',
      [
        div(classes: 'space-y-4', [
          // Compact Top Row: App Icon + Title + Featured Pill
          div(classes: 'flex items-start justify-between gap-3', [
            div(classes: 'flex items-center gap-3.5 min-w-0', [
              div(
                classes:
                    'w-14 h-14 rounded-xl bg-[#09090D] border border-white/[0.08] overflow-hidden shrink-0 flex items-center justify-center p-1.5',
                [
                  if (imageUrl.isNotEmpty)
                    img(
                      src: imageUrl,
                      alt: project.title,
                      classes:
                          'w-full h-full object-contain rounded-lg group-hover:scale-105 transition-transform duration-300',
                      attributes: {
                        'loading': 'lazy',
                        'decoding': 'async',
                        'referrerpolicy': 'no-referrer',
                      },
                    )
                  else
                    span(
                      classes: 'text-lg font-extrabold text-[#AB4AFF]',
                      [Component.text(initial)],
                    ),
                ],
              ),
              div(classes: 'min-w-0', [
                h3(
                  classes:
                      'text-lg font-bold text-white tracking-tight truncate group-hover:text-[#C084FC] transition-colors',
                  [Component.text(project.title)],
                ),
                if (hostLabel.isNotEmpty)
                  span(
                    classes: 'text-xs text-[#8A8A93] truncate block mt-0.5',
                    [Component.text(hostLabel)],
                  ),
              ]),
            ]),
            if (project.featured)
              span(
                classes:
                    'inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[11px] font-semibold bg-[#AB4AFF]/10 border border-[#AB4AFF]/30 text-[#D8B4FE] shrink-0',
                [
                  span(
                    classes: 'w-1.5 h-1.5 rounded-full bg-[#AB4AFF]',
                    [],
                  ),
                  Component.text('Featured'),
                ],
              ),
          ]),

          // Description
          p(
            classes: 'text-sm text-[#9E9EA9] leading-relaxed line-clamp-3',
            [Component.text(project.description)],
          ),

          // Tags
          if (project.tags.isNotEmpty)
            div(classes: 'flex flex-wrap gap-1.5', [
              for (var tag in project.tags)
                span(
                  classes:
                      'px-2.5 py-0.5 rounded-md text-[11px] font-medium bg-white/[0.04] text-[#C4C4CC] border border-white/[0.07]',
                  [Component.text(tag)],
                ),
            ]),
        ]),

        // Compact Footer Actions
        if (liveUrl.isNotEmpty || githubUrl.isNotEmpty)
          div(classes: 'flex flex-wrap items-center gap-2.5 pt-3.5 border-t border-white/[0.06]', [
            if (liveUrl.isNotEmpty)
              a(
                href: liveUrl,
                target: Target.blank,
                classes:
                    'inline-flex items-center gap-1.5 text-xs font-semibold text-white px-3.5 py-1.5 rounded-lg bg-[#AB4AFF] hover:bg-[#9732f0] transition-colors',
                [Component.text('View Project ↗')],
              ),
            if (githubUrl.isNotEmpty)
              a(
                href: githubUrl,
                target: Target.blank,
                classes:
                    'inline-flex items-center gap-1.5 text-xs font-semibold text-[#D4D4DC] hover:text-white px-3.5 py-1.5 rounded-lg bg-white/[0.04] hover:bg-white/[0.08] border border-white/[0.08] transition-colors',
                [Component.text('Source Code')],
              ),
          ]),
      ],
    );
  }
}
