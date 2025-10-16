import 'package:flutter_test/flutter_test.dart';

// Import all test files
import 'unit/auth_service_test.dart' as auth_service_tests;
import 'unit/user_service_test.dart' as user_service_tests;
import 'unit/models_test.dart' as models_tests;
import 'widget/login_screen_test.dart' as login_screen_tests;
import 'widget/home_screen_test.dart' as home_screen_tests;
import 'widget/custom_button_test.dart' as custom_button_tests;

void main() {
  group('V Survey App Tests', () {
    group('Unit Tests', () {
      auth_service_tests.main();
      user_service_tests.main();
      models_tests.main();
    });

    group('Widget Tests', () {
      login_screen_tests.main();
      home_screen_tests.main();
      custom_button_tests.main();
    });
  });
}