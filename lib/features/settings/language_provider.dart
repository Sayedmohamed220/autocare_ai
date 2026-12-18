import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';

final languageProvider = NotifierProvider<LanguageNotifier, String>(LanguageNotifier.new);

class LanguageNotifier extends Notifier<String> {
  @override
  String build() => ref.read(sharedPrefsProvider).getString('app_language') ?? 'en';

  Future<void> setLanguage(String code) async {
    await ref.read(sharedPrefsProvider).setString('app_language', code);
    state = code;
  }
}
