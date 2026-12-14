import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import '../models/portfolio_items.dart';
import '../core/utils/drive_utils.dart';

String projectGridClasses(int count) {
  if (count == 1) {
    return 'grid grid-cols-1 max-w-xl gap-6';
  }
  if (count == 2 || count == 4) {
    return 'grid grid-cols-1 md:grid-cols-2 gap-6';
  }
  return 'grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6';
}

String normalizeProjectUrl(String url) => normalizeExternalUrl(url);

String extractProjectHost(String url) => extractHostLabel(url);

({String association, String description}) resolveProjectDisplay(Project project) {
  final explicit = project.associatedWith.trim();
  if (explicit.isNotEmpty) {
    return (association: explicit, description: project.description.trim());
  }

  final trimmedDesc = project.description.trimLeft();
  final newlineIdx = trimmedDesc.indexOf('\n');
  if (newlineIdx > 0) {
    final firstLine = trimmedDesc.substring(0, newlineIdx).trim();
    if (firstLine.toLowerCase().startsWith('associated with ')) {
      final remaining = trimmedDesc.substring(newlineIdx + 1).trimLeft();
      if (remaining.isNotEmpty) {
        return (association: firstLine, description: remaining);
      }
    }
  }

  return (association: '', description: project.description);
}

String projectLogoBoxClasses(Project project, {bool large = false}) {
  final sizeClasses = large
      ? 'w-16 h-16 sm:w-20 sm:h-20 rounded-2xl p-2'
      : 'w-14 h-14 rounded-xl p-1.5';
  final surfaceClasses = project.lightLogoBg
      ? 'bg-white border border-white/80 shadow-sm'
      : 'bg-[#09090B] border border-white/[0.1]';
  return '$sizeClasses $surfaceClasses overflow-hidden shrink-0 flex items-center justify-center';
}

class ProjectCard extends StatelessComponent {
  final Project project;
  final void Function(Project project) onSelect;

  const ProjectCard({
    required this.project,
    required this.onSelect,
    super.key,
  });

  @override
  Component build(BuildContext context) {
    final imageUrl = getDriveViewUrl(project.image, width: 320);
    final liveUrl = normalizeProjectUrl(project.liveUrl);
    final githubUrl = normalizeProjectUrl(project.githubUrl);
    final hostLabel = extractProjectHost(liveUrl);
    final display = resolveProjectDisplay(project);
    final initial =
        project.title.trim().isNotEmpty ? project.title.trim()[0].toUpperCase() : 'P';

    return div(
      classes:
          'relative flex flex-col justify-between gap-5 p-5 sm:p-6 rounded-2xl bg-[#111115] border border-white/[0.08] hover:border-[#38BDF8]/45 shadow-[0_12px_32px_-16px_rgba(0,0,0,0.65)] transition-colors duration-200 group cursor-pointer',
      events: {
        'click': (_) => onSelect(project),
      },
      [
        div(classes: 'space-y-4', [
          // Compact Top Row: App Icon + Title + Featured Pill
          div(classes: 'flex items-start justify-between gap-3', [
            div(classes: 'flex items-center gap-3.5 min-w-0', [
              div(
                classes: projectLogoBoxClasses(project),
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
                      classes: 'font-display text-lg font-bold text-[#38BDF8]',
                      [Component.text(initial)],
                    ),
                ],
              ),
              div(classes: 'min-w-0', [
                h3(
                  classes:
                      'font-display text-lg font-bold text-[#FAFAFA] tracking-tight truncate group-hover:text-[#38BDF8] transition-colors',
                  [Component.text(project.title)],
                ),
                if (hostLabel.isNotEmpty)
                  span(
                    classes: 'font-mono text-xs text-[#A1A1AA] truncate block mt-0.5',
                    [Component.text(hostLabel)],
                  ),
                if (display.association.isNotEmpty)
                  span(
                    classes:
                        'inline-flex items-center gap-1.5 text-[11px] font-medium text-[#7DD3FC] mt-1',
                    [
                      span(
                        classes: 'w-1 h-1 rounded-full bg-[#38BDF8] shrink-0',
                        [],
                      ),
                      Component.text(display.association),
                    ],
                  ),
              ]),
            ]),
            if (project.featured)
              span(
                classes:
                    'inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[11px] font-medium bg-[#38BDF8]/10 border border-[#38BDF8]/25 text-[#BAE6FD] shrink-0',
                [
                  span(
                    classes: 'w-1.5 h-1.5 rounded-full bg-[#38BDF8]',
                    [],
                  ),
                  Component.text('Featured'),
                ],
              ),
          ]),

          // Description
          p(
            classes:
                'text-sm text-[#B4B4BC] leading-relaxed line-clamp-3 whitespace-pre-line',
            [Component.text(display.description)],
          ),

          // Tags
          if (project.tags.isNotEmpty)
            div(classes: 'flex flex-wrap gap-1.5', [
              for (var tag in project.tags)
                span(
                  classes:
                      'font-mono px-2.5 py-0.5 rounded-md text-[11px] font-medium bg-white/[0.04] text-[#D4D4D8] border border-white/[0.08]',
                  [Component.text(tag)],
                ),
            ]),
        ]),

        // Compact Footer Actions
        div(
          classes:
              'flex flex-wrap items-center justify-between gap-2.5 pt-3.5 border-t border-white/[0.07]',
          [
            div(classes: 'flex flex-wrap items-center gap-2.5', [
              if (liveUrl.isNotEmpty)
                a(
                  href: liveUrl,
                  target: Target.blank,
                  events: {'click': (e) => e.stopPropagation()},
                  classes:
                      'inline-flex items-center gap-1.5 text-xs font-semibold text-white px-3.5 py-1.5 rounded-lg bg-[#2563EB] hover:bg-[#1D4ED8] transition-colors',
                  [Component.text('View Project ↗')],
                ),
              if (githubUrl.isNotEmpty)
                a(
                  href: githubUrl,
                  target: Target.blank,
                  events: {'click': (e) => e.stopPropagation()},
                  classes:
                      'inline-flex items-center gap-1.5 text-xs font-semibold text-[#D4D4D8] hover:text-white px-3.5 py-1.5 rounded-lg bg-white/[0.04] hover:bg-white/[0.08] border border-white/[0.08] transition-colors',
                  [Component.text('Source Code')],
                ),
            ]),
            span(
              classes:
                  'text-xs font-medium text-[#A1A1AA] group-hover:text-[#38BDF8] transition-colors ml-auto',
              [Component.text('Details →')],
            ),
          ],
        ),
      ],
    );
  }
}

class ProjectDetailModal extends StatelessComponent {
  final Project project;
  final void Function() onClose;

  const ProjectDetailModal({
    required this.project,
    required this.onClose,
    super.key,
  });

  @override
  Component build(BuildContext context) {
    final imageUrl = getDriveViewUrl(project.image, width: 640);
    final liveUrl = normalizeProjectUrl(project.liveUrl);
    final githubUrl = normalizeProjectUrl(project.githubUrl);
    final hostLabel = extractProjectHost(liveUrl);
    final display = resolveProjectDisplay(project);
    final initial =
        project.title.trim().isNotEmpty ? project.title.trim()[0].toUpperCase() : 'P';

    return div(
      classes:
          'fixed inset-0 z-[100] flex items-center justify-center p-4 sm:p-6 bg-black/80 backdrop-blur-md',
      events: {
        'click': (_) => onClose(),
      },
      [
        div(
          classes:
              'relative w-full max-w-2xl max-h-[88vh] overflow-y-auto rounded-2xl bg-[#111115] border border-white/[0.12] shadow-[0_24px_64px_-12px_rgba(0,0,0,0.85)] p-6 sm:p-8 space-y-6',
          events: {
            'click': (e) => e.stopPropagation(),
          },
          [
            // Top bar: Badge + Close Button
            div(classes: 'flex items-center justify-between gap-4', [
              if (project.featured)
                span(
                  classes:
                      'inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-medium bg-[#38BDF8]/10 border border-[#38BDF8]/25 text-[#BAE6FD]',
                  [
                    span(
                      classes: 'w-1.5 h-1.5 rounded-full bg-[#38BDF8]',
                      [],
                    ),
                    Component.text('Featured Project'),
                  ],
                )
              else
                span(
                  classes:
                      'text-xs font-semibold uppercase tracking-wider text-[#A1A1AA]',
                  [Component.text('Project Overview')],
                ),
              button(
                [Component.text('✕')],
                onClick: onClose,
                classes:
                    'w-9 h-9 rounded-lg bg-white/[0.05] hover:bg-white/[0.12] border border-white/[0.1] text-[#D4D4D8] hover:text-white flex items-center justify-center text-sm font-bold transition-colors cursor-pointer',
                attributes: {'aria-label': 'Close project details'},
              ),
            ]),

            // Project Identity Header
            div(classes: 'flex items-center gap-4 sm:gap-5', [
              div(
                classes: projectLogoBoxClasses(project, large: true),
                [
                  if (imageUrl.isNotEmpty)
                    img(
                      src: imageUrl,
                      alt: project.title,
                      classes: 'w-full h-full object-contain rounded-xl',
                      attributes: {'referrerpolicy': 'no-referrer'},
                    )
                  else
                    span(
                      classes: 'font-display text-2xl font-bold text-[#38BDF8]',
                      [Component.text(initial)],
                    ),
                ],
              ),
              div(classes: 'min-w-0 space-y-1', [
                h3(
                  classes: 'font-display text-2xl sm:text-3xl font-bold text-[#FAFAFA] tracking-tight',
                  [Component.text(project.title)],
                ),
                if (hostLabel.isNotEmpty)
                  div(
                    classes: 'font-mono text-xs sm:text-sm text-[#38BDF8] font-medium',
                    [Component.text(hostLabel)],
                  ),
                if (display.association.isNotEmpty)
                  div(
                    classes:
                        'inline-flex items-center gap-1.5 text-xs font-medium text-[#7DD3FC] pt-0.5',
                    [
                      span(
                        classes: 'w-1.5 h-1.5 rounded-full bg-[#38BDF8] shrink-0',
                        [],
                      ),
                      Component.text(display.association),
                    ],
                  ),
              ]),
            ]),

            // Full Untruncated Description
            div(classes: 'space-y-2', [
              div(
                classes:
                    'text-[11px] font-semibold uppercase tracking-wider text-[#A1A1AA]',
                [Component.text('About the Project')],
              ),
              p(
                classes:
                    'text-sm sm:text-base text-[#D4D4D8] leading-[1.7] whitespace-pre-line',
                [Component.text(display.description)],
              ),
            ]),

            // Tech Stack
            if (project.tags.isNotEmpty)
              div(classes: 'space-y-2.5', [
                div(
                  classes:
                      'text-[11px] font-semibold uppercase tracking-wider text-[#A1A1AA]',
                  [Component.text('Tech Stack')],
                ),
                div(classes: 'flex flex-wrap gap-2', [
                  for (var tag in project.tags)
                    span(
                      classes:
                          'font-mono px-3 py-1 rounded-lg text-xs font-medium bg-white/[0.04] text-[#FAFAFA] border border-white/[0.08]',
                      [Component.text(tag)],
                    ),
                ]),
              ]),

            // Modal Footer Links
            div(
              classes:
                  'flex flex-wrap items-center justify-between gap-3 pt-4 border-t border-white/[0.08]',
              [
                div(classes: 'flex flex-wrap items-center gap-3', [
                  if (liveUrl.isNotEmpty)
                    a(
                      href: liveUrl,
                      target: Target.blank,
                      classes:
                          'inline-flex items-center gap-1.5 text-xs sm:text-sm font-semibold text-white px-5 py-2.5 rounded-xl bg-[#2563EB] hover:bg-[#1D4ED8] transition-colors shadow-[0_8px_20px_-6px_rgba(37,99,235,0.45)]',
                      [Component.text('View Live Project ↗')],
                    ),
                  if (githubUrl.isNotEmpty)
                    a(
                      href: githubUrl,
                      target: Target.blank,
                      classes:
                          'inline-flex items-center gap-1.5 text-xs sm:text-sm font-semibold text-[#D4D4D8] hover:text-white px-5 py-2.5 rounded-xl bg-white/[0.05] hover:bg-white/[0.1] border border-white/[0.1] transition-colors',
                      [Component.text('Source Code')],
                    ),
                ]),
                button(
                  [Component.text('Close')],
                  onClick: onClose,
                  classes:
                      'text-xs font-semibold text-[#A1A1AA] hover:text-white px-4 py-2 rounded-xl border border-white/[0.1] hover:bg-white/[0.05] transition-colors cursor-pointer ml-auto',
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
