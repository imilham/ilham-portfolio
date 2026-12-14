import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import '../models/portfolio_items.dart';
import '../core/utils/drive_utils.dart';

class GallerySection extends StatefulComponent {
  final List<GalleryPhoto> gallery;

  const GallerySection({required this.gallery, super.key});

  @override
  State<GallerySection> createState() => _GallerySectionState();
}

class _GallerySectionState extends State<GallerySection> {
  int? _activeIndex;

  void _stepPhoto(int delta) {
    final current = _activeIndex;
    final total = component.gallery.length;
    if (current == null || total == 0) return;
    setState(() {
      _activeIndex = (current + delta + total) % total;
    });
  }

  @override
  Component build(BuildContext context) {
    final photos = component.gallery;
    if (photos.isEmpty) {
      return div([]);
    }

    final activeIdx = _activeIndex;
    final activePhoto = (activeIdx != null && activeIdx >= 0 && activeIdx < photos.length)
        ? photos[activeIdx]
        : null;

    return section(
      id: 'gallery',
      classes: 'py-24 px-6 bg-transparent border-t border-white/[0.08]',
      [
        div(classes: 'max-w-7xl mx-auto space-y-12', [
          // Clean Heading (No eyebrow cliché)
          h2(
            classes:
                'font-display text-3xl sm:text-4xl lg:text-5xl font-bold tracking-[-0.03em] text-[#FAFAFA]',
            [Component.text('Photo Gallery')],
          ),

          // Grid
          div(classes: 'grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6', [
            for (int i = 0; i < photos.length; i++)
              div(
                classes:
                    'group relative rounded-2xl overflow-hidden bg-[#111115] border border-white/[0.08] hover:border-[#38BDF8]/45 aspect-[4/3] shadow-[0_12px_32px_-16px_rgba(0,0,0,0.65)] cursor-pointer transition-colors',
                events: {
                  'click': (_) => setState(() => _activeIndex = i),
                },
                [
                  img(
                    src: getDriveViewUrl(photos[i].url, width: 600),
                    alt: photos[i].caption,
                    classes:
                        'w-full h-full object-cover group-hover:scale-105 transition-transform duration-500',
                    attributes: {
                      'loading': 'lazy',
                      'decoding': 'async',
                      'referrerpolicy': 'no-referrer',
                    },
                  ),
                  div(
                    classes:
                        'absolute inset-0 bg-gradient-to-t from-black/85 via-black/25 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-300 flex flex-col justify-end p-6',
                    [
                      if (photos[i].category.isNotEmpty)
                        span(
                          classes:
                              'font-mono text-xs font-medium text-[#38BDF8] uppercase tracking-wider',
                          [Component.text(photos[i].category)],
                        ),
                      if (photos[i].caption.isNotEmpty)
                        h4(
                          classes: 'text-base font-semibold text-white',
                          [Component.text(photos[i].caption)],
                        ),
                    ],
                  ),
                ],
              ),
          ]),
        ]),

        // Full-Screen Lightbox Modal
        if (activePhoto != null && activeIdx != null)
          div(
            classes:
                'fixed inset-0 z-[100] flex items-center justify-center p-4 sm:p-8 bg-black/90 backdrop-blur-md',
            events: {
              'click': (_) => setState(() => _activeIndex = null),
            },
            [
              div(
                classes:
                    'relative w-full max-w-4xl rounded-2xl bg-[#111115] border border-white/[0.12] shadow-2xl overflow-hidden',
                events: {
                  'click': (e) => e.stopPropagation(),
                },
                [
                  // Top Bar
                  div(
                    classes:
                        'flex items-center justify-between gap-4 px-5 py-4 border-b border-white/[0.08]',
                    [
                      div(classes: 'flex items-center gap-2.5 min-w-0', [
                        if (activePhoto.category.isNotEmpty)
                          span(
                            classes:
                                'font-mono px-2.5 py-0.5 rounded-full text-[11px] font-medium bg-[#38BDF8]/10 border border-[#38BDF8]/25 text-[#BAE6FD] shrink-0',
                            [Component.text(activePhoto.category)],
                          ),
                        span(
                          classes: 'font-mono tabular-nums text-xs text-[#A1A1AA]',
                          [Component.text('${activeIdx + 1} / ${photos.length}')],
                        ),
                      ]),
                      button(
                        [Component.text('✕')],
                        onClick: () => setState(() => _activeIndex = null),
                        classes:
                            'w-8 h-8 rounded-lg bg-white/[0.06] hover:bg-white/[0.15] text-white text-sm font-bold flex items-center justify-center cursor-pointer transition-colors',
                        attributes: {'aria-label': 'Close gallery preview'},
                      ),
                    ],
                  ),

                  // High-Res Image View
                  div(
                    classes:
                        'bg-[#070709] flex items-center justify-center max-h-[70vh] overflow-hidden',
                    [
                      img(
                        src: getDriveViewUrl(activePhoto.url, width: 1400),
                        alt: activePhoto.caption,
                        classes: 'max-h-[70vh] w-auto object-contain',
                        attributes: {'referrerpolicy': 'no-referrer'},
                      ),
                    ],
                  ),

                  // Bottom Caption + Prev/Next Controls
                  div(
                    classes:
                        'flex items-center justify-between gap-4 px-5 py-4 border-t border-white/[0.08]',
                    [
                      p(
                        classes: 'text-sm font-medium text-white truncate',
                        [
                          Component.text(
                            activePhoto.caption.isNotEmpty
                                ? activePhoto.caption
                                : 'Gallery Photo',
                          ),
                        ],
                      ),
                      if (photos.length > 1)
                        div(classes: 'flex items-center gap-2 shrink-0', [
                          button(
                            [Component.text('← Prev')],
                            onClick: () => _stepPhoto(-1),
                            classes:
                                'px-3 py-1.5 rounded-lg text-xs font-semibold bg-white/[0.06] hover:bg-white/[0.12] text-white border border-white/[0.1] cursor-pointer transition-colors',
                          ),
                          button(
                            [Component.text('Next →')],
                            onClick: () => _stepPhoto(1),
                            classes:
                                'px-3 py-1.5 rounded-lg text-xs font-semibold bg-[#2563EB] hover:bg-[#1D4ED8] text-white cursor-pointer transition-colors',
                          ),
                        ]),
                    ],
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
