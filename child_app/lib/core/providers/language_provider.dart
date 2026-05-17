import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_core/shared_core.dart';

export 'package:shared_core/shared_core.dart' show AppLanguage;

class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier() : super(AppLanguage.algerian); // Default to Algerian Daridja for the child kiosk

  void setLanguage(AppLanguage language) {
    state = language;
  }

  Locale get locale => Locale(state.languageCode);
}

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>((ref) {
  return LanguageNotifier();
});
