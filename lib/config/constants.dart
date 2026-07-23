class AppConstants {
  // Collection names - konsisten untuk seluruh project
  static const String usersCollection = 'users';
  static const String touringsCollection = 'tourings';
  static const String messagesCollection = 'messages';
  static const String notificationsCollection = 'notifications';
  static const String galleryCollection = 'gallery';

  // Live Touring
  static const int inviteCodeLength = 6;
  static const int locationUpdateIntervalSeconds = 15;
  static const double locationUpdateDistanceMeters = 30.0;
  static const String appScheme = 'wacanastyle';
  static const String joinPath = 'join';

  // Smart Convoy
  static const double convoyGapWarningMeters = 1000.0; // 1 km
  static const int maxStoppedDurationSeconds = 300; // 5 menit
  static const double offRouteThresholdMeters = 200.0; // 200m dari rute

  // Geocoding (MapTiler)
  static const int geocodingDebounceMs = 500;
  static const String maptilerGeocodingBaseUrl =
      'https://api.maptiler.com/geocoding';

  // Default values
  static const String defaultPhotoUrl = 'default_avatar';
  static const String defaultRole = 'user';
  static const String defaultCommunity = 'Wacana Style';
  static const String defaultBio = 'Anggota Komunitas Wacana Style';

  // Pagination
  static const int pageSize = 20;
  static const int notificationLimit = 10;
  static const int touringLimit = 10;

  // Storage paths
  static const String storageAvatars = 'avatars';
  static const String storageGallery = 'gallery';
  static const String storageDocuments = 'documents';
  static const String storageChat = 'chat';

  // ===== CHECKPOINT =====
  static const String checkpointsCollection = 'checkpoints';
  static const List<String> checkpointTypes = [
    'spbu',
    'rest_area',
    'masjid',
    'rumah_makan',
    'pos_polisi',
    'bengkel',
    'other',
  ];
  static const String checkpointTypeSpbu = 'spbu';
  static const String checkpointTypeRestArea = 'rest_area';
  static const String checkpointTypeMasjid = 'masjid';
  static const String checkpointTypeRumahMakan = 'rumah_makan';
  static const String checkpointTypePosPolisi = 'pos_polisi';
  static const String checkpointTypeBengkel = 'bengkel';
  static const String checkpointTypeOther = 'other';

  // ===== MAP LAYER NAMES =====
  static const String mapLayerStreets = 'Streets';
  static const String mapLayerOutdoor = 'Outdoor';
  static const String mapLayerSatellite = 'Satellite';
  static const String mapLayerHybrid = 'Hybrid';

  // ===== NOTIFICATION TYPES =====
  static const String notifTypeCheckpoint = 'checkpoint';
  static const String notifTypeConvoyWarning = 'convoy_warning';
  static const String notifTypeMemberJoined = 'member_joined';
  static const String notifTypeMemberLeft = 'member_left';
}
