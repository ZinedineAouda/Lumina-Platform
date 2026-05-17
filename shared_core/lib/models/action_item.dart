/// Autism Support System - Action Item Data Model
///
/// Corresponds to the `actions` table in Supabase (Section 3.1 blueprint).
/// Represents a single communication event from the child kiosk.
library;

/// The top-level category of a child's communicated action.
enum ActionCategory {
  need,    // "I need something" (green branch)
  feeling, // "I feel something" (blue branch)
  solution, // "I am using a solution" (purple branch)
  support, // "Parent Intervention" (Support branch)
}

/// Severity/intensity level (3-tier system, no words required)
enum ActionIntensity {
  low,    // Mild / manageable
  medium, // Moderate / needs attention
  high,   // Strong / immediate support needed
}

class ActionItem {
  final String id;
  final String childId;
  final ActionCategory category;
  final String iconName;       // Maps to a Flutter icon or custom SVG key
  final String colorHex;       // Display color for the tile at time of tap
  final String labelKey;       // i18n key (e.g. "action.need.hungry")
  final ActionIntensity intensity;
  final bool isAcknowledged;   // Parent has seen/responded to this
  final DateTime createdAt;
  final String? imageUrl;      // Custom tile image URL (for parent popup display)
  final String? audioUrl;      // Custom tile audio URL (for parent audio playback)
  final String? labelAr;       // Arabic translation

  const ActionItem({
    required this.id,
    required this.childId,
    required this.category,
    required this.iconName,
    required this.colorHex,
    required this.labelKey,
    required this.intensity,
    required this.isAcknowledged,
    required this.createdAt,
    this.imageUrl,
    this.audioUrl,
    this.labelAr,
  });

  factory ActionItem.fromJson(Map<String, dynamic> json) {
    return ActionItem(
      id: json['id'] as String,
      childId: json['child_id'] as String,
      category: ActionCategory.values.byName(json['category'] as String),
      iconName: json['icon_name'] as String,
      colorHex: json['color_hex'] as String,
      labelKey: json['label_key'] as String,
      intensity: ActionIntensity.values.byName(
        json['intensity'] as String? ?? 'medium',
      ),
      isAcknowledged: json['is_acknowledged'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      imageUrl: json['image_url'] as String?,
      audioUrl: json['audio_url'] as String?,
      labelAr: json['label_ar'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_id': childId,
      'category': category.name,
      'icon_name': iconName,
      'color_hex': colorHex,
      'label_key': labelKey,
      'intensity': intensity.name,
      'is_acknowledged': isAcknowledged,
      'created_at': createdAt.toIso8601String(),
      if (imageUrl != null) 'image_url': imageUrl,
      if (audioUrl != null) 'audio_url': audioUrl,
      if (labelAr != null) 'label_ar': labelAr,
    };
  }

  ActionItem copyWith({
    String? id,
    String? childId,
    ActionCategory? category,
    String? iconName,
    String? colorHex,
    String? labelKey,
    ActionIntensity? intensity,
    bool? isAcknowledged,
    DateTime? createdAt,
    String? imageUrl,
    String? audioUrl,
    String? labelAr,
  }) {
    return ActionItem(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      category: category ?? this.category,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      labelKey: labelKey ?? this.labelKey,
      intensity: intensity ?? this.intensity,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      labelAr: labelAr ?? this.labelAr,
    );
  }

  @override
  String toString() =>
      'ActionItem(id: $id, category: ${category.name}, labelKey: $labelKey)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ActionItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
