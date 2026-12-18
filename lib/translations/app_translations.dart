import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'de_DE': {
          'landing_title': 'Artikel im Deutschen',
          'search_hint': 'Substantiv eingeben...',
          'error_title': 'Fehler',
          'error_empty': 'Bitte geben Sie ein Wort ein.',
          'error_invalid': 'Bitte geben Sie ein gültiges Wort ein.',
          'error_not_found': 'Wort im Wörterbuch nicht gefunden.',
        },
        'id_ID': {
          'landing_title': 'Artikel dalam Bahasa Jerman',
          'search_hint': 'Masukkan kata benda...',
          'error_title': 'Kesalahan',
          'error_empty': 'Kata tidak boleh kosong.',
          'error_invalid': 'Masukkan kata yang valid (bukan huruf acak).',
          'error_not_found': 'Kata tidak ditemukan di kamus.',
        },
        'en_US': {
          'landing_title': 'Articles in German',
          'search_hint': 'Enter a noun...',
          'error_title': 'Error',
          'error_empty': 'Please enter a word.',
          'error_invalid': 'Please enter a valid word.',
          'error_not_found': 'Word not found in dictionary.',
        },
      };
}
