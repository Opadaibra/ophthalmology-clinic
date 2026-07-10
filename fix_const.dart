import 'dart:io';

void main() {
  List<String> targetFiles = [
    'lib/screens/login_screen.dart',
    'lib/screens/home_screen.dart',
    'lib/widgets/doctor_info_card.dart',
    'lib/widgets/search_bar.dart',
    'lib/screens/patients/patients_list_screen.dart',
    'lib/screens/settings/settings_screen.dart',
    'lib/widgets/prescription_widget.dart',
    'lib/screens/patients/patient_details_screen.dart',
    'lib/screens/examinations/examination_details_screen.dart',
  ];

  for (String path in targetFiles) {
    File file = File(path);
    if (!file.existsSync()) continue;
    String content = file.readAsStringSync();
    content = content.replaceAll(RegExp(r'\bconst\b\s+'), '');
    file.writeAsStringSync(content);
    print('Stripped const from $path');
  }
}
