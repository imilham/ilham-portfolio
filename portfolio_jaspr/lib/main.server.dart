/// The entrypoint for the **server** environment.
library;

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'app.dart';
import 'main.server.options.dart';

void main() {
  Jaspr.initializeApp(
    options: defaultServerOptions,
  );

  runApp(Document(
    title: 'Mohamed Ilham | Senior Mobile Engineer & Flutter Specialist',
    head: [
      link(rel: 'icon', type: 'image/svg+xml', href: '/favicon.svg'),
      link(rel: 'icon', type: 'image/x-icon', href: '/favicon.ico'),
      link(rel: 'apple-touch-icon', href: '/apple-touch-icon.png'),
      link(rel: 'preconnect', href: 'https://fonts.googleapis.com'),
      link(
        rel: 'preconnect',
        href: 'https://fonts.gstatic.com',
        attributes: {'crossorigin': ''},
      ),
      link(
        href:
            'https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;500&family=Plus+Jakarta+Sans:wght@400;500;600;700&family=Space+Grotesk:wght@500;600;700&display=swap',
        rel: 'stylesheet',
      ),
      link(href: '/styles.css?v=3.0', rel: 'stylesheet'),
      link(rel: 'canonical', href: 'https://imilham.com/'),
      meta(name: 'viewport', content: 'width=device-width, initial-scale=1.0'),
      meta(
        name: 'description',
        content:
            'Portfolio of Mohamed Ilham - Senior Mobile Engineer, Flutter Specialist, and Full-Stack Developer based in Sri Lanka.',
      ),
      meta(
        name: 'keywords',
        content:
            'Mohamed Ilham, Flutter Developer Sri Lanka, Top Flutter Developer, Senior Mobile Engineer, Dart, Jaspr, Mobile App Developer',
      ),
      // Open Graph Tags
      meta(attributes: {'property': 'og:type', 'content': 'website'}),
      meta(attributes: {'property': 'og:url', 'content': 'https://imilham.com/'}),
      meta(attributes: {
        'property': 'og:title',
        'content': 'Mohamed Ilham | Senior Mobile Engineer & Flutter Specialist'
      }),
      meta(attributes: {
        'property': 'og:description',
        'content':
            'Senior Mobile Engineer & Flutter Specialist with 3+ years building high-performance cross-platform applications.'
      }),
      meta(attributes: {
        'property': 'og:image',
        'content': 'https://imilham.com/icon-512.png'
      }),
      // Twitter Card Tags
      meta(attributes: {'name': 'twitter:card', 'content': 'summary'}),
      meta(attributes: {'name': 'twitter:site', 'content': '@imilham'}),
      meta(attributes: {
        'name': 'twitter:title',
        'content': 'Mohamed Ilham | Senior Mobile Engineer & Flutter Specialist'
      }),
      meta(attributes: {
        'name': 'twitter:description',
        'content':
            'Senior Mobile Engineer & Flutter Specialist with 3+ years building high-performance cross-platform applications.'
      }),
      meta(attributes: {
        'name': 'twitter:image',
        'content': 'https://imilham.com/icon-512.png'
      }),
      // Vercel Web Analytics (privacy-friendly, zero-cookie static site tracking)
      script(src: '/_vercel/insights/script.js', defer: true),
      // Cloudflare Turnstile bot protection & auto-mount helper
      script(
        src: 'https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit',
        defer: true,
        attributes: {'async': ''},
      ),
      script(src: '/turnstile_init.js', defer: true),
    ],
    body: const App(),
  ));
}
