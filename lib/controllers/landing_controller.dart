import 'package:dasdieder_artikel/data/german_dictionary.dart';
import 'package:dasdieder_artikel/theme/cetta_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LandingController extends GetxController {
  final TextEditingController textController = TextEditingController();
  final RxInt selectedTabIndex = 0.obs;
  final RxString resultText = ''.obs;
  final Rxn<GermanWordEntry> currentEntry = Rxn<GermanWordEntry>();
  final RxBool isLoading = false.obs;
  final RxString appVersion = ''.obs;

  final GetConnect _client = GetConnect(timeout: const Duration(seconds: 6));
  final FlutterTts _flutterTts = FlutterTts();

  final List<String> tabs = const ['Deutsche', 'Indonesisch', 'Englisch'];
  final List<String> langCodes = const ['de', 'id', 'en'];
  final List<Locale> locales = const [
    Locale('de', 'DE'),
    Locale('id', 'ID'),
    Locale('en', 'US'),
  ];

  @override
  void onInit() {
    super.onInit();
    _initTts();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    appVersion.value = '${info.version}(${info.buildNumber})';
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('de-DE');
    await _flutterTts.setSpeechRate(0.45);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> speakGerman(String text) async {
    if (text.isEmpty) return;
    await _flutterTts.setLanguage('de-DE');
    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  @override
  void onClose() {
    _flutterTts.stop();
    textController.dispose();
    _client.dispose();
    super.onClose();
  }

  Future<void> selectTab(int index) async {
    if (selectedTabIndex.value == index) return;
    final previousIndex = selectedTabIndex.value;
    selectedTabIndex.value = index;
    Get.updateLocale(locales[index]);

    final rawInput = textController.text.trim();
    if (rawInput.isEmpty) return;

    final translated = await _translateInputOnSwitch(
      rawInput: rawInput,
      fromIndex: previousIndex,
      toIndex: index,
    );
    if (translated != null && translated.isNotEmpty) {
      textController.text = translated;
      textController.selection = TextSelection.collapsed(
        offset: translated.length,
      );
    }
  }

  void selectDeclension(String value) {
    if (value.isEmpty || value == '-') return;
    resultText.value = value;
  }

  Future<void> searchArticle() async {
    final rawInput = textController.text.trim();

    if (rawInput.isEmpty) {
      _showErrorSnackbar('error_empty'.tr);
      return;
    }

    if (!_isValidWordFormat(rawInput)) {
      _showErrorSnackbar('error_invalid'.tr);
      return;
    }

    var normalized = rawInput.toLowerCase();
    if (selectedTabIndex.value == 0) {
      normalized = _stripLeadingArticle(normalized);
    }

    // 1. Check local dictionary first
    final localEntry = _lookupLocal(normalized);
    if (localEntry != null) {
      currentEntry.value = localEntry;
      resultText.value = _resolveResultText(localEntry, rawInput, normalized);
      return;
    }

    // 2. Fallback to online translation & Wiktionary lookup
    isLoading.value = true;
    try {
      String germanWord = normalized;

      if (selectedTabIndex.value != 0) {
        final translated = await _translateText(
          rawInput,
          fromLang: langCodes[selectedTabIndex.value],
          toLang: 'de',
        );
        if (translated == null) {
          _showErrorSnackbar('error_not_found'.tr);
          return;
        }
        germanWord = _stripLeadingArticle(translated.toLowerCase());

        final translatedLocal = GermanDictionary.findGermanNoun(germanWord);
        if (translatedLocal != null) {
          currentEntry.value = translatedLocal;
          resultText.value = translatedLocal.resolveMatchedForm(
            germanWord,
            rawWithArticle: translated,
          );
          return;
        }
      }

      final capitalized = _capitalizeGermanNoun(germanWord);
      final fetchedEntry = await _fetchGermanEntry(capitalized);
      if (fetchedEntry == null) {
        _showErrorSnackbar('error_not_found'.tr);
        return;
      }

      currentEntry.value = fetchedEntry;
      resultText.value = fetchedEntry.resolveMatchedForm(
        germanWord,
        rawWithArticle: selectedTabIndex.value == 0 ? rawInput : null,
      );
    } catch (_) {
      _showErrorSnackbar('error_not_found'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  bool _isValidWordFormat(String input) {
    final letterOnlyRegex = RegExp(r'^[a-zA-ZäöüÄÖÜß\s-]+$');
    if (!letterOnlyRegex.hasMatch(input)) return false;

    final cleaned = input.replaceAll(RegExp(r'[\s-]'), '');
    if (cleaned.length < 2) return false;

    final hasVowel = RegExp(r'[aeiouäöüyAEIOUÄÖÜY]').hasMatch(cleaned);
    if (!hasVowel) return false;

    final hasRepeatedChars = RegExp(r'(.)\1{3,}').hasMatch(cleaned.toLowerCase());
    if (hasRepeatedChars) return false;

    return true;
  }

  String _stripLeadingArticle(String input) {
    return input
        .replaceFirst(
          RegExp(
            r'^(der|die|das|des|dem|den|ein|eine)\s+',
            caseSensitive: false,
          ),
          '',
        )
        .trim();
  }

  String _resolveResultText(
    GermanWordEntry entry,
    String rawInput,
    String normalized,
  ) {
    if (selectedTabIndex.value == 1) {
      final parts = normalized.split('-');
      final isIndonesianPlural = parts.length == 2 && parts[0] == parts[1];
      if (isIndonesianPlural && entry.plural != null) {
        return entry.resolveMatchedForm(entry.plural!);
      }
      return entry.formatted;
    }
    if (selectedTabIndex.value == 2) {
      final isEnglishPlural =
          !GermanDictionary.englishToGerman.containsKey(normalized);
      if (isEnglishPlural && entry.plural != null) {
        return entry.resolveMatchedForm(entry.plural!);
      }
      return entry.formatted;
    }
    return entry.resolveMatchedForm(normalized, rawWithArticle: rawInput);
  }

  GermanWordEntry? _lookupLocal(String normalized, {int? tabIndex}) {
    final index = tabIndex ?? selectedTabIndex.value;
    if (index == 1) {
      return GermanDictionary.findIndonesianNoun(normalized);
    }
    if (index == 2) {
      return GermanDictionary.findEnglishNoun(normalized);
    }
    return GermanDictionary.findGermanNoun(normalized);
  }

  Future<String?> _translateInputOnSwitch({
    required String rawInput,
    required int fromIndex,
    required int toIndex,
  }) async {
    var normalized = rawInput.toLowerCase();
    if (fromIndex == 0) {
      normalized = _stripLeadingArticle(normalized);
    }

    final localEntry = _lookupLocal(normalized, tabIndex: fromIndex);
    if (localEntry != null) {
      final localTranslated = GermanDictionary.findTranslationByGermanKey(
        localEntry.word,
        toIndex,
      );
      if (localTranslated != null) {
        return localTranslated;
      }
    }

    final translated = await _translateText(
      rawInput,
      fromLang: langCodes[fromIndex],
      toLang: langCodes[toIndex],
    );
    if (translated == null) return null;

    if (toIndex == 0) {
      return _capitalizeGermanNoun(_stripLeadingArticle(translated));
    }
    return translated;
  }

  String _capitalizeGermanNoun(String word) {
    if (word.isEmpty) return word;
    return word[0].toUpperCase() + word.substring(1);
  }

  Future<String?> _translateText(
    String text, {
    required String fromLang,
    required String toLang,
  }) async {
    final url =
        'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=$fromLang|$toLang';
    final response = await _client.get(url);
    if (!response.isOk || response.body is! Map) return null;

    final data = response.body as Map;
    final responseData = data['responseData'];
    if (responseData is! Map) return null;

    final translatedText = responseData['translatedText']?.toString().trim();
    if (translatedText == null || translatedText.isEmpty) return null;

    final matchScore = double.tryParse(responseData['match']?.toString() ?? '0') ?? 0;
    if (matchScore == 0 &&
        translatedText.toLowerCase() == text.toLowerCase()) {
      return null;
    }

    return translatedText;
  }

  Future<GermanWordEntry?> _fetchGermanEntry(
    String capitalizedNoun, {
    int depth = 0,
  }) async {
    final url =
        'https://de.wiktionary.org/w/api.php?action=query&titles=${Uri.encodeComponent(capitalizedNoun)}&prop=revisions&rvprop=content&format=json&origin=*';
    final response = await _client.get(url);
    if (!response.isOk || response.body is! Map) return null;

    final query = (response.body as Map)['query'];
    if (query is! Map) return null;

    final pages = query['pages'];
    if (pages is! Map || pages.isEmpty) return null;

    final firstPage = pages.values.first;
    if (firstPage is! Map || firstPage.containsKey('missing')) return null;

    final revisions = firstPage['revisions'];
    if (revisions is! List || revisions.isEmpty) return null;

    final content = (revisions.first as Map)['*']?.toString();
    if (content == null) return null;

    if (!content.contains('Substantiv Übersicht')) {
      if (depth == 0) {
        final lemmaMatch = RegExp(
          r'\{\{Grundformverweis(?:\s+Dekl)?\|([^|}\n]+)',
        ).firstMatch(content);
        final singularLemma = lemmaMatch?.group(1)?.trim();
        if (singularLemma != null && singularLemma.isNotEmpty) {
          final localMatch =
              GermanDictionary.findGermanNoun(singularLemma.toLowerCase());
          if (localMatch != null) return localMatch;
          return _fetchGermanEntry(
            _capitalizeGermanNoun(singularLemma),
            depth: 1,
          );
        }
      }
      return null;
    }

    final genusMatch = RegExp(r'\|Genus(?:\s*\d*)?\s*=\s*([mfn])').firstMatch(content);
    if (genusMatch == null) return null;

    String? article;
    switch (genusMatch.group(1)) {
      case 'm':
        article = 'der';
        break;
      case 'f':
        article = 'die';
        break;
      case 'n':
        article = 'das';
        break;
    }
    if (article == null) return null;

    final pluralMatch = RegExp(r'\|Nominativ Plural(?:\s*\d*)?\s*=\s*([^\n|\}]+)').firstMatch(content);
    final rawPlural = pluralMatch?.group(1)?.trim();
    final plural = (rawPlural == null || rawPlural.isEmpty || rawPlural == '—' || rawPlural == '-')
        ? null
        : rawPlural;

    final genMatch = RegExp(r'\|Genitiv Singular(?:\s*\d*)?\s*=\s*([^\n|\}]+)').firstMatch(content);
    final rawGen = genMatch?.group(1)?.trim();
    final genitiveSingular = (rawGen == null || rawGen.isEmpty || rawGen == '—' || rawGen == '-')
        ? null
        : rawGen;

    return GermanWordEntry(
      article: article,
      word: capitalizedNoun,
      plural: plural,
      genitiveSingular: genitiveSingular,
    );
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'error_title'.tr,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: CettaColors.error,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.error_outline, color: Colors.white),
    );
  }
}
