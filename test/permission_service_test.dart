import 'package:flutter_test/flutter_test.dart';

import 'package:wacana_style_tools/services/permission_service.dart';

void main() {
  test(
    'android permission plan includes location, camera, microphone and notification',
    () {
      final permissions = PermissionService.buildRequestedPermissionNames(
        isAndroid: true,
        isIOS: false,
      );

      expect(permissions, contains('location'));
      expect(permissions, contains('camera'));
      expect(permissions, contains('microphone'));
      expect(permissions, contains('notification'));
    },
  );

  test('ios permission plan includes photo and bluetooth descriptions', () {
    final permissions = PermissionService.buildRequestedPermissionNames(
      isAndroid: false,
      isIOS: true,
    );

    expect(permissions, contains('photos'));
    expect(permissions, contains('bluetooth'));
  });
}
