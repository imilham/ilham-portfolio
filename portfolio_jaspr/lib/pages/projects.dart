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
          'min-h-screen bg-[#020204] text-[#F4F4F6] flex flex-col justify-between relative selection:bg-[#AB4AFF] selection:text-white',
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
                          'inline-flex items-center gap-2 text-xs sm:text-sm font-medium text-[#A1A1AA] hover:text-[#AB4AFF] transition-colors',
                      child: Component.text('← Back to Home'),
                    ),
                    div(
                      classes:
                          'flex flex-col sm:flex-row sm:items-end justify-between gap-4',
                      [
                        div(classes: 'space-y-3 max-w-2xl', [
                          span(
                            classes:
                                'text-xs font-semibold text-[#AB4AFF] uppercase tracking-wider',
                            [Component.text('Project Archive')],
                          ),
                          h1(
                            classes:
                                'text-4xl sm:text-6xl font-extrabold tracking-tight text-white',
                            [
                              Component.text('All '),
                              span(
                                classes: 'text-[#AB4AFF]',
                                [Component.text('Projects')],
                              ),
                            ],
                          ),
                          p(
                            classes: 'text-base sm:text-lg text-[#8A8A93]',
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
                                'inline-flex items-center gap-2 self-start sm:self-auto px-4 py-2 rounded-xl bg-[#111116]/90 border border-[#1E1E28] text-xs font-semibold text-[#C4C4CC]',
                            [
                              span(
                                classes:
                                    'w-2 h-2 rounded-full bg-[#AB4AFF]',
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
                          'p-4 sm:p-5 rounded-2xl bg-[#111116]/80 backdrop-blur-md border border-[#1E1E28] space-y-4',
                      [
                        div(classes: 'relative', [
                          input<String>(
                            type: InputType.text,
                            value: _searchQuery,
                            onInput: (val) =>
                                setState(() => _searchQuery = val),
                            classes:
                                'w-full px-4 py-3 bg-[#09090D] border border-[#242432] rounded-xl text-sm text-white placeholder-[#6B6B76] focus:border-[#AB4AFF] focus:outline-none transition-colors',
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
                                    ? 'px-3.5 py-1.5 rounded-lg text-xs font-semibold bg-[#AB4AFF] text-white shadow-md shadow-[#AB4AFF]/25 transition-all cursor-pointer'
                                    : 'px-3.5 py-1.5 rounded-lg text-xs font-medium bg-white/[0.04] hover:bg-white/[0.09] text-[#C4C4CC] border border-white/[0.07] transition-all cursor-pointer',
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
                              'h-56 rounded-2xl bg-[#111116]/80 border border-[#1E1E28] animate-pulse p-6',
                          [],
                        ),
                    ])
                  else if (allProjects.isEmpty)
                    div(
                      classes:
                          'p-12 rounded-2xl bg-[#111116]/80 border border-[#1E1E28] text-center space-y-3',
                      [
                        h3(
                          classes: 'text-lg font-bold text-white',
                          [Component.text('No projects published yet')],
                        ),
                        p(
                          classes: 'text-sm text-[#8A8A93]',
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
                          'p-12 rounded-2xl bg-[#111116]/80 border border-[#1E1E28] text-center space-y-4',
                      [
                        h3(
                          classes: 'text-lg font-bold text-white',
                          [Component.text('No matching projects found')],
                        ),
                        p(
                          classes: 'text-sm text-[#8A8A93]',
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
                              'px-4 py-2 rounded-xl text-xs font-semibold bg-[#AB4AFF] hover:bg-[#9732f0] text-white transition-colors cursor-pointer',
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
