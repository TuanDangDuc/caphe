import 'package:caphe_app/services/api/api_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiConfig environment endpoint resolution', () {
    test('productionBaseUrl points to https://acf.anhchuno.id.vn without trailing slash', () {
      expect(ApiConfig.productionBaseUrl, 'https://acf.anhchuno.id.vn');
      expect(ApiConfig.productionBaseUrl.endsWith('/'), isFalse);
    });

    test('debug mode uses local endpoints across platforms', () {
      expect(
        ApiConfig.resolveBaseUrl(
          isReleaseMode: false,
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        'http://10.0.2.2:8080',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          isReleaseMode: false,
          isWeb: false,
          platform: TargetPlatform.iOS,
        ),
        'http://localhost:8080',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          isReleaseMode: false,
          isWeb: false,
          platform: TargetPlatform.macOS,
        ),
        'http://localhost:8080',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          isReleaseMode: false,
          isWeb: true,
          webHost: 'localhost',
        ),
        'http://localhost:8080',
      );
    });

    test('release mode uses production endpoint on mobile, desktop, and production web hosts', () {
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      ]) {
        expect(
          ApiConfig.resolveBaseUrl(
            isReleaseMode: true,
            isWeb: false,
            platform: platform,
          ),
          'https://acf.anhchuno.id.vn',
        );
      }

      for (final host in ['cf.anhchuno.id.vn', 'acf.anhchuno.id.vn']) {
        expect(
          ApiConfig.resolveBaseUrl(
            isReleaseMode: true,
            isWeb: true,
            webHost: host,
          ),
          'https://acf.anhchuno.id.vn',
        );
      }
    });

    test('release mode on Web localhost keeps localhost endpoint normal', () {
      for (final host in ['localhost', '127.0.0.1', '::1', '[::1]']) {
        expect(
          ApiConfig.resolveBaseUrl(
            isReleaseMode: true,
            isWeb: true,
            webHost: host,
          ),
          'http://localhost:8080',
        );
      }
    });

    test('explicit APP_ENV overrides release/debug auto-detection', () {
      expect(
        ApiConfig.resolveBaseUrl(
          appEnv: 'prod',
          isReleaseMode: false,
          isWeb: true,
          webHost: 'localhost',
        ),
        'https://acf.anhchuno.id.vn',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          appEnv: 'production',
          isReleaseMode: false,
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        'https://acf.anhchuno.id.vn',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          appEnv: 'local',
          isReleaseMode: true,
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        'http://10.0.2.2:8080',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          appEnv: 'dev',
          isReleaseMode: true,
          isWeb: false,
          platform: TargetPlatform.iOS,
        ),
        'http://localhost:8080',
      );
    });

    test('API_BASE_URL override has top precedence and strips trailing slashes', () {
      expect(
        ApiConfig.resolveBaseUrl(
          overrideUrl: 'https://acf.anhchuno.id.vn/',
          appEnv: 'local',
          isReleaseMode: false,
        ),
        'https://acf.anhchuno.id.vn',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          overrideUrl: 'http://192.168.1.50:8080///',
          appEnv: 'prod',
          isReleaseMode: true,
        ),
        'http://192.168.1.50:8080',
      );
    });
  });
}
