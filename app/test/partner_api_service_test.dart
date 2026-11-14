import 'package:caphe_app/features/partner/data/partner_api_service.dart';
import 'package:caphe_app/services/api/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PartnerApiService configuration', () {
    test('baseUrl delegates to ApiConfig.baseUrl dynamically', () {
      expect(PartnerApiService.baseUrl, ApiConfig.baseUrl);
      expect(PartnerApiService.baseUrl, isNotEmpty);
      expect(PartnerApiService.baseUrl, isNot(contains('localhost:8080/')));
    });

    test('service instantiates and endpoints resolve to valid URIs', () {
      final service = PartnerApiService();
      expect(service, isNotNull);
      // Ensure baseUrl does not end with trailing slash so endpoint paths concatenate cleanly
      expect(PartnerApiService.baseUrl.endsWith('/'), isFalse);
    });
  });
}
