import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_mana_kits/flutter_mana_kits.dart';
import 'package:flutter_mana_kits/src/plugins/mana_dio_inspector/request_format.dart';
import 'package:flutter_test/flutter_test.dart';

class _CaptureAdapter implements HttpClientAdapter {
  List<int> bytes = [];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    bytes = await requestStream?.expand((chunk) => chunk).toList() ?? [];
    return ResponseBody.fromString('ok', 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  for (final (name, contentType, data) in <(String, String, Object)>[
    ('plain list', 'text/plain', ['alpha', 'beta']),
    ('JSON list', 'application/json', ['alpha', 'beta']),
    ('vendor JSON', 'application/vnd.example+json', {'hello': '中文'}),
    ('plain map', 'text/plain', <String, dynamic>{'a': 'x y'}),
    (
      'form map',
      Headers.formUrlEncodedContentType,
      <String, dynamic>{
        'a': 'x y',
        'tags': ['a', 'b'],
      },
    ),
    ('raw string', 'application/json', '{ "raw": true }'),
  ]) {
    test('$name exports the exact body sent by Dio', () async {
      final adapter = _CaptureAdapter();
      final dio = Dio()..httpClientAdapter = adapter;
      try {
        final response = await dio.post<Object?>(
          'https://example.test',
          data: data,
          options: Options(contentType: contentType),
        );
        final body = utf8.decode(adapter.bytes);
        expect(
          formatCurl(response.requestOptions),
          contains("--data-raw '$body'"),
        );
        expect(
          formatHttp(response.requestOptions).split('\r\n\r\n').last,
          body,
        );
      } finally {
        dio.close();
      }
    });
  }

  test('captured multi-value headers export the values sent by Dio', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final received = Completer<Map<String, String?>>();
    server.listen((request) async {
      received.complete({
        'X-Tags': request.headers.value('x-tags'),
        'X-Single': request.headers.value('x-single'),
        'X-Scalar': request.headers.value('x-scalar'),
      });
      request.response.write('ok');
      await request.response.close();
    });
    final collector = ManaDioCollector();
    addTearDown(collector.dispose);
    final dio = Dio()..interceptors.add(collector);
    addTearDown(() => dio.close(force: true));
    await dio.get<dynamic>(
      'http://127.0.0.1:${server.port}/',
      options: Options(
        headers: {
          'X-Tags': ['one', 'two'],
          'X-Single': ['only'],
          'X-Scalar': 'plain',
        },
      ),
    );
    final actual = await received.future;
    expect(actual, {
      'X-Tags': 'one, two',
      'X-Single': 'only',
      'X-Scalar': 'plain',
    });
    final request = collector.data.single.requestOptions;
    final curl = formatCurl(request);
    final http = formatHttp(request);
    for (final header in actual.entries) {
      expect(curl, contains("-H '${header.key}: ${header.value}'"));
      expect(http.split('\r\n'), contains('${header.key}: ${header.value}'));
    }
  });

  test('custom encoders are rejected without executing application code', () {
    var calls = 0;
    final request = RequestOptions(
      path: '/',
      data: 'text',
      requestEncoder: (value, options) {
        calls++;
        return [1, 2];
      },
    );
    expect(() => formatCurl(request), throwsUnsupportedError);
    expect(() => formatHttp(request), throwsUnsupportedError);
    expect(calls, 0);
  });
}
