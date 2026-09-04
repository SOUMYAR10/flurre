import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flurre/core/error/app_error.dart';
import 'package:flurre/features/media/data/providers/anidb/anidb_client.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  late Dio dio;
  late DioAdapter dioAdapter;
  late AniDbClient client;

  setUp(() {
    dio = Dio();
    dioAdapter = DioAdapter(dio: dio);
    client = AniDbClient(dio, clientName: 'test_client', clientVersion: '1');
  });

  group('AniDbClient - getAnime', () {
    test('successfully parses anime xml', () async {
      const responseXml = '''<anime id="8076" restricted="false">
        <type>TV Series</type>
        <episodecount>26</episodecount>
        <startdate>1998-04-03</startdate>
        <enddate>1999-04-24</enddate>
        <titles>
          <title xml:lang="en" type="main">Cowboy Bebop</title>
          <title xml:lang="ja" type="official">カウボーイビバップ</title>
        </titles>
        <description>In the year 2071...</description>
        <picture>bebop.jpg</picture>
        <ratings>
          <permanent count="1234">9.13</permanent>
        </ratings>
        <episodes>
          <episode id="1234">
            <epno type="1">1</epno>
            <length>25</length>
            <airdate>1998-04-03</airdate>
            <title xml:lang="en">Asteroid Blues</title>
          </episode>
        </episodes>
      </anime>''';

      dioAdapter.onGet(
        'http://api.anidb.net:9001/httpapi',
        (server) => server.reply(200, utf8.encode(responseXml)),
        queryParameters: {
          'request': 'anime',
          'client': 'test_client',
          'clientver': '1',
          'protover': '1',
          'aid': 8076,
        },
      );

      final anime = await client.getAnime(8076);

      expect(anime, isNotNull);
      expect(anime!.id, 8076);
      expect(anime.type, 'TV Series');
      expect(anime.episodeCount, 26);
      expect(anime.picture, 'bebop.jpg');
      expect(anime.rating, 9.13);
      expect(anime.titles.length, 2);
      expect(anime.titles.first.text, 'Cowboy Bebop');
      expect(anime.episodes.length, 1);
      expect(anime.episodes.first.id, 1234);
      expect(anime.episodes.first.epNo, '1');
    });

    test('returns null when anime not found via error tag', () async {
      const responseXml = '<error>anime not found</error>';

      dioAdapter.onGet(
        'http://api.anidb.net:9001/httpapi',
        (server) => server.reply(200, utf8.encode(responseXml)),
      );

      final anime = await client.getAnime(999999);
      expect(anime, isNull);
    });

    test('returns null when 404', () async {
      dioAdapter.onGet(
        'http://api.anidb.net:9001/httpapi',
        (server) => server.reply(404, utf8.encode('')),
      );

      final anime = await client.getAnime(999999);
      expect(anime, isNull);
    });

    test('throws NetworkError on 403 rate limit', () async {
      dioAdapter.onGet(
        'http://api.anidb.net:9001/httpapi',
        (server) => server.reply(403, utf8.encode('Forbidden')),
      );

      expect(() => client.getAnime(8076), throwsA(isA<NetworkError>()));
    });

    test('throws NetworkError on 429 rate limit', () async {
      dioAdapter.onGet(
        'http://api.anidb.net:9001/httpapi',
        (server) => server.reply(429, utf8.encode('Rate Limited')),
      );

      expect(() => client.getAnime(8076), throwsA(isA<NetworkError>()));
    });

    test('throws NetworkError on invalid XML', () async {
      dioAdapter.onGet(
        'http://api.anidb.net:9001/httpapi',
        (server) => server.reply(200, utf8.encode('<invalid>')),
      );

      expect(() => client.getAnime(8076), throwsA(isA<NetworkError>()));
    });

    test('throws NetworkError on unexpected error tag', () async {
      dioAdapter.onGet(
        'http://api.anidb.net:9001/httpapi',
        (server) => server.reply(200, utf8.encode('<error>banned</error>')),
      );

      expect(
        () => client.getAnime(8076),
        throwsA(
          isA<NetworkError>().having(
            (e) => e.message,
            'message',
            contains('banned'),
          ),
        ),
      );
    });
  });

  group('AniDbClient - rate limit queue', () {
    test('delays sequential requests', () async {
      const responseXml =
          '<anime id="1"><titles><title type="main" xml:lang="en">Test</title></titles></anime>';
      dioAdapter.onGet(
        'http://api.anidb.net:9001/httpapi',
        (server) => server.reply(200, utf8.encode(responseXml)),
      );

      final sw = Stopwatch()..start();
      await client.getAnime(1);
      await client.getAnime(2);
      sw.stop();

      // Ensure the second request was delayed by at least ~2 seconds.
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(2000));
    });
  });
}
