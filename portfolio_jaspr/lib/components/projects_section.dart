import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import '../models/portfolio_items.dart';
import 'project_card.dart';

class ProjectsSection extends StatefulComponent {
  final List<Project> projects;

  const ProjectsSection({required this.projects, super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  Project? _selectedProject;

  @override
  Component build(BuildContext context) {
    if (component.projects.isEmpty) {
      return div([]);
    }

    final featuredProjects =
        component.projects.where((proj) => proj.featured).toList();
    final displayProjects = featuredProjects.isNotEmpty
        ? featuredProjects
        : component.projects.take(4).toList();

    return section(
      id: 'projects',
      classes: 'py-20 px-6 bg-transparent border-t border-[#1A1A22]/60',
      [
        div(classes: 'max-w-7xl mx-auto space-y-12', [
          // Header Row with "View All Projects" Link
          div(
            classes:
                'flex flex-col sm:flex-row sm:items-end justify-between gap-6',
            [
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
                    span(
                      classes: 'text-[#AB4AFF]',
                      [Component.text('Projects')],
                    ),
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
              Link(
                to: '/projects',
                classes:
                    'inline-flex items-center gap-2 self-start sm:self-auto px-4 py-2.5 rounded-xl text-xs sm:text-sm font-semibold text-[#E4E4EA] hover:text-white bg-[#111116]/90 hover:bg-[#1A1A24] border border-[#262634] hover:border-[#AB4AFF]/50 transition-all shrink-0',
                child: Component.text(
                  'View All Projects (${component.projects.length}) →',
                ),
              ),
            ],
          ),

          // Adaptive Compact Projects Grid
          div(classes: projectGridClasses(displayProjects.length), [
            for (var project in displayProjects)
              ProjectCard(
                project: project,
                onSelect: (selected) => setState(() => _selectedProject = selected),
              ),
          ]),
        ]),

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
