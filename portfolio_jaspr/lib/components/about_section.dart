import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import '../models/profile.dart';
import '../models/education_experience.dart';
import 'ui_icons.dart';

class AboutSection extends StatelessComponent {
  final Profile profile;
  final List<Education> education;
  final List<Experience> experience;

  const AboutSection({
    required this.profile,
    required this.education,
    required this.experience,
    super.key,
  });

  @override
  Component build(BuildContext context) {
    return section(
      id: 'about',
      classes: 'py-24 px-6 bg-transparent border-t border-white/[0.08]',
      [
        div(classes: 'max-w-7xl mx-auto space-y-16', [
          // Clean Heading (no uppercase eyebrow cliché)
          h2(
            classes:
                'font-display text-3xl sm:text-4xl lg:text-5xl font-bold tracking-[-0.03em] text-[#FAFAFA]',
            [Component.text('About')],
          ),

          // Main 2-column layout: Editorial Bio + Structured Skills/Certifications
          div(classes: 'grid grid-cols-1 lg:grid-cols-12 gap-12', [
            div(
              classes: (profile.skills.isNotEmpty || profile.certifications.isNotEmpty)
                  ? 'lg:col-span-6 space-y-6'
                  : 'lg:col-span-12 space-y-6',
              [
                p(
                  classes:
                      'text-base sm:text-lg text-[#B4B4BC] leading-[1.75] max-w-[65ch]',
                  [Component.text(profile.bio)],
                ),
              ],
            ),

            if (profile.skills.isNotEmpty || profile.certifications.isNotEmpty)
              div(classes: 'lg:col-span-6 space-y-8', [
                if (profile.skills.isNotEmpty)
                  div(classes: 'space-y-4', [
                    h3(
                      classes:
                          'text-sm font-semibold uppercase tracking-wider text-[#A1A1AA]',
                      [Component.text('Technical Stack')],
                    ),
                    div(classes: 'flex flex-wrap gap-2', [
                      for (var skill in profile.skills)
                        span(
                          classes:
                              'font-mono px-3 py-1.5 rounded-lg text-xs font-medium bg-[#111115] text-[#E4E4E7] border border-white/[0.1]',
                          [Component.text(skill)],
                        ),
                    ]),
                  ]),

                if (profile.certifications.isNotEmpty)
                  div(classes: 'space-y-4 pt-4 border-t border-white/[0.08]', [
                    h3(
                      classes:
                          'text-sm font-semibold uppercase tracking-wider text-[#A1A1AA]',
                      [Component.text('Certifications & Accreditations')],
                    ),
                    div(classes: 'space-y-3', [
                      for (var cert in profile.certifications)
                        div(classes: 'flex items-center gap-3', [
                          span(
                            classes: 'text-[#38BDF8]',
                            [UiIcon.check(classes: 'w-4 h-4')],
                          ),
                          span(
                            classes: 'text-sm font-medium text-[#D4D4D8]',
                            [Component.text(cert)],
                          ),
                        ]),
                    ]),
                  ]),
              ]),
          ]),

          // Experience & Education (clean horizontal row dividers, no one-sided bars or emojis)
          if (experience.isNotEmpty || education.isNotEmpty)
            div(classes: 'grid grid-cols-1 md:grid-cols-2 gap-8 pt-4', [
              if (experience.isNotEmpty)
                div(
                  classes:
                      'p-6 sm:p-8 rounded-2xl bg-[#111115] border border-white/[0.08] space-y-5',
                  [
                    h3(
                      classes:
                          'font-display text-lg sm:text-xl font-bold text-[#FAFAFA] flex items-center gap-2.5',
                      [
                        span(
                          classes: 'text-[#38BDF8]',
                          [UiIcon.briefcase(classes: 'w-5 h-5')],
                        ),
                        Component.text('Experience'),
                      ],
                    ),
                    div(classes: 'divide-y divide-white/[0.06]', [
                      for (var exp in experience)
                        div(classes: 'py-4 first:pt-1 last:pb-0 space-y-1.5', [
                          div(
                            classes:
                                'flex flex-wrap justify-between items-baseline gap-2',
                            [
                              h4(
                                classes: 'text-base font-semibold text-[#FAFAFA]',
                                [Component.text(exp.role)],
                              ),
                              span(
                                classes:
                                    'font-mono tabular-nums text-xs text-[#A1A1AA]',
                                [Component.text(exp.period)],
                              ),
                            ],
                          ),
                          div(
                            classes: 'text-sm font-medium text-[#38BDF8]',
                            [Component.text(exp.company)],
                          ),
                          if (exp.description.trim().isNotEmpty)
                            p(
                              classes:
                                  'text-xs sm:text-sm text-[#A1A1AA] leading-relaxed pt-1',
                              [Component.text(exp.description)],
                            ),
                        ]),
                    ]),
                  ],
                ),

              if (education.isNotEmpty)
                div(
                  classes:
                      'p-6 sm:p-8 rounded-2xl bg-[#111115] border border-white/[0.08] space-y-5',
                  [
                    h3(
                      classes:
                          'font-display text-lg sm:text-xl font-bold text-[#FAFAFA] flex items-center gap-2.5',
                      [
                        span(
                          classes: 'text-[#38BDF8]',
                          [UiIcon.graduationCap(classes: 'w-5 h-5')],
                        ),
                        Component.text('Education'),
                      ],
                    ),
                    div(classes: 'divide-y divide-white/[0.06]', [
                      for (var edu in education)
                        div(classes: 'py-4 first:pt-1 last:pb-0 space-y-1.5', [
                          div(
                            classes:
                                'flex flex-wrap justify-between items-baseline gap-2',
                            [
                              h4(
                                classes: 'text-base font-semibold text-[#FAFAFA]',
                                [Component.text(edu.degree)],
                              ),
                              span(
                                classes:
                                    'font-mono tabular-nums text-xs text-[#A1A1AA]',
                                [Component.text(edu.year)],
                              ),
                            ],
                          ),
                          div(
                            classes: 'text-sm font-medium text-[#38BDF8]',
                            [Component.text(edu.school)],
                          ),
                          if (edu.description.trim().isNotEmpty)
                            p(
                              classes:
                                  'text-xs sm:text-sm text-[#A1A1AA] leading-relaxed pt-1',
                              [Component.text(edu.description)],
                            ),
                        ]),
                    ]),
                  ],
                ),
            ]),
        ]),
      ],
    );
  }
}
