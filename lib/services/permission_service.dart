class PermissionService {
  static List<String> buildRequestedPermissionNames({
    required bool isAndroid,
    required bool isIOS,
  }) {
    final permissions = <String>[];

    if (isAndroid) {
      permissions.addAll([
        'internet',
        'bluetooth',
        'location',
        'camera',
        'microphone',
        'notification',
        'battery',
        'storage',
      ]);
    }

    if (isIOS) {
      permissions.addAll([
        'internet',
        'bluetooth',
        'location',
        'photos',
        'camera',
        'microphone',
        'notification',
        'battery',
      ]);
    }

    return permissions;
  }
}
