class AddUserResult {
  final int userId;
  final bool isSynced;

  const AddUserResult({required this.userId, required this.isSynced});

  String get successMessage => isSynced
      ? 'User saved and synced successfully.'
      : 'User saved offline. It will sync automatically when you are back online.';
}
