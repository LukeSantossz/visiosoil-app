import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Pins the English landing page served at the GitHub Pages root (SPEC 0267),
/// and that adding it left the two existing pages byte-for-byte unchanged.
void main() {
  // A Windows checkout may carry CRLF; every pattern below expects LF.
  String read(String path) =>
      File(path).readAsStringSync().replaceAll('\r\n', '\n');
  final index = read('site/index.html');

  test('privacidade_and_excluir_conta_are_unchanged', () {
    // A change-detection checksum, not a cryptographic one: good enough to
    // catch an edit to either file, which this change must not make.
    String fnv1a64(List<int> bytes) {
      const prime = 0x100000001b3;
      var hash = 0xcbf29ce484222325;
      for (final byte in bytes) {
        hash = (hash ^ byte) & 0x7FFFFFFFFFFFFFFF;
        hash = (hash * prime) & 0x7FFFFFFFFFFFFFFF;
      }
      return hash.toRadixString(16).padLeft(16, '0');
    }

    String checksumOf(String path) =>
        fnv1a64(File(path).readAsBytesSync());
    expect(checksumOf('site/privacidade.html'), '68311976edffeec0');
    expect(checksumOf('site/excluir-conta.html'), '161bdcdb4ab4ed1e');
  });

  test('index_names_what_the_app_does', () {
    expect(index, contains('VisioSoil'));
    expect(index, contains('offline'));
    expect(index, contains('soil texture'));
    expect(index, contains('A4'));
  });

  // Reverse geocoding and Google sign-in use the network, as the privacy
  // policy (site/privacidade.html) discloses; the page must not claim the
  // whole app is network- or server-free, only that the texture analysis is.
  test('index_scopes_the_offline_claim_to_the_analysis', () {
    expect(index, contains('texture analysis runs on the device'));
    expect(index, isNot(contains('no network')));
  });

  test('index_names_the_thesis_origin', () {
    expect(index, contains('undergraduate thesis'));
    expect(index, contains('Fatec Pompeia'));
  });

  test('index_shows_the_real_screenshot', () {
    final match = RegExp('<img[^>]*src="([^"]+)"').firstMatch(index);
    expect(match, isNotNull, reason: 'the page has no <img>');
    final src = match!.group(1)!;
    expect(src, isNot(startsWith('http')));
    final published = File('site/$src').readAsBytesSync();
    final original = File(
      'docs/design/screenshots/onboarding-sample-photo.png',
    ).readAsBytesSync();
    expect(published, original);
  });

  test('index_links_the_repository_and_the_release', () {
    expect(index, contains('https://github.com/LukeSantossz/visiosoil-app"'));
    const releaseUrl =
        'https://github.com/LukeSantossz/visiosoil-app/releases/tag/v3.0.0';
    final linkText = RegExp('<a href="$releaseUrl">([^<]+)</a>')
        .firstMatch(index)
        ?.group(1);
    expect(linkText, isNotNull, reason: 'no link to the v3.0.0 release');
    expect(linkText!.toLowerCase(), contains('release'));
    expect(linkText.toLowerCase(), isNot(contains('download')));
  });

  test('index_links_the_two_site_pages_relatively', () {
    expect(index, contains('href="privacidade.html"'));
    expect(index, contains('href="excluir-conta.html"'));
  });

  test('index_loads_nothing_from_another_origin', () {
    const loaders = [
      '<script', '<link', '<base', '<iframe', '<object', '<embed', '<form',
      'srcset', 'http-equiv', '@import', 'url(',
    ];
    final lower = index.toLowerCase();
    for (final loader in loaders) {
      expect(lower, isNot(contains(loader)), reason: 'index has $loader');
    }
    for (final match in RegExp('src="([^"]+)"').allMatches(index)) {
      expect(match.group(1), isNot(startsWith('http')));
    }
  });

  test('index_is_english', () {
    expect(index, contains('<html lang="en">'));
    expect(index, contains('<meta charset="utf-8">'));
  });
}
