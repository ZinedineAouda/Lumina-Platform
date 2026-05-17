import 'dart:io';

void main() {
  final file = File('child_app/lib/core/localization/child_strings.dart');
  String content = file.readAsStringSync();

  // Remove all 'case AppLanguage.darja:' lines
  content = content.replaceAll(RegExp(r'\s*case AppLanguage\.darja:'), '');

  // But if darja was returning something specific, we might leave dangling returns.
  // In ChildStrings, the structure is usually:
  // case AppLanguage.darja:
  //   return '...';
  // So let's match case AppLanguage.darja:\n\s*return '...';
  content = content.replaceAllMapped(RegExp(r"\s*case AppLanguage\.darja:\s*return\s*'.*?';"), (match) => '');

  file.writeAsStringSync(content);
  print('Done cleaning darja from child_strings');
}
