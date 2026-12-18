enum VisitOutcome {
  interested('Interested', 'Wants to hear more'),
  followUp('Follow-up', 'Needs another visit'),
  orderPlaced('Order placed', 'Ready to stock'),
  notInterested('Not interested', 'Passed for now'),
  shopClosed('Shop closed', 'No one there');

  const VisitOutcome(this.label, this.description);

  final String label;
  final String description;
}

enum SyncStatus {
  pending('Waiting'),
  syncing('Syncing'),
  synced('Synced'),
  failed('Not synced');

  const SyncStatus(this.label);

  final String label;

  bool get isSynced => this == SyncStatus.synced;

  bool get needsSync => this != SyncStatus.synced;
}

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    required this.syncStatus,
    this.photoBase64,
    this.syncAttempts = 0,
    this.syncedAt,
    this.lastSyncError,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime createdAt;
  final SyncStatus syncStatus;
  final String? photoBase64;
  final int syncAttempts;
  final DateTime? syncedAt;
  final String? lastSyncError;

  bool get hasPhoto => photoBase64 != null && photoBase64!.isNotEmpty;

  bool get hasNote => note.trim().isNotEmpty;

  Visit copyWith({
    SyncStatus? syncStatus,
    int? syncAttempts,
    DateTime? syncedAt,
    String? lastSyncError,
    bool clearError = false,
  }) {
    return Visit(
      id: id,
      shopName: shopName,
      outcome: outcome,
      note: note,
      createdAt: createdAt,
      photoBase64: photoBase64,
      syncStatus: syncStatus ?? this.syncStatus,
      syncAttempts: syncAttempts ?? this.syncAttempts,
      syncedAt: syncedAt ?? this.syncedAt,
      lastSyncError: clearError ? null : lastSyncError ?? this.lastSyncError,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopName': shopName,
      'outcome': outcome.name,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'syncStatus': syncStatus.name,
      'photoBase64': photoBase64,
      'syncAttempts': syncAttempts,
      'syncedAt': syncedAt?.toIso8601String(),
      'lastSyncError': lastSyncError,
    };
  }

  factory Visit.fromJson(Map<String, dynamic> json) {
    final storedStatus = SyncStatus.values.firstWhere(
      (status) => status.name == json['syncStatus'],
      orElse: () => SyncStatus.pending,
    );
    final outcome = VisitOutcome.values.firstWhere(
      (value) => value.name == json['outcome'],
      orElse: () => VisitOutcome.interested,
    );
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final syncedAt = DateTime.tryParse(json['syncedAt'] as String? ?? '');
    final photo = json['photoBase64'] as String?;

    return Visit(
      id: json['id'] as String? ?? '',
      shopName: json['shopName'] as String? ?? '',
      outcome: outcome,
      note: json['note'] as String? ?? '',
      createdAt: createdAt ?? DateTime.now(),
      syncStatus: storedStatus == SyncStatus.syncing
          ? SyncStatus.pending
          : storedStatus,
      photoBase64: photo == null || photo.isEmpty ? null : photo,
      syncAttempts: json['syncAttempts'] as int? ?? 0,
      syncedAt: syncedAt,
      lastSyncError: json['lastSyncError'] as String?,
    );
  }
}
