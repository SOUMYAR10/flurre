import 'dart:async';

import 'package:dio/dio.dart';
import 'package:xml/xml.dart';

import '../../../../../core/error/app_error.dart';
import 'anidb_models.dart';

class AniDbClient {
  static const String _endpoint = 'http://api.anidb.net:9001/httpapi';
  static const Duration _minDelay = Duration(milliseconds: 2100);

  AniDbClient(
    this._dio, {
    this.clientName = const String.fromEnvironment(
      'ANIDB_CLIENT',
      defaultValue: 'flurre',
    ),
    this.clientVersion = const String.fromEnvironment(
      'ANIDB_CLIENT_VERSION',
      defaultValue: '1',
    ),
  });

  final Dio _dio;
  final String clientName;
  final String clientVersion;

  DateTime? _lastRequestTime;
  final List<Completer<void>> _queue = [];
  bool _isProcessingQueue = false;

  Future<void> _waitForRateLimit() async {
    final completer = Completer<void>();
    _queue.add(completer);
    _processQueue();
    return completer.future;
  }

  Future<void> _processQueue() async {
    if (_isProcessingQueue) return;
    _isProcessingQueue = true;

    while (_queue.isNotEmpty) {
      if (_lastRequestTime != null) {
        final elapsed = DateTime.now().difference(_lastRequestTime!);
        if (elapsed < _minDelay) {
          await Future.delayed(_minDelay - elapsed);
        }
      }

      _lastRequestTime = DateTime.now();
      final completer = _queue.removeAt(0);
      completer.complete();
    }

    _isProcessingQueue = false;
  }

  Future<AniDbAnime?> getAnime(int id) async {
    await _waitForRateLimit();

    try {
      final response = await _dio.get<String>(
        _endpoint,
        queryParameters: {
          'request': 'anime',
          'client': clientName,
          'clientver': clientVersion,
          'protover': '1',
          'aid': id,
        },
        options: Options(
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );

      if (response.statusCode != null && response.statusCode! >= 400) {
        if (response.statusCode == 404) return null;
        if (response.statusCode == 403 || response.statusCode == 429) {
          throw const NetworkError('AniDB rate limited or forbidden.');
        }
        throw NetworkError('AniDB HTTP API error: ${response.statusCode}');
      }

      final body = response.data;
      if (body == null || body.isEmpty) return null;
      if (body.contains('<error>')) {
        final document = XmlDocument.parse(body);
        final error = document.findAllElements('error').firstOrNull?.innerText;
        if (error == 'anime not found') return null;
        throw NetworkError('AniDB error: $error');
      }

      final document = XmlDocument.parse(body);
      final animeElement =
          document.findAllElements('anime').firstOrNull ?? document.rootElement;
      if (animeElement.name.local != 'anime') {
        throw const NetworkError('AniDB returned an invalid XML response.');
      }

      return AniDbAnime.fromXml(animeElement);
    } on XmlParserException {
      throw const NetworkError('AniDB returned an invalid XML response.');
    } on XmlTagException {
      throw const NetworkError('AniDB returned an invalid XML response.');
    } on XmlException {
      throw const NetworkError('AniDB returned an invalid XML response.');
    } on AppError {
      rethrow;
    } catch (e) {
      throw UnknownError('AniDB unexpected error: $e');
    }
  }
}
