import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:survey_person_login_page/utils/user_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('UserService Tests', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    test('getUserName returns default User when no data stored', () async {
      final userName = await UserService.getUserName();
      expect(userName, equals('User'));
    });

    test('getUserData returns empty map when no data stored', () async {
      final userData = await UserService.getUserData();
      expect(userData, isA<Map<String, String?>>());
      expect(userData['id'], isNull);
      expect(userData['name'], isNull);
      expect(userData['email'], isNull);
      expect(userData['phone'], isNull);
    });

    test('getUserId returns null when no user stored', () async {
      final userId = await UserService.getUserId();
      expect(userId, isNull);
    });

    test('getProfilePhoto returns null when no photo stored', () async {
      final photo = await UserService.getProfilePhoto();
      expect(photo, isNull);
    });
  });
}