import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:solar_system_flutter/l10n/l10n.dart';
import 'package:solar_system_flutter/models/apod_entry.dart';
import 'package:solar_system_flutter/services/apod_service.dart';
import 'package:solar_system_flutter/services/service_exception.dart';

import '../support/texts.dart';

/// Two entries as NASA sent them on 11 December 2026: an image, then a video.
final _entries = (jsonDecode(File('test/services/apod_entries.json').readAsStringSync()) as List<Object?>)
    .cast<Map<String, Object?>>();

http.Response _json(Object? body) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), 200, headers: {'content-type': 'application/json'});

void main() {
  late List<http.Request> requests;
  setUp(() => requests = []);

  /// Answers the first request with the first function, and so on. The last one is used for all that follow.
  NasaApodService serviceWith(List<http.Response Function()> answers) {
    return NasaApodService(
      MockClient((request) async {
        requests.add(request);
        return answers[requests.length <= answers.length ? requests.length - 1 : answers.length - 1]();
      }),
    );
  }

  Matcher failsWith(String text) =>
      throwsA(isA<ServiceException>().having((error) => en.messageText(error.message), 'message', contains(text)));

  http.Response connectionError() => throw http.ClientException('Connection refused');

  test('reads an image entry from the list, without a key', () async {
    final entry = await serviceWith([
      () => _json([_entries[0]]),
    ]).fetchLatest();

    final url = requests.single.url;
    expect('${url.host}${url.path}', 'science.nasa.gov/wp-json/wp/v2/apod-basic');
    expect(url.queryParameters.keys, unorderedEquals(['per_page', '_fields']));

    expect(entry.title, 'Galaxies in the Furnace');
    expect(entry.date, DateTime(2026, 12, 11));
    expect(entry.isVideo, isFalse);
    expect(entry.alt, startsWith('Two galaxies are merging'));
    expect(entry.credit, startsWith('Image: NASA, STScI, Caltech/IPAC;'));
    expect(entry.copyright, isNull, reason: 'it repeats the credit');
    expect(entry.pageUrl, 'https://science.nasa.gov/image-article/apod-2026-december-11-galaxies-in-the-furnace/');
    expect(entry.imageUrl, endsWith('/content/dam/science/cds/apod/apod/2026/december/2000x1321NGRST_Fornax.jpg'));
    expect(
      entry.smallImageUrl,
      'https://assets.science.nasa.gov/dynamicimage/assets/science/cds/apod/apod/2026/december/'
      '2000x1321NGRST_Fornax.jpg?w=1200',
    );
  });

  test('reads a video entry, with a still picture and tags in the credit', () async {
    final entry = await serviceWith([
      () => _json([_entries[1]]),
    ]).fetchLatest();

    expect(entry.isVideo, isTrue);
    expect(entry.imageUrl, endsWith('SolarWindSounds_Parker_first_frame.jpg'));
    expect(entry.credit, 'NASA, JHUAPL, Naval Research Lab, Parker Solar Probe; Processing: Avi Solomon');
  });

  group('tries once more', () {
    test('after a server error', () async {
      final service = serviceWith([() => http.Response('', 503), () => _json(_entries)]);
      expect((await service.fetchLatest()).title, 'Galaxies in the Furnace');
      expect(requests, hasLength(2));
    });

    test('after a connection error', () async {
      final service = serviceWith([connectionError, () => _json(_entries)]);
      expect((await service.fetchLatest()).title, 'Galaxies in the Furnace');
      expect(requests, hasLength(2));
    });
  });

  group('explains what went wrong', () {
    test('when there is no connection', () async {
      await expectLater(serviceWith([connectionError]).fetchLatest(), failsWith('Check your connection'));
      expect(requests, hasLength(2));
    });

    test('when NASA has a server error twice', () async {
      await expectLater(serviceWith([() => http.Response('', 503)]).fetchLatest(), failsWith('has a problem'));
      expect(requests, hasLength(2));
    });

    test('when NASA limits requests, without asking again', () async {
      await expectLater(serviceWith([() => http.Response('', 429)]).fetchLatest(), failsWith('too many requests'));
      expect(requests, hasLength(1));
    });

    test('when the address is gone', () async {
      await expectLater(serviceWith([() => http.Response('', 404)]).fetchLatest(), failsWith('HTTP 404'));
    });

    // A widget test, for its clock that can be moved forward.
    testWidgets('when there is no answer within 12 seconds', (tester) async {
      final service = NasaApodService(
        MockClient((request) {
          requests.add(request);
          return Completer<http.Response>().future;
        }),
      );
      Object? error;
      unawaited(service.fetchLatest().then<void>((_) {}, onError: (Object e) => error = e));

      await tester.pump(const Duration(seconds: 11));
      expect(error, isNull);
      await tester.pump(const Duration(seconds: 2));
      expect(en.messageText((error! as ServiceException).message), contains('too long'));
      expect(requests, hasLength(1));
    });

    test('when the list is empty', () async {
      await expectLater(serviceWith([() => _json(<Object>[])]).fetchLatest(), failsWith('no picture of the day'));
    });

    final unreadable = <String, http.Response>{
      'HTML': http.Response('<html>', 200),
      'broken UTF-8': http.Response.bytes([0x5B, 0xFF, 0x5D], 200),
      'an object': _json({'code': 'rest_no_route'}),
      'a list of something else': _json(['x']),
      for (final field in ['date', 'title', 'explanation'])
        'an entry without $field': _json([
          {..._entries[0]}..remove(field),
        ]),
      'an entry without a page': _json([
        {..._entries[0]}
          ..remove('permalink')
          ..remove('url'),
      ]),
      'fields of another type': _json([
        {..._entries[0], 'title': 42},
      ]),
      'a wrong date': _json([
        {..._entries[0], 'date': 'today'},
      ]),
    };
    for (final MapEntry(key: name, value: response) in unreadable.entries) {
      test('when the answer is $name', () async {
        await expectLater(serviceWith([() => response]).fetchLatest(), failsWith('could not be read'));
      });
    }
  });

  group('an entry', () {
    ApodEntry entryWith(Map<String, Object?> changes) => ApodEntry.fromJson({..._entries[0], ...changes});

    test('is still shown when the picture is missing or only a placeholder', () {
      const placeholder =
          'https://assets.science.nasa.gov/content/dam/science/astro/programs/cosmic-origins/images/misc/news-thumbnail.png';
      for (final url in [null, '', 'http://example.com/a.jpg', placeholder]) {
        final entry = entryWith({'hdurl': url});
        expect(entry.imageUrl, isNull, reason: '$url');
        expect(entry.smallImageUrl, isNull);
      }
    });

    test('drops a description that describes nothing', () {
      const alt = 'See Explanation. Clicking on the picture will download the highest resolution version available.';
      expect(entryWith({'alt': alt}).alt, isEmpty);
    });

    test('has no small picture on another host', () {
      final entry = entryWith({'hdurl': 'https://example.com/a.jpg'});
      expect(entry.imageUrl, 'https://example.com/a.jpg');
      expect(entry.smallImageUrl, isNull);
    });

    test('names the credit once, and the copyright when it differs', () {
      expect(entryWith({'credit': 'Credit: ESA', 'copyright': 'ESA'}).credit, 'ESA');
      expect(entryWith({'credit': 'Credit: ESA', 'copyright': 'ESA'}).copyright, isNull);
      expect(entryWith({'credit': 'NASA', 'copyright': 'A. Person'}).copyright, 'A. Person');
      expect(entryWith({'credit': '', 'copyright': null}).credit, isNull);
    });
  });

  group('cleanExplanation', () {
    test('cleans the real entries', () {
      for (final entry in _entries) {
        final text = cleanExplanation(entry['explanation']! as String);
        expect(text, isNot(matches(r'[<>\n]|&\w+;|Explanation:|Tomorrow')));
      }
      expect(
        cleanExplanation(_entries[0]['explanation']! as String),
        allOf(
          startsWith('An example of violence on a cosmic scale, enormous lenticular galaxy NGC 1316 lies'),
          endsWith("marked by Roman's characteristic 12 spike diffraction pattern."),
        ),
      );
    });

    test('drops the line about tomorrow in every form NASA uses, and nothing else', () {
      for (final line in ["Tomorrow's picture: </strong>a", "Tomorrow's image:</strong> a", 'Tomorrow:</strong> a']) {
        expect(
          cleanExplanation('<strong>Explanation:</strong> One.<br><br>Two.<br><br><strong>$line<br><br>'),
          'One.\n\nTwo.',
        );
      }
      expect(
        cleanExplanation(
          "One.<br><br><strong>APOD's main NASA site is <a href=\"x\">moving</a>:</strong> From a to b<br>",
        ),
        'One.',
      );
      expect(cleanExplanation('One.<br><br>Tomorrow the Moon is full.'), 'One.\n\nTomorrow the Moon is full.');
    });
  });

  group('plainTextFromHtml', () {
    test('keeps paragraphs and collapses other white space', () {
      expect(plainTextFromHtml('<p>One\n  two</p>\n<p>Three<br />four</p>'), 'One two\n\nThree\nfour');
    });

    test('decodes named and numeric entities once', () {
      expect(
        plainTextFromHtml('Earth&#039;s &amp; Mars&#x2019;s &lt;b&gt; 5&nbsp;km &#160;&deg;'),
        'Earth\'s & Mars’s <b> 5 km °',
      );
      expect(plainTextFromHtml('&amp;lt;'), '&lt;');
    });

    test('leaves what is not an entity or a tag', () {
      expect(plainTextFromHtml('a < b & c &unknown; &#0; &#xD800;'), 'a < b & c &unknown; &#0; &#xD800;');
    });
  });
}
