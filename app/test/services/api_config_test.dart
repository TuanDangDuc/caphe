import 'package:caphe_app/services/api/api_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiConfig environment endpoint resolution', () {
    test('productionBaseUrl points to https://acf.anhchuno.id.vn without trailing slash', () {
      expect(ApiConfig.productionBaseUrl, 'https://acf.anhchuno.id.vn');
      expect(ApiConfig.productionBaseUrl.endsWith('/'), isFalse);
    });

    test('defaults to production endpoint across debug, release, and web hosts', () {
      for (final isRelease in [false, true]) {
        for (final platform in [
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
          TargetPlatform.windows,
          TargetPlatform.linux,
        ]) {
          expect(
            ApiConfig.resolveBaseUrl(
              isReleaseMode: isRelease,
              isWeb: false,
              platform: platform,
            ),
            'https://acf.anhchuno.id.vn',
          );
        }
        for (final host in ['localhost', '127.0.0.1', 'cf.anhchuno.id.vn', 'acf.anhchuno.id.vn']) {
          expect(
            ApiConfig.resolveBaseUrl(
              isReleaseMode: isRelease,
              isWeb: true,
              webHost: host,
            ),
            'https://acf.anhchuno.id.vn',
          );
        }
      }
    });

    test('APP_ENV=local or dev resolves local endpoints on mobile, desktop, and web', () {
      expect(
        ApiConfig.resolveBaseUrl(
          appEnv: 'local',
          isReleaseMode: false,
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        'http://10.0.2.2:8080',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          appEnv: 'local',
          isReleaseMode: false,
          isWeb: false,
          platform: TargetPlatform.iOS,
        ),
        'http://localhost:8080',
      );
      expect(
        ApiConfig.resolveBaseUrl(
          appEnv: 'development',
          isReleaseMode: false,
          isWeb: true,
          webHost: 'localhost',
        ),
        'http://localhost:8080',
      );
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
