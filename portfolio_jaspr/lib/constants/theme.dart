import 'package:jaspr/dom.dart';

const primaryColor = Color('#2563EB');

@css
List<StyleRule> get styles => [
  css('html, body').styles(
    width: 100.percent,
    minHeight: 100.vh,
    padding: .zero,
    margin: .zero,
  ),
];
