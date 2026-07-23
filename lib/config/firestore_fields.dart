class FirestoreFields {
  // ===== USER FIELDS =====
  static const String uid = 'uid';
  static const String name = 'name';
  static const String email = 'email';
  static const String phone = 'phone';
  static const String motorcycle = 'motorcycle';
  static const String community = 'community';
  static const String bio = 'bio';
  static const String photoUrl = 'photoUrl';
  static const String role = 'role';
  static const String isPremium = 'isPremium';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
  static const String lastLogin = 'lastLogin';
  static const String lastLocation = 'lastLocation';

  // ===== TOURING FIELDS =====
  static const String touringId = 'touringId';
  static const String title = 'title';
  static const String description = 'description';
  static const String destination = 'destination';
  static const String meetingPoint = 'meetingPoint';
  static const String meetingPointGeo = 'meetingPointGeo';
  static const String ownerUid = 'ownerUid';
  static const String status = 'status';
  static const String startTime = 'startTime';
  static const String endTime = 'endTime';
  static const String maxMembers = 'maxMembers';
  static const String route = 'route';
  static const String waypoints = 'waypoints'; // NEW: array of {lat, lng, name}
  static const String routePolyline = 'routePolyline'; // NEW: array of GeoPoint
  static const String estimatedDistance = 'estimatedDistance'; // NEW: meter
  static const String estimatedDuration = 'estimatedDuration'; // NEW: menit
  static const String convoySettings = 'convoySettings'; // NEW: map of settings

  // ===== MEMBER FIELDS =====
  static const String members = 'members';
  static const String memberId = 'memberId';
  static const String joinedAt = 'joinedAt';
  static const String isFront = 'isFront'; // NEW
  static const String isBack = 'isBack'; // NEW
  static const String progressToDestination =
      'progressToDestination'; // NEW: 0.0 - 1.0
  static const String distanceFromLeader = 'distanceFromLeader'; // NEW: meter

  // ===== MESSAGE FIELDS =====
  static const String messageId = 'messageId';
  static const String senderUid = 'senderUid';
  static const String message = 'message';
  static const String image = 'image';
  static const String isRead = 'isRead';
  static const String readBy = 'readBy';
  static const String locationShare = 'locationShare'; // NEW: {lat, lng, name}

  // ===== NOTIFICATION FIELDS =====
  static const String notificationId = 'notificationId';
  static const String receiverUid = 'receiverUid';
  static const String notifTitle = 'title';
  static const String body = 'body';
  static const String type = 'type';
  static const String notifData = 'data';
  static const String isReadNotif = 'isRead';
  static const String touringRef = 'touringRef';

  // ===== GALLERY FIELDS =====
  static const String imageId = 'imageId';
  static const String uploadedBy = 'uploadedBy';
  static const String imageUrl = 'imageUrl';
  static const String caption = 'caption';

  // ===== TOURING STATUS =====
  static const String statusPlanning = 'planning';
  static const String statusOngoing = 'ongoing';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  // ===== VISIBILITY =====
  static const String visibility = 'visibility';
  static const String visibilityPublic = 'public';
  static const String visibilityPrivate = 'private';

  // ===== LIVE TOURING FIELDS =====
  static const String inviteCode = 'inviteCode';
  static const String isLiveActive = 'isLiveActive';
  static const String latitude = 'latitude';
  static const String longitude = 'longitude';
  static const String lastUpdate = 'lastUpdate';
  static const String memberStatus = 'memberStatus';

  // ===== NEW LOCATION FIELDS =====
  static const String destinationGeo = 'destinationGeo';
  static const String date = 'date';
  static const String departureTime = 'departureTime';
  static const String speed = 'speed';
  static const String batteryLevel = 'batteryLevel';
  static const String heading = 'heading';
  static const String isOffRoute = 'isOffRoute';
  static const String stoppedDuration = 'stoppedDuration';
  static const String isAtMeetingPoint = 'isAtMeetingPoint';
  static const String isAtDestination = 'isAtDestination';

  // ===== LOCATION HISTORY =====
  static const String locationHistory = 'locationHistory';
  static const String timestamp = 'timestamp';

  // ===== MEMBER STATUS VALUES =====
  static const String memberStatusActive = 'active';
  static const String memberStatusPaused = 'paused';
  static const String memberStatusOffline = 'offline';
  static const String memberStatusEmergency = 'emergency';
  static const String memberStatusLeft = 'left';

  // ===== CHECKPOINT FIELDS (NEW) =====
  static const String checkpointId = 'checkpointId';
  static const String checkpointName = 'name';
  static const String checkpointType = 'type';
  static const String checkpointCreatedBy = 'createdBy';
  static const String checkpointIsActive = 'isActive';

  // ===== NOTIFICATION TYPES =====
  static const String typeTouring = 'touring';
  static const String typeChat = 'chat';
  static const String typeJoin = 'join';
  static const String typeSos = 'sos';
  static const String typeAlert = 'alert';
  static const String typeArrival = 'arrival';
  static const String typeDeparture = 'departure';
  static const String typeCheckpoint = 'checkpoint'; // NEW
  static const String typeConvoyWarning = 'convoy_warning'; // NEW
}
