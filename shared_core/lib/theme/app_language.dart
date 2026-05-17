enum AppLanguage {
  english('en', 'English', 'English', '🇺🇸'),
  arabic('ar', 'العربية', 'Standard Arabic', '🇸🇦'),
  algerian('ar', 'الدارجة', 'Algerian Daridja', '🇩🇿');

  final String languageCode;
  final String nativeName;
  final String description;
  final String flag;

  const AppLanguage(this.languageCode, this.nativeName, this.description, this.flag);

  String get displayName => nativeName;
}
