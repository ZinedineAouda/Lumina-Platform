import 'dart:io';

void main() {
  final file = File('shared_core/lib/models/communication_tile.dart');
  String content = file.readAsStringSync();

  // Remove the field
  content = content.replaceAll('final String? labelDz;', '');
  content = content.replaceAll('this.labelDz,', '');
  
  // Remove from getLocalizedLabel
  content = content.replaceAllMapped(RegExp(r"if \(languageCode == 'darja'\) \{.*?\}", dotAll: true), (match) => '');
  content = content.replaceAll('return labelDz ?? labelAr ?? label;', '');
  
  // Remove from fromJson
  content = content.replaceAll("labelDz: json['label_dz'] as String?,", '');
  
  // Remove from toJson
  content = content.replaceAll("'label_dz': labelDz,", '');
  
  // Remove from copyWith signature
  content = content.replaceAll('String? labelDz,', '');
  // Remove from copyWith body
  content = content.replaceAll('labelDz: labelDz ?? this.labelDz,', '');

  // Remove all labelDz entries in the predefined lists
  content = content.replaceAllMapped(RegExp(r"\s*labelDz:\s*'[^']*',"), (match) => '');

  file.writeAsStringSync(content);
  print('Done removing labelDz');
}
