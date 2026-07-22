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

  // ===== MEMBER FIELDS =====
  static const String members = 'members';
  static const String memberId = 'memberId';
  static const String joinedAt = 'joinedAt';

  // ===== MESSAGE FIELDS =====
  static const String messageId = 'messageId';
  static const String senderUid = 'senderUid';
  static const String message = 'message';
  static const String image = 'image';
  static const String isRead = 'isRead';
  static const String readBy = 'readBy';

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

  // ===== NOTIFICATION TYPES =====
  static const String typeTouring = 'touring';
  static const String typeChat = 'chat';
  static const String typeJoin = 'join';
  static const String typeSos = 'sos';
}
