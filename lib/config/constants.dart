class AppConstants {
  // Collection names - konsisten untuk seluruh project
  static const String usersCollection = 'users';
  static const String touringsCollection = 'tourings';
  static const String messagesCollection = 'messages';
  static const String notificationsCollection = 'notifications';
  static const String galleryCollection = 'gallery';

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
}
