import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

enum TileCategory { need, feeling, solution, support }

class CommunicationTile {
  final String id;
  final String label;
  final String? labelAr; // Modern Standard Arabic
  final String? labelDz; // Algerian Daridja
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final String? imageUrl;
  final TileCategory category;
  final bool isCustom; 
  final String? audioUrl;
  final String? originalTileId; 
  final String? parentTileId; 

  const CommunicationTile({
    required this.id,
    required this.label,
    this.labelAr,
    this.labelDz,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.category,
    this.imageUrl,
    this.audioUrl,
    this.originalTileId,
    this.parentTileId,
    this.isCustom = false,
  });

  String getLocalizedLabel(String languageCode) {
    if (languageCode == 'dz') {
      return labelDz ?? labelAr ?? label;
    }
    if (languageCode == 'ar') {
      return labelAr ?? label;
    }
    return label;
  }

  factory CommunicationTile.fromJson(Map<String, dynamic> json) {
    return CommunicationTile(
      id: json['id'] as String,
      label: json['label'] as String,
      labelAr: json['label_ar'] as String?,
      labelDz: json['label_dz'] as String?,
      icon: iconFromName(json['icon_name'] as String? ?? 'help'),
      backgroundColor: Color(int.parse((json['background_color'] ?? '#FFFFFF').toString().replaceAll('#', '0xFF'))),
      foregroundColor: Color(int.parse((json['foreground_color'] ?? '#000000').toString().replaceAll('#', '0xFF'))),
      category: TileCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => TileCategory.need,
      ),
      imageUrl: json['image_url'] as String?,
      audioUrl: json['audio_url'] as String?,
      originalTileId: json['original_tile_id'] as String?,
      parentTileId: json['parent_tile_id'] as String?,
      isCustom: json['is_custom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'label_ar': labelAr,
      'label_dz': labelDz,
      'icon_name': nameFromIcon(icon),
      'background_color': '#${backgroundColor.value.toRadixString(16).padLeft(8, '0').substring(2)}',
      'foreground_color': '#${foregroundColor.value.toRadixString(16).padLeft(8, '0').substring(2)}',
      'category': category.name,
      'image_url': imageUrl,
      'audio_url': audioUrl,
      'original_tile_id': originalTileId,
      'parent_tile_id': parentTileId,
      'is_custom': isCustom,
    };
  }

  CommunicationTile copyWith({
    String? id,
    String? label,
    String? labelAr,
    String? labelDz,
    IconData? icon,
    Color? backgroundColor,
    Color? foregroundColor,
    TileCategory? category,
    String? imageUrl,
    String? audioUrl,
    String? originalTileId,
    String? parentTileId,
    bool? isCustom,
  }) {
    return CommunicationTile(
      id: id ?? this.id,
      label: label ?? this.label,
      labelAr: labelAr ?? this.labelAr,
      labelDz: labelDz ?? this.labelDz,
      icon: icon ?? this.icon,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      originalTileId: originalTileId ?? this.originalTileId,
      parentTileId: parentTileId ?? this.parentTileId,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  static IconData iconFromName(String name) {

    switch (name) {
      case 'restaurant': return Symbols.restaurant;
      case 'water_drop': return Symbols.water_drop;
      case 'local_drink': return Symbols.local_drink;
      case 'wc': return Symbols.wc;
      case 'bedtime': return Symbols.bedtime;
      case 'toys': return Symbols.toys;
      case 'park': return Symbols.park;
      case 'healing': return Symbols.healing;
      case 'medication': return Symbols.medication;
      case 'volunteer_activism': return Symbols.volunteer_activism;
      case 'sentiment_satisfied': return Symbols.sentiment_satisfied;
      case 'sentiment_dissatisfied': return Symbols.sentiment_dissatisfied;
      case 'mood_bad': return Symbols.mood_bad;
      case 'sentiment_very_dissatisfied': return Symbols.sentiment_very_dissatisfied;
      case 'hearing_disabled': return Symbols.hearing_disabled;
      case 'air': return Symbols.air;
      case 'music_note': return Symbols.music_note;
      case 'category': return Symbols.category;
      case 'vaping_rooms': return Symbols.vaping_rooms;
      case 'layers': return Symbols.layers;
      case 'filter_9_plus': return Symbols.filter_9_plus;
      case 'volume_up': return Symbols.volume_up;
      case 'psychology': return Symbols.psychology;
      case 'wb_sunny': return Symbols.wb_sunny;
      case 'airline_seat_flat': return Symbols.airline_seat_flat;
      case 'weekend': return Symbols.weekend;
      case 'exit_to_app': return Symbols.exit_to_app;
      case 'directions_walk': return Symbols.directions_walk;
      case 'school': return Symbols.school;
      case 'brush': return Symbols.brush;
      case 'home': return Symbols.home;
      case 'favorite': return Symbols.favorite;
      case 'star': return Symbols.star;
      case 'pets': return Symbols.pets;
      case 'sports_soccer': return Symbols.sports_soccer;
      case 'sunny': return Symbols.sunny;
      case 'cloudy': return Symbols.cloudy;
      case 'rainy': return Symbols.rainy;
      case 'bolt': return Symbols.bolt;
      case 'notifications': return Symbols.notifications;
      case 'settings': return Symbols.settings;
      case 'chat': return Symbols.chat;
      case 'call': return Symbols.call;
      case 'emergency': return Symbols.emergency;
      case 'check_circle': return Symbols.check_circle;
      case 'cancel': return Symbols.cancel;
      case 'add': return Symbols.add;
      case 'remove': return Symbols.remove;
      case 'search': return Symbols.search;
      case 'refresh': return Symbols.refresh;
      case 'visibility': return Symbols.visibility;
      case 'visibility_off': return Symbols.visibility_off;
      case 'face': return Symbols.face;
      case 'handshake': return Symbols.handshake;
      case 'clean_hands': return Symbols.clean_hands;
      case 'soap': return Symbols.soap;
      case 'shower': return Symbols.shower;
      case 'bathtub': return Symbols.bathtub;
      case 'checkroom': return Symbols.checkroom;
      case 'dry_cleaning': return Symbols.dry_cleaning;
      case 'kitchen': return Symbols.kitchen;
      case 'cookie': return Symbols.cookie;
      case 'icecream': return Symbols.icecream;
      case 'cake': return Symbols.cake;
      case 'apple': return Symbols.nutrition;
      case 'egg': return Symbols.egg;
      case 'local_pizza': return Symbols.local_pizza;
      case 'directions_car': return Symbols.directions_car;
      case 'directions_bus': return Symbols.directions_bus;
      case 'directions_bike': return Symbols.directions_bike;
      case 'directions_run': return Symbols.directions_run;
      case 'self_improvement': return Symbols.self_improvement;
      case 'spa': return Symbols.spa;
      case 'sunny_snowing': return Symbols.sunny_snowing;
      case 'wb_cloudy': return Symbols.wb_cloudy;
      case 'wb_twilight': return Symbols.wb_twilight;
      case 'nightlight': return Symbols.nightlight;
      case 'bed': return Symbols.bed;
      case 'chair': return Symbols.chair;
      case 'tv': return Symbols.tv;
      case 'computer': return Symbols.computer;
      case 'tablet': return Symbols.tablet;
      case 'smartphone': return Symbols.smartphone;
      case 'headphones': return Symbols.headphones;
      case 'videogame_asset': return Symbols.videogame_asset;
      default: return Symbols.help;
    }
  }

  static String nameFromIcon(IconData icon) {
    if (icon == Symbols.restaurant) return 'restaurant';
    if (icon == Symbols.water_drop) return 'water_drop';
    if (icon == Symbols.local_drink) return 'local_drink';
    if (icon == Symbols.wc) return 'wc';
    if (icon == Symbols.bedtime) return 'bedtime';
    if (icon == Symbols.toys) return 'toys';
    if (icon == Symbols.park) return 'park';
    if (icon == Symbols.healing) return 'healing';
    if (icon == Symbols.medication) return 'medication';
    if (icon == Symbols.volunteer_activism) return 'volunteer_activism';
    if (icon == Symbols.sentiment_satisfied) return 'sentiment_satisfied';
    if (icon == Symbols.sentiment_dissatisfied) return 'sentiment_dissatisfied';
    if (icon == Symbols.mood_bad) return 'mood_bad';
    if (icon == Symbols.sentiment_very_dissatisfied) return 'sentiment_very_dissatisfied';
    if (icon == Symbols.hearing_disabled) return 'hearing_disabled';
    if (icon == Symbols.air) return 'air';
    if (icon == Symbols.music_note) return 'music_note';
    if (icon == Symbols.category) return 'category';
    if (icon == Symbols.vaping_rooms) return 'vaping_rooms';
    if (icon == Symbols.layers) return 'layers';
    if (icon == Symbols.filter_9_plus) return 'filter_9_plus';
    if (icon == Symbols.volume_up) return 'volume_up';
    if (icon == Symbols.psychology) return 'psychology';
    if (icon == Symbols.wb_sunny) return 'wb_sunny';
    if (icon == Symbols.airline_seat_flat) return 'airline_seat_flat';
    if (icon == Symbols.weekend) return 'weekend';
    if (icon == Symbols.exit_to_app) return 'exit_to_app';
    if (icon == Symbols.directions_walk) return 'directions_walk';
    if (icon == Symbols.school) return 'school';
    if (icon == Symbols.brush) return 'brush';
    if (icon == Symbols.home) return 'home';
    if (icon == Symbols.favorite) return 'favorite';
    if (icon == Symbols.star) return 'star';
    if (icon == Symbols.pets) return 'pets';
    if (icon == Symbols.sports_soccer) return 'sports_soccer';
    if (icon == Symbols.sunny) return 'sunny';
    if (icon == Symbols.cloudy) return 'cloudy';
    if (icon == Symbols.rainy) return 'rainy';
    if (icon == Symbols.bolt) return 'bolt';
    if (icon == Symbols.notifications) return 'notifications';
    if (icon == Symbols.settings) return 'settings';
    if (icon == Symbols.chat) return 'chat';
    if (icon == Symbols.call) return 'call';
    if (icon == Symbols.emergency) return 'emergency';
    if (icon == Symbols.check_circle) return 'check_circle';
    if (icon == Symbols.cancel) return 'cancel';
    if (icon == Symbols.add) return 'add';
    if (icon == Symbols.remove) return 'remove';
    if (icon == Symbols.search) return 'search';
    if (icon == Symbols.refresh) return 'refresh';
    if (icon == Symbols.visibility) return 'visibility';
    if (icon == Symbols.visibility_off) return 'visibility_off';
    if (icon == Symbols.face) return 'face';
    if (icon == Symbols.handshake) return 'handshake';
    if (icon == Symbols.clean_hands) return 'clean_hands';
    if (icon == Symbols.soap) return 'soap';
    if (icon == Symbols.shower) return 'shower';
    if (icon == Symbols.bathtub) return 'bathtub';
    if (icon == Symbols.checkroom) return 'checkroom';
    if (icon == Symbols.dry_cleaning) return 'dry_cleaning';
    if (icon == Symbols.kitchen) return 'kitchen';
    if (icon == Symbols.cookie) return 'cookie';
    if (icon == Symbols.icecream) return 'icecream';
    if (icon == Symbols.cake) return 'cake';
    if (icon == Symbols.nutrition) return 'apple';
    if (icon == Symbols.egg) return 'egg';
    if (icon == Symbols.local_pizza) return 'local_pizza';
    if (icon == Symbols.directions_car) return 'directions_car';
    if (icon == Symbols.directions_bus) return 'directions_bus';
    if (icon == Symbols.directions_bike) return 'directions_bike';
    if (icon == Symbols.directions_run) return 'directions_run';
    if (icon == Symbols.self_improvement) return 'self_improvement';
    if (icon == Symbols.spa) return 'spa';
    if (icon == Symbols.sunny_snowing) return 'sunny_snowing';
    if (icon == Symbols.wb_cloudy) return 'wb_cloudy';
    if (icon == Symbols.wb_twilight) return 'wb_twilight';
    if (icon == Symbols.nightlight) return 'nightlight';
    if (icon == Symbols.bed) return 'bed';
    if (icon == Symbols.chair) return 'chair';
    if (icon == Symbols.tv) return 'tv';
    if (icon == Symbols.computer) return 'computer';
    if (icon == Symbols.tablet) return 'tablet';
    if (icon == Symbols.smartphone) return 'smartphone';
    if (icon == Symbols.headphones) return 'headphones';
    if (icon == Symbols.videogame_asset) return 'videogame_asset';
    return 'help';
  }

  static const List<CommunicationTile> needs = [
    CommunicationTile(
      id: 'food',
      label: 'Food',
      labelAr: 'طعام',
      labelDz: 'ماكلة',
      icon: Symbols.restaurant,
      backgroundColor: Color(0xFFFFF2E2),
      foregroundColor: Color(0xFFF2CC8F),
      category: TileCategory.need,
    ),
    CommunicationTile(
      id: 'water',
      label: 'Water',
      labelAr: 'ماء',
      labelDz: 'ما',
      icon: Symbols.water_drop,
      backgroundColor: Color(0xFFC2E8FF),
      foregroundColor: Color(0xFF98C1D9),
      category: TileCategory.need,
    ),
    CommunicationTile(
      id: 'toilet',
      label: 'Toilet',
      labelAr: 'حمام',
      labelDz: 'طواليت',
      icon: Symbols.wc,
      backgroundColor: Color(0xFFF6ECFF),
      foregroundColor: Color(0xFFBB6BD9),
      category: TileCategory.need,
    ),
    CommunicationTile(
      id: 'sleep',
      label: 'Sleep',
      labelAr: 'نوم',
      labelDz: 'رقاد',
      icon: Symbols.bedtime,
      backgroundColor: Color(0xFFE6F0FF),
      foregroundColor: Color(0xFF2F80ED),
      category: TileCategory.need,
    ),
    CommunicationTile(
      id: 'play',
      label: 'Play',
      labelAr: 'لعب',
      icon: Symbols.toys,
      backgroundColor: Color(0xFFB4EEE4),
      foregroundColor: Color(0xFF7EB6AD),
      category: TileCategory.need,
    ),
    CommunicationTile(
      id: 'go_outside',
      label: 'Go Outside',
      labelAr: 'خروج',
      labelDz: 'نخرج برا',
      icon: Symbols.park,
      backgroundColor: Color(0xFFEAF7EE),
      foregroundColor: Color(0xFF27AE60),
      category: TileCategory.need,
    ),
    CommunicationTile(
      id: 'pain',
      label: 'Pain',
      labelAr: 'ألم',
      labelDz: 'سطر',
      icon: Symbols.healing,
      backgroundColor: Color(0xFFFFEAEA),
      foregroundColor: Color(0xFFEB5757),
      category: TileCategory.need,
    ),
    CommunicationTile(
      id: 'hug',
      label: 'Hug',
      labelAr: 'حضن',
      icon: Symbols.volunteer_activism,
      backgroundColor: Color(0xFFFFF1E6),
      foregroundColor: Color(0xFFF2994A),
      category: TileCategory.need,
    ),
  ];

  static const List<CommunicationTile> feelings = [
    CommunicationTile(
      id: 'happy',
      label: 'Happy',
      labelAr: 'سعيد',
      labelDz: 'فرحان',
      icon: Symbols.sentiment_satisfied,
      backgroundColor: Color(0xFFB4EEE4),
      foregroundColor: Color(0xFF7EB6AD),
      category: TileCategory.feeling,
    ),
    CommunicationTile(
      id: 'sad',
      label: 'Sad',
      labelAr: 'حزين',
      icon: Symbols.sentiment_dissatisfied,
      backgroundColor: Color(0xFFC2E8FF),
      foregroundColor: Color(0xFF98C1D9),
      category: TileCategory.feeling,
    ),
    CommunicationTile(
      id: 'angry',
      label: 'Angry',
      labelAr: 'غاضب',
      labelDz: 'زعفان',
      icon: Symbols.mood_bad,
      backgroundColor: Color(0xFFFFEAEA),
      foregroundColor: Color(0xFFEB5757),
      category: TileCategory.feeling,
    ),
    CommunicationTile(
      id: 'scared',
      label: 'Scared',
      labelAr: 'خائف',
      labelDz: 'خايف',
      icon: Symbols.sentiment_very_dissatisfied,
      backgroundColor: Color(0xFFF6ECFF),
      foregroundColor: Color(0xFFBB6BD9),
      category: TileCategory.feeling,
    ),
    CommunicationTile(
      id: 'tired',
      label: 'Tired',
      labelAr: 'متعب',
      labelDz: 'عيان',
      icon: Symbols.bedtime,
      backgroundColor: Color(0xFFE6F0FF),
      foregroundColor: Color(0xFF2F80ED),
      category: TileCategory.feeling,
    ),
    CommunicationTile(
      id: 'overwhelmed',
      label: 'Too Much',
      labelAr: 'كثير جداً',
      labelDz: 'بزاف عليا',
      icon: Symbols.hearing_disabled,
      backgroundColor: Color(0xFFF2F2F2),
      foregroundColor: Color(0xFF828282),
      category: TileCategory.feeling,
    ),
  ];

  static const List<CommunicationTile> solutions = [
    CommunicationTile(
      id: 'deep_breath',
      label: 'Deep Breath',
      labelAr: 'تنفس عميق',
      labelDz: 'نتنفس شوية',
      icon: Symbols.air,
      backgroundColor: Color(0xFFB4EEE4),
      foregroundColor: Color(0xFF7EB6AD),
      category: TileCategory.solution,
    ),
    CommunicationTile(
      id: 'music',
      label: 'Listen to Music',
      labelAr: 'استماع للموسيقى',
      icon: Symbols.music_note,
      backgroundColor: Color(0xFFC2E8FF),
      foregroundColor: Color(0xFF98C1D9),
      category: TileCategory.solution,
    ),
    CommunicationTile(
      id: 'fidget',
      label: 'Fidget Toy',
      labelAr: 'لعبة حسية',
      icon: Symbols.category,
      backgroundColor: Color(0xFFFFF2E2),
      foregroundColor: Color(0xFFF2CC8F),
      category: TileCategory.solution,
    ),
    CommunicationTile(
      id: 'dark_room',
      label: 'Quiet Space',
      labelAr: 'مكان هادئ',
      labelDz: 'بلاصة كالم',
      icon: Symbols.vaping_rooms,
      backgroundColor: Color(0xFFF6ECFF),
      foregroundColor: Color(0xFFBB6BD9),
      category: TileCategory.solution,
    ),
    CommunicationTile(
      id: 'weighted_blanket',
      label: 'Cozy Blanket',
      labelAr: 'بطانية مريحة',
      icon: Symbols.layers,
      backgroundColor: Color(0xFFF2F2F2),
      foregroundColor: Color(0xFF4F4F4F),
      category: TileCategory.solution,
    ),
    CommunicationTile(
      id: 'counting',
      label: 'Count to 10',
      labelAr: 'عد للعشرة',
      icon: Symbols.filter_9_plus,
      backgroundColor: Color(0xFFFFEAEA),
      foregroundColor: Color(0xFFEB5757),
      category: TileCategory.solution,
    ),
  ];

  static Map<String, List<CommunicationTile>> defaultSolutions = {
    'happy': [
      CommunicationTile(
        id: 'happy_sol_1',
        label: 'Share Joy',
        labelAr: 'مشاركة الفرحة',
        icon: Symbols.sentiment_satisfied,
        backgroundColor: const Color(0xFFE9F8F0),
        foregroundColor: const Color(0xFF6FCF97),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'happy_sol_2',
        label: 'Favorite Toy',
        labelAr: 'لعبة مفضلة',
        icon: Symbols.toys,
        backgroundColor: const Color(0xFFFFF8E1),
        foregroundColor: const Color(0xFFF2C94C),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'happy_sol_3',
        label: 'Go for a Walk',
        labelAr: 'نزهة',
        icon: Symbols.park,
        backgroundColor: const Color(0xFFEAF7EE),
        foregroundColor: const Color(0xFF27AE60),
        category: TileCategory.solution,
      ),
    ],
    'sad': [
      CommunicationTile(
        id: 'sad_sol_1',
        label: 'Hug',
        labelAr: 'حضن',
        icon: Symbols.volunteer_activism,
        backgroundColor: const Color(0xFFFFF1E6),
        foregroundColor: const Color(0xFFF2994A),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'sad_sol_2',
        label: 'Play a Game',
        labelAr: 'لعبة',
        icon: Symbols.toys,
        backgroundColor: const Color(0xFFE9F8F0),
        foregroundColor: const Color(0xFF6FCF97),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'sad_sol_3',
        label: 'Quiet Space',
        labelAr: 'مكان هادئ',
        icon: Symbols.vaping_rooms,
        backgroundColor: const Color(0xFFF6ECFF),
        foregroundColor: const Color(0xFFBB6BD9),
        category: TileCategory.solution,
      ),
    ],
    'angry': [
      CommunicationTile(
        id: 'angry_sol_1',
        label: 'Go to Mom',
        labelAr: 'الذهاب لشخص مريح (الأم)',
        icon: Symbols.psychology,
        backgroundColor: const Color(0xFFEAF6FF),
        foregroundColor: const Color(0xFF56CCF2),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'angry_sol_2',
        label: 'Quiet Room',
        labelAr: 'غرفة هادئة',
        icon: Symbols.vaping_rooms,
        backgroundColor: const Color(0xFFF6ECFF),
        foregroundColor: const Color(0xFFBB6BD9),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'angry_sol_3',
        label: 'Toy',
        labelAr: 'لعبة',
        icon: Symbols.toys,
        backgroundColor: const Color(0xFFE9F8F0),
        foregroundColor: const Color(0xFF6FCF97),
        category: TileCategory.solution,
      ),
    ],
    'scared': [
      CommunicationTile(
        id: 'scared_sol_1',
        label: 'Safe Space',
        labelAr: 'مكان آمن',
        icon: Symbols.vaping_rooms,
        backgroundColor: const Color(0xFFF2F2F2),
        foregroundColor: const Color(0xFF828282),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'scared_sol_2',
        label: 'Turn on Light',
        labelAr: 'إضاءة الغرفة',
        icon: Symbols.wb_sunny,
        backgroundColor: const Color(0xFFFFF8E1),
        foregroundColor: const Color(0xFFF2C94C),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'scared_sol_3',
        label: 'Familiar Toy',
        labelAr: 'لعبة مألوفة',
        icon: Symbols.toys,
        backgroundColor: const Color(0xFFE9F8F0),
        foregroundColor: const Color(0xFF6FCF97),
        category: TileCategory.solution,
      ),
    ],
    'tired': [
      CommunicationTile(
        id: 'tired_sol_1',
        label: 'Sleep',
        labelAr: 'النوم',
        icon: Symbols.bedtime,
        backgroundColor: const Color(0xFFE6F0FF),
        foregroundColor: const Color(0xFF2F80ED),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'tired_sol_2',
        label: 'Lie Down',
        labelAr: 'الاستلقاء',
        icon: Symbols.airline_seat_flat,
        backgroundColor: const Color(0xFFF2F2F2),
        foregroundColor: const Color(0xFF4F4F4F),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'tired_sol_3',
        label: 'Rest',
        labelAr: 'الراحة',
        icon: Symbols.weekend,
        backgroundColor: const Color(0xFFEAF7EE),
        foregroundColor: const Color(0xFF27AE60),
        category: TileCategory.solution,
      ),
    ],
    'overwhelmed': [
      CommunicationTile(
        id: 'overwhelmed_sol_1',
        label: 'Quiet Space',
        labelAr: 'مكان هادئ',
        icon: Symbols.vaping_rooms,
        backgroundColor: const Color(0xFFF6ECFF),
        foregroundColor: const Color(0xFFBB6BD9),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'overwhelmed_sol_2',
        label: 'Noise Cancelling',
        labelAr: 'سماعات عازلة',
        icon: Symbols.hearing_disabled,
        backgroundColor: const Color(0xFFF2F2F2),
        foregroundColor: const Color(0xFF828282),
        category: TileCategory.solution,
      ),
      CommunicationTile(
        id: 'overwhelmed_sol_3',
        label: 'Leave Room',
        labelAr: 'الخروج من المكان',
        icon: Symbols.exit_to_app,
        backgroundColor: const Color(0xFFFFEAEA),
        foregroundColor: const Color(0xFFEB5757),
        category: TileCategory.solution,
      ),
    ],
  };

  static const List<CommunicationTile> supports = [];
}

