import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import '../models/profile.dart';
import '../core/utils/drive_utils.dart';
import 'animated_rotating_title.dart';

class HeroSection extends StatelessComponent {
  final Profile profile;

  const HeroSection({required this.profile, super.key});

  @override
  Component build(BuildContext context) {
    final resolvedPhoto = getDriveViewUrl(profile.heroPhoto);
    final photoUrl = resolvedPhoto.isNotEmpty
        ? resolvedPhoto
        : 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=900&auto=format&fit=crop&q=80';

    final cvViewUrl = getDriveExternalViewUrl(profile.cvUrl);
    final summaryText = profile.heroSummary.trim().isNotEmpty
        ? profile.heroSummary.trim()
        : 'A Developer based in ${profile.location.isNotEmpty ? profile.location : "Sri Lanka"}, specializing in building exceptional mobile applications, Flutter architectures, and everything in between.';

    return section(
      classes:
          'relative min-h-[88vh] flex items-center justify-center px-6 pt-28 pb-16 bg-transparent',
      [
        div(classes: 'max-w-7xl mx-auto w-full relative z-10', [
          div(
            classes:
                'grid grid-cols-1 lg:grid-cols-12 gap-12 lg:gap-10 items-center',
            [
              // Left Column: Typographic Hierarchy & Actions
              div(classes: 'lg:col-span-7 space-y-7', [
                div(classes: 'space-y-3', [
                  p(
                    classes: 'text-base sm:text-lg font-medium text-[#A1A1AA]',
                    [Component.text("Hello, I'm")],
                  ),
                  h1(
                    classes:
                        'font-display text-4xl sm:text-6xl lg:text-[4.25rem] font-bold text-[#FAFAFA] tracking-[-0.035em] leading-[1.04]',
                    [Component.text(profile.name)],
                  ),
                  AnimatedRotatingTitle(
                    titles: profile.carouselTexts,
                    fallbackTagline: profile.tagline,
                  ),
                ]),

                // Hero Intro Summary (comfortable 60ch reading measure)
                p(
                  classes:
                      'text-base sm:text-lg text-[#B4B4BC] max-w-[60ch] leading-[1.7]',
                  [Component.text(summaryText)],
                ),

                // Primary & Secondary Actions
                div(classes: 'flex flex-wrap items-center gap-3.5 pt-1', [
                  a(
                    href: '/#contact',
                    classes:
                        'inline-flex items-center justify-center px-7 py-3 rounded-xl font-semibold text-sm text-white bg-[#2563EB] hover:bg-[#1D4ED8] transition-colors shadow-[0_10px_24px_-6px_rgba(37,99,235,0.45)]',
                    [Component.text('Hire Me')],
                  ),
                  a(
                    href: cvViewUrl.isNotEmpty ? cvViewUrl : '/#projects',
                    target: cvViewUrl.isNotEmpty ? Target.blank : Target.self,
                    classes:
                        'inline-flex items-center justify-center px-7 py-3 rounded-xl font-semibold text-sm text-[#FAFAFA] bg-[#111115] border border-white/[0.14] hover:border-[#38BDF8]/60 hover:bg-[#17171D] transition-colors cursor-pointer',
                    [Component.text('Download CV')],
                  ),
                ]),

                // Restrained Tabular Metadata Strip
                if (profile.stats.isNotEmpty)
                  div(
                    classes:
                        'flex flex-wrap items-center gap-x-8 gap-y-4 pt-6 border-t border-white/[0.08]',
                    [
                      for (var stat in profile.stats)
                        div(classes: 'flex items-baseline gap-2.5', [
                          span(
                            classes:
                                'font-mono tabular-nums text-xl sm:text-2xl font-bold text-[#FAFAFA]',
                            [Component.text(stat.value)],
                          ),
                          span(
                            classes: 'text-xs font-medium text-[#A1A1AA]',
                            [Component.text(stat.label)],
                          ),
                        ]),
                    ],
                  ),
              ]),

              // Right Column: Crisp Studio Portrait Frame (No artificial blur halo)
              div(
                classes:
                    'lg:col-span-5 flex justify-center lg:justify-end',
                [
                  div(
                    classes:
                        'relative w-64 h-64 sm:w-80 sm:h-80 lg:w-[376px] lg:h-[376px] rounded-full p-2 bg-[#111115] border border-white/[0.12] shadow-[0_24px_48px_-12px_rgba(0,0,0,0.75)] group',
                    [
                      div(
                        classes:
                            'w-full h-full rounded-full overflow-hidden bg-[#09090B] ring-1 ring-white/[0.08]',
                        [
                          img(
                            src: photoUrl,
                            alt: profile.name,
                            classes:
                                'w-full h-full object-cover object-top group-hover:scale-[1.03] transition-transform duration-500',
                            attributes: {
                              'loading': 'eager',
                              'decoding': 'async',
                              'referrerpolicy': 'no-referrer',
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ]),
      ],
    );
  }
}
