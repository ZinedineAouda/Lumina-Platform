/// Autism Support System - Child Data Model
///
/// Corresponds to the `children` table in Supabase (Section 3.1 blueprint).
class Child {
  final String id;
  final String parentId;
  final String name;
  final String avatarUrl;
  final String pairingCode;   // 6-digit numeric code for QR pairing
  final String qrToken;       // UUID token embedded in QR code
  final String themeColor;    // Hex color for per-child theme override
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastSeenAt;
  final String? deviceId;
  final bool isHighContrast;
  final bool isReducedMotion;

  const Child({
    required this.id,
    required this.parentId,
    required this.name,
    required this.avatarUrl,
    required this.pairingCode,
    required this.qrToken,
    required this.themeColor,
    required this.createdAt,
    required this.updatedAt,
    this.lastSeenAt,
    this.deviceId,
    this.isHighContrast = false,
    this.isReducedMotion = false,
  });

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'] as String,
      parentId: json['parent_id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatar_url'] as String? ?? '',
      pairingCode: json['pairing_code'] as String,
      qrToken: json['qr_token'] as String,
      themeColor: json['theme_color'] as String? ?? '#10B981',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      lastSeenAt: json['last_seen_at'] != null 
          ? DateTime.parse(json['last_seen_at'] as String) 
          : null,
      deviceId: json['device_id'] as String?,
      isHighContrast: json['is_high_contrast'] as bool? ?? false,
      isReducedMotion: json['is_reduced_motion'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'name': name,
      'avatar_url': avatarUrl,
      'pairing_code': pairingCode,
      'qr_token': qrToken,
      'theme_color': themeColor,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'last_seen_at': lastSeenAt?.toIso8601String(),
      'device_id': deviceId,
      'is_high_contrast': isHighContrast,
      'is_reduced_motion': isReducedMotion,
    };
  }

  Child copyWith({
    String? id,
    String? parentId,
    String? name,
    String? avatarUrl,
    String? pairingCode,
    String? qrToken,
    String? themeColor,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastSeenAt,
    String? deviceId,
    bool? isHighContrast,
    bool? isReducedMotion,
  }) {
    return Child(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      pairingCode: pairingCode ?? this.pairingCode,
      qrToken: qrToken ?? this.qrToken,
      themeColor: themeColor ?? this.themeColor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      deviceId: deviceId ?? this.deviceId,
      isHighContrast: isHighContrast ?? this.isHighContrast,
      isReducedMotion: isReducedMotion ?? this.isReducedMotion,
    );
  }

  @override
  String toString() =>
      'Child(id: $id, name: $name, pairingCode: $pairingCode)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Child && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
