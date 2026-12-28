import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

/// Policies and help that the app and the app stores link to.
class PublicPages {
  PublicPages(
    this.web, {
    this.company,
    this.address,
    this.email,
    this.isFinal = false,
  });

  /// The folder that holds `pages` and `pages.css`.
  final Directory web;
  final String? company;
  final String? address;
  final String? email;

  /// Until a lawyer has approved the texts, every page says it is a draft.
  final bool isFinal;

  static const _titles = {
    'privacy': 'Privacy policy',
    'health-privacy': 'Consumer health data privacy policy',
    'terms': 'Terms of use',
    'support': 'Help',
    'delete-account': 'Delete your account',
    'paid': 'Thank you',
  };

  void addRoutes(Router router) {
    for (final MapEntry(key: name, value: title) in _titles.entries) {
      router.get('/$name', (Request _) => _page(name, title));
    }
    router.get(
      '/pages.css',
      (Request _) async => Response.ok(
        await File('${web.path}/pages.css').readAsString(),
        headers: {'content-type': 'text/css; charset=utf-8'},
      ),
    );
  }

  Future<Response> _page(String name, String title) async {
    String safe(String? value, String missing) =>
        const HtmlEscape().convert(value ?? missing);
    var body = await File('${web.path}/pages/$name.html').readAsString();
    for (final MapEntry(:key, :value) in {
      'company': safe(company, '[company name]'),
      'address': safe(address, '[postal address]'),
      'email': safe(email, '[support email]'),
    }.entries) {
      body = body.replaceAll('{{$key}}', value);
    }
    final draft = isFinal
        ? ''
        : '<p class="draft">Draft. A lawyer has not reviewed this text yet.</p>';
    return Response.ok(
      '''
<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
${isFinal ? '' : '<meta name="robots" content="noindex">'}
<title>$title | Personal Care</title><link rel="stylesheet" href="/pages.css"></head>
<body><main>$draft<h1>$title</h1>
$body
<footer><a href="/privacy">Privacy</a> <a href="/health-privacy">Health data privacy</a>
<a href="/terms">Terms</a> <a href="/support">Help</a> <a href="/delete-account">Delete your account</a></footer>
</main></body></html>
''',
      headers: {'content-type': 'text/html; charset=utf-8'},
    );
  }
}
