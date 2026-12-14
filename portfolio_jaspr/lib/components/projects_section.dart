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
      classes: 'py-24 px-6 bg-transparent border-t border-white/[0.08]',
      [
        div(classes: 'max-w-7xl mx-auto space-y-12', [
          // Clean Heading Row (No uppercase eyebrow cliché)
          div(
            classes:
                'flex flex-col sm:flex-row sm:items-end justify-between gap-6',
            [
              div(classes: 'space-y-3', [
                h2(
                  classes:
                      'font-display text-3xl sm:text-4xl lg:text-5xl font-bold tracking-[-0.03em] text-[#FAFAFA]',
                  [Component.text('Selected Work')],
                ),
                p(
                  classes: 'text-base sm:text-lg text-[#A1A1AA] max-w-[60ch]',
                  [
                    Component.text(
                      'Shipped mobile applications, product architectures, and production systems.',
                    ),
                  ],
                ),
              ]),
              Link(
                to: '/projects',
                classes:
                    'inline-flex items-center gap-2 self-start sm:self-auto px-4 py-2.5 rounded-xl text-xs sm:text-sm font-semibold text-[#E4E4E7] hover:text-white bg-[#111115] hover:bg-[#18181F] border border-white/[0.12] hover:border-[#38BDF8]/50 transition-colors shrink-0',
                child: Component.text(
                  'All Projects (${component.projects.length}) →',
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
