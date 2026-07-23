/// Model untuk state Smart Convoy
///
/// Menyimpan informasi realtime tentang rombongan:
/// - Anggota paling depan
/// - Anggota paling belakang
/// - Jarak antar anggota
/// - Peringatan
class ConvoyState {
  final int totalMembers;
  final int activeMembers;
  final ConvoyMemberInfo? frontMember;
  final ConvoyMemberInfo? backMember;
  final double convoyGapMeters;
  final List<ConvoyMemberInfo> stoppedMembers;
  final List<ConvoyMemberInfo> offRouteMembers;
  final List<ConvoyMemberInfo> leftBehindMembers;
  final List<ConvoyMemberInfo> sosMembers;
  final DateTime lastUpdated;

  const ConvoyState({
    this.totalMembers = 0,
    this.activeMembers = 0,
    this.frontMember,
    this.backMember,
    this.convoyGapMeters = 0,
    this.stoppedMembers = const [],
    this.offRouteMembers = const [],
    this.leftBehindMembers = const [],
    this.sosMembers = const [],
    required this.lastUpdated,
  });

  bool get hasWarnings =>
      stoppedMembers.isNotEmpty ||
      offRouteMembers.isNotEmpty ||
      leftBehindMembers.isNotEmpty ||
      sosMembers.isNotEmpty;

  bool get hasSOS => sosMembers.isNotEmpty;

  String get gapFormatted {
    if (convoyGapMeters < 1000) {
      return '${convoyGapMeters.toStringAsFixed(0)} m';
    }
    return '${(convoyGapMeters / 1000).toStringAsFixed(1)} km';
  }
}

/// Info singkat anggota dalam konteks convoy
class ConvoyMemberInfo {
  final String uid;
  final String name;
  final String photoUrl;
  final String motorcycle;
  final double latitude;
  final double longitude;
  final double speed;
  final String memberStatus;
  final double distanceFromLeader;
  final bool isFront;
  final bool isBack;

  const ConvoyMemberInfo({
    required this.uid,
    required this.name,
    this.photoUrl = '',
    this.motorcycle = '',
    required this.latitude,
    required this.longitude,
    this.speed = 0,
    this.memberStatus = 'active',
    this.distanceFromLeader = 0,
    this.isFront = false,
    this.isBack = false,
  });

  factory ConvoyMemberInfo.fromMap(Map<String, dynamic> data) {
    return ConvoyMemberInfo(
      uid: (data['uid'] ?? '').toString(),
      name: (data['name'] ?? 'Anggota').toString(),
      photoUrl: (data['photoUrl'] ?? '').toString(),
      motorcycle: (data['motorcycle'] ?? '').toString(),
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      speed: (data['speed'] as num?)?.toDouble() ?? 0,
      memberStatus: (data['memberStatus'] ?? 'active').toString(),
      distanceFromLeader: (data['distanceFromLeader'] as num?)?.toDouble() ?? 0,
      isFront: (data['isFront'] ?? false) as bool,
      isBack: (data['isBack'] ?? false) as bool,
    );
  }

  String get speedFormatted {
    if (speed < 1) return '0 km/h';
    return '${speed.toStringAsFixed(0)} km/h';
  }

  String get distanceFormatted {
    if (distanceFromLeader < 1000) {
      return '${distanceFromLeader.toStringAsFixed(0)} m';
    }
    return '${(distanceFromLeader / 1000).toStringAsFixed(1)} km';
  }
}
