import 'dart:convert';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:universal_web/web.dart' as web;

import '../components/ambient_background.dart';
import '../components/footer.dart';
import '../components/navigation.dart';
import '../components/project_card.dart';
import '../core/services/firebase_service.dart';
import '../data/portfolio_data.dart';
import '../models/portfolio_items.dart';
import '../models/site_data.dart';

@client
class ProjectsPage extends StatefulComponent {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  SiteData _data = defaultSiteData;
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedTag = 'All';
  Project? _selectedProject;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      try {
        final cached = web.window.localStorage.getItem('cached_site_data');
        if (cached != null && cached.isNotEmpty) {
          final decoded = jsonDecode(cached) as Map<String, dynamic>;
          final parsed = SiteData.fromJson(decoded);
          if (parsed.projects.isNotEmpty) {
            _data = parsed;
            _isLoading = false;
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
        setState(() {
          _data = liveData;
          _isLoading = false;
        });
        if (kIsWeb && liveData.profile.heroPhoto.isNotEmpty) {
          try {
            web.window.localStorage.setItem(
              'cached_site_data',
              jsonEncode(liveData.toJson()),
            );
          } catch (_) {}
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<String> _collectFilterTags(List<Project> projects) {
    final seen = <String>{};
    final tags = <String>['All'];
    for (final project in projects) {
      for (final rawTag in project.tags) {
        final trimmed = rawTag.trim();
        if (trimmed.isEmpty) continue;
        final key = trimmed.toLowerCase();
        if (seen.add(key)) {
          tags.add(trimmed);
        }
      }
    }
    return tags;
  }

  List<Project> _filterProjects(List<Project> projects) {
    final query = _searchQuery.trim().toLowerCase();
    final activeTag = _selectedTag.toLowerCase();

    return projects.where((project) {
      final matchesTag = activeTag == 'all' ||
          project.tags.any((t) => t.trim().toLowerCase() == activeTag);
      if (!matchesTag) return false;

      if (query.isEmpty) return true;
      return project.title.toLowerCase().contains(query) ||
          project.associatedWith.toLowerCase().contains(query) ||
          project.description.toLowerCase().contains(query) ||
          project.tags.any((t) => t.toLowerCase().contains(query));
    }).toList();
  }

  @override
  Component build(BuildContext context) {
    final allProjects = _data.projects;
    final filterTags = _collectFilterTags(allProjects);
    final filteredProjects = _filterProjects(allProjects);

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
                    'pt-32 pb-24 px-6 max-w-7xl mx-auto space-y-10 w-full',
                [
                  // Back Navigation + Header
                  div(classes: 'space-y-6', [
                    Link(
                      to: '/',
                      classes:
                          'inline-flex items-center gap-2 text-xs sm:text-sm font-medium text-[#A1A1AA] hover:text-[#38BDF8] transition-colors',
                      child: Component.text('← Back to Home'),
                    ),
                    div(
                      classes:
                          'flex flex-col sm:flex-row sm:items-end justify-between gap-4',
                      [
                        div(classes: 'space-y-3 max-w-2xl', [
                          h1(
                            classes:
                                'font-display text-4xl sm:text-5xl lg:text-6xl font-bold tracking-[-0.03em] text-[#FAFAFA]',
                            [Component.text('Projects')],
                          ),
                          p(
                            classes: 'text-base sm:text-lg text-[#A1A1AA]',
                            [
                              Component.text(
                                'Production mobile applications, backend systems, and client engineering builds.',
                              ),
                            ],
                          ),
                        ]),
                        if (allProjects.isNotEmpty)
                          div(
                            classes:
                                'font-mono tabular-nums inline-flex items-center gap-2 self-start sm:self-auto px-4 py-2 rounded-xl bg-[#111115] border border-white/[0.1] text-xs font-medium text-[#D4D4D8]',
                            [
                              span(
                                classes:
                                    'w-2 h-2 rounded-full bg-[#38BDF8]',
                                [],
                              ),
                              Component.text(
                                '${filteredProjects.length} of ${allProjects.length} Projects',
                              ),
                            ],
                          ),
                      ],
                    ),
                  ]),

                  // Search & Tech Filter Controls
                  if (allProjects.isNotEmpty)
                    div(
                      classes:
                          'p-4 sm:p-5 rounded-2xl bg-[#111115] border border-white/[0.08] space-y-4',
                      [
                        div(classes: 'relative', [
                          input<String>(
                            type: InputType.text,
                            value: _searchQuery,
                            onInput: (val) =>
                                setState(() => _searchQuery = val),
                            classes:
                                'w-full px-4 py-3 bg-[#09090B] border border-white/[0.12] rounded-xl text-sm text-[#FAFAFA] placeholder-[#71717A] focus:border-[#38BDF8] focus:outline-none transition-colors',
                            attributes: {
                              'placeholder':
                                  'Search projects by title, stack, or description...',
                            },
                          ),
                        ]),
                        if (filterTags.length > 1)
                          div(classes: 'flex flex-wrap gap-2', [
                            for (var tag in filterTags)
                              button(
                                [Component.text(tag)],
                                onClick: () =>
                                    setState(() => _selectedTag = tag),
                                classes: _selectedTag.toLowerCase() ==
                                        tag.toLowerCase()
                                    ? 'font-mono px-3.5 py-1.5 rounded-lg text-xs font-semibold bg-[#2563EB] text-white transition-colors cursor-pointer'
                                    : 'font-mono px-3.5 py-1.5 rounded-lg text-xs font-medium bg-white/[0.04] hover:bg-white/[0.08] text-[#D4D4D8] border border-white/[0.08] transition-colors cursor-pointer',
                              ),
                          ]),
                      ],
                    ),

                  // Projects Content States
                  if (_isLoading && allProjects.isEmpty)
                    div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-6', [
                      for (int i = 0; i < 2; i++)
                        div(
                          classes:
                              'h-56 rounded-2xl bg-[#111115] border border-white/[0.08] animate-pulse p-6',
                          [],
                        ),
                    ])
                  else if (allProjects.isEmpty)
                    div(
                      classes:
                          'p-12 rounded-2xl bg-[#111115] border border-white/[0.08] text-center space-y-3',
                      [
                        h3(
                          classes: 'text-lg font-bold text-white',
                          [Component.text('No projects published yet')],
                        ),
                        p(
                          classes: 'text-sm text-[#A1A1AA]',
                          [
                            Component.text(
                              'Projects added in your Admin Console will appear here automatically.',
                            ),
                          ],
                        ),
                      ],
                    )
                  else if (filteredProjects.isEmpty)
                    div(
                      classes:
                          'p-12 rounded-2xl bg-[#111115] border border-white/[0.08] text-center space-y-4',
                      [
                        h3(
                          classes: 'text-lg font-bold text-white',
                          [Component.text('No matching projects found')],
                        ),
                        p(
                          classes: 'text-sm text-[#A1A1AA]',
                          [
                            Component.text(
                              'Try clearing your search or selecting a different technology tag.',
                            ),
                          ],
                        ),
                        button(
                          [Component.text('Reset Filters')],
                          onClick: () => setState(() {
                            _searchQuery = '';
                            _selectedTag = 'All';
                          }),
                          classes:
                              'px-4 py-2 rounded-xl text-xs font-semibold bg-[#2563EB] hover:bg-[#1D4ED8] text-white transition-colors cursor-pointer',
                        ),
                      ],
                    )
                  else
                    div(classes: projectGridClasses(filteredProjects.length), [
                      for (var project in filteredProjects)
                        ProjectCard(
                          project: project,
                          onSelect: (selected) =>
                              setState(() => _selectedProject = selected),
                        ),
                    ]),
                ],
              ),
            ]),
            const Footer(),
          ],
        ),

        // Quick-View Project Detail Modal
        if (_selectedProject != null)
          ProjectDetailModal(
            project: _selectedProject!,
            onClose: () => setState(() => _selectedProject = null),
          ),
      ],
    );
  }
}
