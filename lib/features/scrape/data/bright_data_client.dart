import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:scrape_intelligence/core/config.dart';

import '../domain/entities/product.dart';

class BrightDataException implements Exception {
  BrightDataException(this.message);
  final String message;

  @override
  String toString() => message;
}

class BrightDataClient {
  BrightDataClient({http.Client? httpClient})
      : _ownsClient = httpClient == null,
        _http = httpClient ?? http.Client();

  final bool _ownsClient;
  final http.Client _http;

  void close() {
    if (_ownsClient) _http.close();
  }

  /// Same path the Bright Data CLI uses: trigger_immediate → get_result.
  Future<Product> scrape(String url) async {
    if (!AppConfig.hasToken) {
      throw BrightDataException(
        'Missing API token. Run with '
        '--dart-define=BRIGHT_DATA_API_TOKEN=your_token',
      );
    }

    final triggerUri = Uri.parse(
      '${AppConfig.apiBase}/dca/trigger_immediate',
    ).replace(queryParameters: {'collector': AppConfig.collectorId});

    final trigger = await _http.post(
      triggerUri,
      headers: {
        'Authorization': 'Bearer ${AppConfig.apiToken}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'url': url}),
    );

    if (trigger.statusCode == 401) {
      throw BrightDataException('Unauthorized. Check your Bright Data API token.');
    }
    if (trigger.statusCode < 200 || trigger.statusCode >= 300) {
      throw BrightDataException(
        'Trigger failed (${trigger.statusCode}): ${trigger.body}',
      );
    }

    final triggerJson = jsonDecode(trigger.body);
    if (triggerJson is! Map<String, dynamic>) {
      throw BrightDataException('Unexpected trigger response.');
    }
    final responseId = triggerJson['response_id'] as String?;
    if (responseId == null || responseId.isEmpty) {
      throw BrightDataException('No response_id from Bright Data.');
    }

    final resultJson = await _pollResult(responseId);
    return _productFromPayload(resultJson, fallbackUrl: url);
  }

  Future<dynamic> _pollResult(String responseId) async {
    final uri = Uri.parse('${AppConfig.apiBase}/dca/get_result').replace(
      queryParameters: {
        'response_id': responseId,
        'timeout': '50s',
      },
    );

    for (var attempt = 0; attempt < 24; attempt++) {
      final response = await _http.get(
        uri,
        headers: {'Authorization': 'Bearer ${AppConfig.apiToken}'},
      );

      if (response.statusCode == 202) {
        await Future<void>.delayed(const Duration(seconds: 2));
        continue;
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw BrightDataException(
          'Result failed (${response.statusCode}): ${response.body}',
        );
      }

      return jsonDecode(response.body);
    }

    throw BrightDataException('Timed out waiting for scraper results.');
  }

  Product _productFromPayload(dynamic payload, {required String fallbackUrl}) {
    Map<String, dynamic>? row;
    if (payload is List && payload.isNotEmpty && payload.first is Map) {
      row = Map<String, dynamic>.from(payload.first as Map);
    } else if (payload is Map<String, dynamic>) {
      row = payload;
    }
    if (row == null) {
      throw BrightDataException('Scraper returned no product rows.');
    }
    row.putIfAbsent('input', () => {'url': fallbackUrl});
    return Product.fromJson(row);
  }
}
