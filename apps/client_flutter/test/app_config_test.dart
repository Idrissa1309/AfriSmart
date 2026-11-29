import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/core/config/app_config.dart';

void main() {
  test('uses the API URL supplied by the build define', () {
    expect(AppConfig.apiUrl, 'https://api.example.invalid/api/v1');
  });
}
