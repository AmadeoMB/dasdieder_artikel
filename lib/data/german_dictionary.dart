class DeclensionRow {
  final String kasus;
  final String singular;
  final String plural;

  const DeclensionRow({
    required this.kasus,
    required this.singular,
    required this.plural,
  });
}

class GermanWordEntry {
  final String article;
  final String word;
  final String? plural;
  final String? genitiveSingular;
  final bool isWeakMasculine;

  const GermanWordEntry({
    required this.article,
    required this.word,
    this.plural,
    this.genitiveSingular,
    this.isWeakMasculine = false,
  });

  String get formatted => '$article $word';

  String resolveMatchedForm(String queryNoun, {String? rawWithArticle}) {
    final rows = declensionRows;
    final rawLower = rawWithArticle?.trim().toLowerCase();

    if (rawLower != null) {
      for (final row in rows) {
        if (row.singular.toLowerCase() == rawLower) return row.singular;
      }
      for (final row in rows) {
        if (row.plural != '-' && row.plural.toLowerCase() == rawLower) {
          return row.plural;
        }
      }
    }

    final target = queryNoun.trim().toLowerCase();
    for (final row in rows) {
      if (_extractNoun(row.singular).toLowerCase() == target) {
        return row.singular;
      }
    }
    for (final row in rows) {
      if (row.plural == '-') continue;
      if (_extractNoun(row.plural).toLowerCase() == target) {
        return row.plural;
      }
    }

    return formatted;
  }

  String _extractNoun(String form) {
    final parts = form.split(' ');
    return parts.length > 1 ? parts.sublist(1).join(' ') : form;
  }

  List<DeclensionRow> get declensionRows {
    final artLower = article.toLowerCase();

    final String nomArtSg;
    final String genArtSg;
    final String datArtSg;
    final String akkArtSg;

    switch (artLower) {
      case 'der':
        nomArtSg = 'der';
        genArtSg = 'des';
        datArtSg = 'dem';
        akkArtSg = 'den';
        break;
      case 'die':
        nomArtSg = 'die';
        genArtSg = 'der';
        datArtSg = 'der';
        akkArtSg = 'die';
        break;
      case 'das':
      default:
        nomArtSg = 'das';
        genArtSg = 'des';
        datArtSg = 'dem';
        akkArtSg = 'das';
        break;
    }

    final nomWordSg = word;
    final genWordSg = _resolveGenitiveSingular(artLower);
    final datWordSg = _resolveDativeSingular();
    final akkWordSg = _resolveAccusativeSingular();

    final hasPlural = plural != null && plural!.trim().isNotEmpty;
    final pluralBase = hasPlural ? plural!.trim() : '';
    final datPlural = hasPlural ? _resolveDativePlural(pluralBase) : '';

    return [
      DeclensionRow(
        kasus: 'Nominativ',
        singular: '$nomArtSg $nomWordSg',
        plural: hasPlural ? 'die $pluralBase' : '-',
      ),
      DeclensionRow(
        kasus: 'Genitiv',
        singular: '$genArtSg $genWordSg',
        plural: hasPlural ? 'der $pluralBase' : '-',
      ),
      DeclensionRow(
        kasus: 'Dativ',
        singular: '$datArtSg $datWordSg',
        plural: hasPlural ? 'den $datPlural' : '-',
      ),
      DeclensionRow(
        kasus: 'Akkusativ',
        singular: '$akkArtSg $akkWordSg',
        plural: hasPlural ? 'die $pluralBase' : '-',
      ),
    ];
  }

  String _resolveGenitiveSingular(String artLower) {
    if (genitiveSingular != null && genitiveSingular!.isNotEmpty) {
      return genitiveSingular!;
    }
    if (artLower == 'die') return word;
    if (isWeakMasculine) return _appendWeakEnding(word);

    final lower = word.toLowerCase();
    if (lower.endsWith('s') ||
        lower.endsWith('ß') ||
        lower.endsWith('x') ||
        lower.endsWith('z') ||
        lower.endsWith('sch')) {
      return '${word}es';
    }
    return '${word}s';
  }

  String _resolveDativeSingular() {
    if (isWeakMasculine) return _appendWeakEnding(word);
    if (word.toLowerCase() == 'herz') return '${word}en';
    return word;
  }

  String _resolveAccusativeSingular() {
    if (isWeakMasculine) return _appendWeakEnding(word);
    return word;
  }

  String _appendWeakEnding(String noun) {
    return noun.toLowerCase().endsWith('e') ? '${noun}n' : '${noun}en';
  }

  String _resolveDativePlural(String pluralWord) {
    final lower = pluralWord.toLowerCase();
    if (lower.endsWith('n') || lower.endsWith('s')) {
      return pluralWord;
    }
    return '${pluralWord}n';
  }
}

class GermanDictionary {
  static GermanWordEntry? findGermanNoun(String normalized) {
    final direct = germanNouns[normalized];
    if (direct != null) return direct;

    for (final entry in germanNouns.values) {
      if (entry.plural?.toLowerCase() == normalized) {
        return entry;
      }
      for (final row in entry.declensionRows) {
        final sgNoun = row.singular.split(' ').skip(1).join(' ').toLowerCase();
        if (sgNoun == normalized) return entry;

        if (row.plural != '-') {
          final plNoun = row.plural.split(' ').skip(1).join(' ').toLowerCase();
          if (plNoun == normalized) return entry;
        }
      }
    }
    return null;
  }

  static GermanWordEntry? findIndonesianNoun(String normalized) {
    final directKey = indonesianToGerman[normalized];
    if (directKey != null) return germanNouns[directKey];

    final parts = normalized.split('-');
    if (parts.length == 2 && parts[0] == parts[1]) {
      final baseKey = indonesianToGerman[parts[0]];
      if (baseKey != null) return germanNouns[baseKey];
    }
    return null;
  }

  static GermanWordEntry? findEnglishNoun(String normalized) {
    final directKey = englishToGerman[normalized];
    if (directKey != null) return germanNouns[directKey];

    if (normalized.endsWith('ies') && normalized.length > 3) {
      final yForm = '${normalized.substring(0, normalized.length - 3)}y';
      final key = englishToGerman[yForm];
      if (key != null) return germanNouns[key];
    }
    if (normalized.endsWith('es') && normalized.length > 2) {
      final base = normalized.substring(0, normalized.length - 2);
      final key = englishToGerman[base];
      if (key != null) return germanNouns[key];
    }
    if (normalized.endsWith('s') && normalized.length > 1) {
      final base = normalized.substring(0, normalized.length - 1);
      final key = englishToGerman[base];
      if (key != null) return germanNouns[key];
    }
    return null;
  }

  static String? findTranslationByGermanKey(String germanKey, int targetTab) {
    final normalizedKey = germanKey.toLowerCase();
    if (targetTab == 0) {
      return germanNouns[normalizedKey]?.word;
    }
    if (targetTab == 1) {
      for (final entry in indonesianToGerman.entries) {
        if (entry.value == normalizedKey) return entry.key;
      }
    }
    if (targetTab == 2) {
      for (final entry in englishToGerman.entries) {
        if (entry.value == normalizedKey) return entry.key;
      }
    }
    return null;
  }

  static const Map<String, GermanWordEntry> germanNouns = {
    'haus': GermanWordEntry(
      article: 'das',
      word: 'Haus',
      plural: 'Häuser',
      genitiveSingular: 'Hauses',
    ),
    'tisch': GermanWordEntry(
      article: 'der',
      word: 'Tisch',
      plural: 'Tische',
      genitiveSingular: 'Tisches',
    ),
    'stuhl': GermanWordEntry(
      article: 'der',
      word: 'Stuhl',
      plural: 'Stühle',
      genitiveSingular: 'Stuhls',
    ),
    'buch': GermanWordEntry(
      article: 'das',
      word: 'Buch',
      plural: 'Bücher',
      genitiveSingular: 'Buches',
    ),
    'tür': GermanWordEntry(article: 'die', word: 'Tür', plural: 'Türen'),
    'fenster': GermanWordEntry(
      article: 'das',
      word: 'Fenster',
      plural: 'Fenster',
    ),
    'zimmer': GermanWordEntry(
      article: 'das',
      word: 'Zimmer',
      plural: 'Zimmer',
    ),
    'küche': GermanWordEntry(article: 'die', word: 'Küche', plural: 'Küchen'),
    'bett': GermanWordEntry(
      article: 'das',
      word: 'Bett',
      plural: 'Betten',
      genitiveSingular: 'Bettes',
    ),
    'lampe': GermanWordEntry(article: 'die', word: 'Lampe', plural: 'Lampen'),
    'auto': GermanWordEntry(article: 'das', word: 'Auto', plural: 'Autos'),
    'fahrrad': GermanWordEntry(
      article: 'das',
      word: 'Fahrrad',
      plural: 'Fahrräder',
    ),
    'zug': GermanWordEntry(article: 'der', word: 'Zug', plural: 'Züge'),
    'bus': GermanWordEntry(article: 'der', word: 'Bus', plural: 'Busse'),
    'flugzeug': GermanWordEntry(
      article: 'das',
      word: 'Flugzeug',
      plural: 'Flugzeuge',
    ),
    'straße': GermanWordEntry(
      article: 'die',
      word: 'Straße',
      plural: 'Straßen',
    ),
    'stadt': GermanWordEntry(article: 'die', word: 'Stadt', plural: 'Städte'),
    'dorf': GermanWordEntry(article: 'das', word: 'Dorf', plural: 'Dörfer'),
    'land': GermanWordEntry(article: 'das', word: 'Land', plural: 'Länder'),
    'schule': GermanWordEntry(
      article: 'die',
      word: 'Schule',
      plural: 'Schulen',
    ),
    'universität': GermanWordEntry(
      article: 'die',
      word: 'Universität',
      plural: 'Universitäten',
    ),
    'lehrer': GermanWordEntry(
      article: 'der',
      word: 'Lehrer',
      plural: 'Lehrer',
    ),
    'lehrerin': GermanWordEntry(
      article: 'die',
      word: 'Lehrerin',
      plural: 'Lehrerinnen',
    ),
    'schüler': GermanWordEntry(
      article: 'der',
      word: 'Schüler',
      plural: 'Schüler',
    ),
    'student': GermanWordEntry(
      article: 'der',
      word: 'Student',
      plural: 'Studenten',
      isWeakMasculine: true,
    ),
    'mann': GermanWordEntry(
      article: 'der',
      word: 'Mann',
      plural: 'Männer',
      genitiveSingular: 'Mannes',
    ),
    'frau': GermanWordEntry(article: 'die', word: 'Frau', plural: 'Frauen'),
    'kind': GermanWordEntry(
      article: 'das',
      word: 'Kind',
      plural: 'Kinder',
      genitiveSingular: 'Kindes',
    ),
    'junge': GermanWordEntry(
      article: 'der',
      word: 'Junge',
      plural: 'Jungen',
      isWeakMasculine: true,
    ),
    'mädchen': GermanWordEntry(
      article: 'das',
      word: 'Mädchen',
      plural: 'Mädchen',
    ),
    'vater': GermanWordEntry(article: 'der', word: 'Vater', plural: 'Väter'),
    'mutter': GermanWordEntry(
      article: 'die',
      word: 'Mutter',
      plural: 'Mütter',
    ),
    'bruder': GermanWordEntry(
      article: 'der',
      word: 'Bruder',
      plural: 'Brüder',
    ),
    'schwester': GermanWordEntry(
      article: 'die',
      word: 'Schwester',
      plural: 'Schwestern',
    ),
    'freund': GermanWordEntry(
      article: 'der',
      word: 'Freund',
      plural: 'Freunde',
    ),
    'freundin': GermanWordEntry(
      article: 'die',
      word: 'Freundin',
      plural: 'Freundinnen',
    ),
    'familie': GermanWordEntry(
      article: 'die',
      word: 'Familie',
      plural: 'Familien',
    ),
    'hund': GermanWordEntry(article: 'der', word: 'Hund', plural: 'Hunde'),
    'katze': GermanWordEntry(article: 'die', word: 'Katze', plural: 'Katzen'),
    'vogel': GermanWordEntry(article: 'der', word: 'Vogel', plural: 'Vögel'),
    'fisch': GermanWordEntry(article: 'der', word: 'Fisch', plural: 'Fische'),
    'pferd': GermanWordEntry(article: 'das', word: 'Pferd', plural: 'Pferde'),
    'apfel': GermanWordEntry(article: 'der', word: 'Apfel', plural: 'Äpfel'),
    'banane': GermanWordEntry(
      article: 'die',
      word: 'Banane',
      plural: 'Bananen',
    ),
    'brot': GermanWordEntry(article: 'das', word: 'Brot', plural: 'Brote'),
    'wasser': GermanWordEntry(
      article: 'das',
      word: 'Wasser',
      plural: 'Wässer',
    ),
    'kaffee': GermanWordEntry(
      article: 'der',
      word: 'Kaffee',
      plural: 'Kaffees',
    ),
    'tee': GermanWordEntry(article: 'der', word: 'Tee', plural: 'Tees'),
    'milch': GermanWordEntry(article: 'die', word: 'Milch'),
    'käse': GermanWordEntry(article: 'der', word: 'Käse', plural: 'Käse'),
    'fleisch': GermanWordEntry(article: 'das', word: 'Fleisch'),
    'reis': GermanWordEntry(article: 'der', word: 'Reis'),
    'ei': GermanWordEntry(article: 'das', word: 'Ei', plural: 'Eier'),
    'zucker': GermanWordEntry(article: 'der', word: 'Zucker'),
    'salz': GermanWordEntry(article: 'das', word: 'Salz', plural: 'Salze'),
    'sonne': GermanWordEntry(article: 'die', word: 'Sonne', plural: 'Sonnen'),
    'mond': GermanWordEntry(article: 'der', word: 'Mond', plural: 'Monde'),
    'stern': GermanWordEntry(article: 'der', word: 'Stern', plural: 'Sterne'),
    'himmel': GermanWordEntry(
      article: 'der',
      word: 'Himmel',
      plural: 'Himmel',
    ),
    'baum': GermanWordEntry(article: 'der', word: 'Baum', plural: 'Bäume'),
    'blume': GermanWordEntry(article: 'die', word: 'Blume', plural: 'Blumen'),
    'berg': GermanWordEntry(article: 'der', word: 'Berg', plural: 'Berge'),
    'meer': GermanWordEntry(article: 'das', word: 'Meer', plural: 'Meere'),
    'fluss': GermanWordEntry(
      article: 'der',
      word: 'Fluss',
      plural: 'Flüsse',
    ),
    'regen': GermanWordEntry(article: 'der', word: 'Regen', plural: 'Regen'),
    'wind': GermanWordEntry(article: 'der', word: 'Wind', plural: 'Winde'),
    'tag': GermanWordEntry(article: 'der', word: 'Tag', plural: 'Tage'),
    'nacht': GermanWordEntry(article: 'die', word: 'Nacht', plural: 'Nächte'),
    'morgen': GermanWordEntry(
      article: 'der',
      word: 'Morgen',
      plural: 'Morgen',
    ),
    'abend': GermanWordEntry(article: 'der', word: 'Abend', plural: 'Abende'),
    'woche': GermanWordEntry(article: 'die', word: 'Woche', plural: 'Wochen'),
    'monat': GermanWordEntry(article: 'der', word: 'Monat', plural: 'Monate'),
    'jahr': GermanWordEntry(article: 'das', word: 'Jahr', plural: 'Jahre'),
    'zeit': GermanWordEntry(article: 'die', word: 'Zeit', plural: 'Zeiten'),
    'uhr': GermanWordEntry(article: 'die', word: 'Uhr', plural: 'Uhren'),
    'handy': GermanWordEntry(article: 'das', word: 'Handy', plural: 'Handys'),
    'computer': GermanWordEntry(
      article: 'der',
      word: 'Computer',
      plural: 'Computer',
    ),
    'schlüssel': GermanWordEntry(
      article: 'der',
      word: 'Schlüssel',
      plural: 'Schlüssel',
    ),
    'tasche': GermanWordEntry(
      article: 'die',
      word: 'Tasche',
      plural: 'Taschen',
    ),
    'geld': GermanWordEntry(article: 'das', word: 'Geld', plural: 'Gelder'),
    'arbeit': GermanWordEntry(
      article: 'die',
      word: 'Arbeit',
      plural: 'Arbeiten',
    ),
    'musik': GermanWordEntry(article: 'die', word: 'Musik'),
    'bild': GermanWordEntry(article: 'das', word: 'Bild', plural: 'Bilder'),
    'wort': GermanWordEntry(article: 'das', word: 'Wort', plural: 'Wörter'),
    'sprache': GermanWordEntry(
      article: 'die',
      word: 'Sprache',
      plural: 'Sprachen',
    ),
    'kopf': GermanWordEntry(article: 'der', word: 'Kopf', plural: 'Köpfe'),
    'hand': GermanWordEntry(article: 'die', word: 'Hand', plural: 'Hände'),
    'auge': GermanWordEntry(article: 'das', word: 'Auge', plural: 'Augen'),
    'herz': GermanWordEntry(
      article: 'das',
      word: 'Herz',
      plural: 'Herzen',
      genitiveSingular: 'Herzens',
    ),
    'artikel': GermanWordEntry(
      article: 'der',
      word: 'Artikel',
      plural: 'Artikel',
    ),
    'party': GermanWordEntry(article: 'die', word: 'Party', plural: 'Partys'),
    'laptop': GermanWordEntry(article: 'der', word: 'Laptop', plural: 'Laptops'),
    'tablet': GermanWordEntry(article: 'das', word: 'Tablet', plural: 'Tablets'),
    'smartphone': GermanWordEntry(
      article: 'das',
      word: 'Smartphone',
      plural: 'Smartphones',
    ),
    'internet': GermanWordEntry(article: 'das', word: 'Internet'),
    'e-mail': GermanWordEntry(article: 'die', word: 'E-Mail', plural: 'E-Mails'),
    'email': GermanWordEntry(article: 'die', word: 'E-Mail', plural: 'E-Mails'),
    'blog': GermanWordEntry(article: 'der', word: 'Blog', plural: 'Blogs'),
    'podcast': GermanWordEntry(
      article: 'der',
      word: 'Podcast',
      plural: 'Podcasts',
    ),
    'video': GermanWordEntry(article: 'das', word: 'Video', plural: 'Videos'),
    'foto': GermanWordEntry(article: 'das', word: 'Foto', plural: 'Fotos'),
    'film': GermanWordEntry(article: 'der', word: 'Film', plural: 'Filme'),
    'ticket': GermanWordEntry(article: 'das', word: 'Ticket', plural: 'Tickets'),
    'hotel': GermanWordEntry(article: 'das', word: 'Hotel', plural: 'Hotels'),
    'restaurant': GermanWordEntry(
      article: 'das',
      word: 'Restaurant',
      plural: 'Restaurants',
    ),
    'supermarkt': GermanWordEntry(
      article: 'der',
      word: 'Supermarkt',
      plural: 'Supermärkte',
    ),
    'job': GermanWordEntry(article: 'der', word: 'Job', plural: 'Jobs'),
    'team': GermanWordEntry(article: 'das', word: 'Team', plural: 'Teams'),
    'meeting': GermanWordEntry(
      article: 'das',
      word: 'Meeting',
      plural: 'Meetings',
    ),
    'projekt': GermanWordEntry(
      article: 'das',
      word: 'Projekt',
      plural: 'Projekte',
    ),
    'manager': GermanWordEntry(
      article: 'der',
      word: 'Manager',
      plural: 'Manager',
    ),
    'chef': GermanWordEntry(article: 'der', word: 'Chef', plural: 'Chefs'),
    'boss': GermanWordEntry(
      article: 'der',
      word: 'Boss',
      plural: 'Bosse',
      genitiveSingular: 'Bosses',
    ),
    'star': GermanWordEntry(article: 'der', word: 'Star', plural: 'Stars'),
    'fan': GermanWordEntry(article: 'der', word: 'Fan', plural: 'Fans'),
    'hobby': GermanWordEntry(article: 'das', word: 'Hobby', plural: 'Hobbys'),
    'sport': GermanWordEntry(article: 'der', word: 'Sport'),
    'training': GermanWordEntry(
      article: 'das',
      word: 'Training',
      plural: 'Trainings',
    ),
    'match': GermanWordEntry(
      article: 'das',
      word: 'Match',
      plural: 'Matches',
      genitiveSingular: 'Matches',
    ),
    'game': GermanWordEntry(article: 'das', word: 'Game', plural: 'Games'),
    'app': GermanWordEntry(article: 'die', word: 'App', plural: 'Apps'),
    'link': GermanWordEntry(article: 'der', word: 'Link', plural: 'Links'),
    'chat': GermanWordEntry(article: 'der', word: 'Chat', plural: 'Chats'),
    'post': GermanWordEntry(article: 'der', word: 'Post', plural: 'Posts'),
    'account': GermanWordEntry(
      article: 'der',
      word: 'Account',
      plural: 'Accounts',
    ),
    'passwort': GermanWordEntry(
      article: 'das',
      word: 'Passwort',
      plural: 'Passwörter',
    ),
    'router': GermanWordEntry(article: 'der', word: 'Router', plural: 'Router'),
    'server': GermanWordEntry(article: 'der', word: 'Server', plural: 'Server'),
    'cloud': GermanWordEntry(article: 'die', word: 'Cloud', plural: 'Clouds'),
    'code': GermanWordEntry(article: 'der', word: 'Code', plural: 'Codes'),
    'bug': GermanWordEntry(article: 'der', word: 'Bug', plural: 'Bugs'),
    'update': GermanWordEntry(article: 'das', word: 'Update', plural: 'Updates'),
    'download': GermanWordEntry(
      article: 'der',
      word: 'Download',
      plural: 'Downloads',
    ),
    'upload': GermanWordEntry(article: 'der', word: 'Upload', plural: 'Uploads'),
    'shop': GermanWordEntry(article: 'der', word: 'Shop', plural: 'Shops'),
    'trend': GermanWordEntry(article: 'der', word: 'Trend', plural: 'Trends'),
    'style': GermanWordEntry(article: 'der', word: 'Style', plural: 'Styles'),
    'look': GermanWordEntry(article: 'der', word: 'Look', plural: 'Looks'),
    'stress': GermanWordEntry(
      article: 'der',
      word: 'Stress',
      genitiveSingular: 'Stresses',
    ),
    'park': GermanWordEntry(article: 'der', word: 'Park', plural: 'Parks'),
    'taxi': GermanWordEntry(article: 'das', word: 'Taxi', plural: 'Taxis'),
    'baby': GermanWordEntry(article: 'das', word: 'Baby', plural: 'Babys'),
    'sandwich': GermanWordEntry(
      article: 'das',
      word: 'Sandwich',
      plural: 'Sandwiches',
    ),
    'burger': GermanWordEntry(article: 'der', word: 'Burger', plural: 'Burger'),
    'snack': GermanWordEntry(article: 'der', word: 'Snack', plural: 'Snacks'),
    'drink': GermanWordEntry(article: 'der', word: 'Drink', plural: 'Drinks'),
    'cocktail': GermanWordEntry(
      article: 'der',
      word: 'Cocktail',
      plural: 'Cocktails',
    ),
    'festival': GermanWordEntry(
      article: 'das',
      word: 'Festival',
      plural: 'Festivals',
    ),
    'konzert': GermanWordEntry(
      article: 'das',
      word: 'Konzert',
      plural: 'Konzerte',
    ),
  };

  static const Map<String, String> indonesianToGerman = {
    'rumah': 'haus',
    'meja': 'tisch',
    'kursi': 'stuhl',
    'buku': 'buch',
    'pintu': 'tür',
    'jendela': 'fenster',
    'kamar': 'zimmer',
    'ruangan': 'zimmer',
    'dapur': 'küche',
    'kasur': 'bett',
    'tempat tidur': 'bett',
    'lampu': 'lampe',
    'mobil': 'auto',
    'sepeda': 'fahrrad',
    'kereta': 'zug',
    'bus': 'bus',
    'pesawat': 'flugzeug',
    'jalan': 'straße',
    'kota': 'stadt',
    'desa': 'dorf',
    'negara': 'land',
    'sekolah': 'schule',
    'universitas': 'universität',
    'guru': 'lehrer',
    'murid': 'schüler',
    'siswa': 'schüler',
    'mahasiswa': 'student',
    'pria': 'mann',
    'laki-laki': 'mann',
    'wanita': 'frau',
    'perempuan': 'frau',
    'anak': 'kind',
    'anak laki-laki': 'junge',
    'anak perempuan': 'mädchen',
    'ayah': 'vater',
    'bapak': 'vater',
    'ibu': 'mutter',
    'saudara laki-laki': 'bruder',
    'saudara perempuan': 'schwester',
    'teman': 'freund',
    'keluarga': 'familie',
    'anjing': 'hund',
    'kucing': 'katze',
    'burung': 'vogel',
    'ikan': 'fisch',
    'kuda': 'pferd',
    'apel': 'apfel',
    'pisang': 'banane',
    'roti': 'brot',
    'air': 'wasser',
    'kopi': 'kaffee',
    'teh': 'tee',
    'susu': 'milch',
    'keju': 'käse',
    'daging': 'fleisch',
    'nasi': 'reis',
    'beras': 'reis',
    'telur': 'ei',
    'gula': 'zucker',
    'garam': 'salz',
    'matahari': 'sonne',
    'bulan': 'mond',
    'bintang': 'stern',
    'langit': 'himmel',
    'pohon': 'baum',
    'bunga': 'blume',
    'gunung': 'berg',
    'laut': 'meer',
    'sungai': 'fluss',
    'hujan': 'regen',
    'angin': 'wind',
    'hari': 'tag',
    'malam': 'nacht',
    'pagi': 'morgen',
    'sore': 'abend',
    'minggu': 'woche',
    'tahun': 'jahr',
    'waktu': 'zeit',
    'jam': 'uhr',
    'ponsel': 'handy',
    'hp': 'handy',
    'komputer': 'computer',
    'kunci': 'schlüssel',
    'tas': 'tasche',
    'uang': 'geld',
    'pekerjaan': 'arbeit',
    'kerja': 'arbeit',
    'musik': 'musik',
    'gambar': 'bild',
    'kata': 'wort',
    'bahasa': 'sprache',
    'kepala': 'kopf',
    'tangan': 'hand',
    'mata': 'auge',
    'hati': 'herz',
    'jantung': 'herz',
    'artikel': 'artikel',
    'pesta': 'party',
    'party': 'party',
    'laptop': 'laptop',
    'tablet': 'tablet',
    'smartphone': 'smartphone',
    'internet': 'internet',
    'email': 'email',
    'surel': 'email',
    'blog': 'blog',
    'podcast': 'podcast',
    'video': 'video',
    'foto': 'foto',
    'film': 'film',
    'tiket': 'ticket',
    'hotel': 'hotel',
    'restoran': 'restaurant',
    'supermarket': 'supermarkt',
    'tim': 'team',
    'rapat': 'meeting',
    'proyek': 'projekt',
    'manajer': 'manager',
    'bos': 'boss',
    'atasan': 'chef',
    'penggemar': 'fan',
    'hobi': 'hobby',
    'olahraga': 'sport',
    'latihan': 'training',
    'pertandingan': 'match',
    'permainan': 'game',
    'aplikasi': 'app',
    'tautan': 'link',
    'obrolan': 'chat',
    'akun': 'account',
    'kata sandi': 'passwort',
    'password': 'passwort',
    'awan': 'cloud',
    'kode': 'code',
    'pembaruan': 'update',
    'unduhan': 'download',
    'unggahan': 'upload',
    'toko': 'shop',
    'tren': 'trend',
    'gaya': 'style',
    'stres': 'stress',
    'taman': 'park',
    'taksi': 'taxi',
    'bayi': 'baby',
    'roti lapis': 'sandwich',
    'burger': 'burger',
    'camilan': 'snack',
    'minuman': 'drink',
    'festival': 'festival',
    'konser': 'konzert',
  };

  static const Map<String, String> englishToGerman = {
    'house': 'haus',
    'home': 'haus',
    'table': 'tisch',
    'chair': 'stuhl',
    'book': 'buch',
    'door': 'tür',
    'window': 'fenster',
    'room': 'zimmer',
    'kitchen': 'küche',
    'bed': 'bett',
    'lamp': 'lampe',
    'car': 'auto',
    'bicycle': 'fahrrad',
    'bike': 'fahrrad',
    'train': 'zug',
    'bus': 'bus',
    'airplane': 'flugzeug',
    'plane': 'flugzeug',
    'street': 'straße',
    'road': 'straße',
    'city': 'stadt',
    'village': 'dorf',
    'country': 'land',
    'school': 'schule',
    'university': 'universität',
    'teacher': 'lehrer',
    'student': 'student',
    'pupil': 'schüler',
    'man': 'mann',
    'woman': 'frau',
    'child': 'kind',
    'kid': 'kind',
    'boy': 'junge',
    'girl': 'mädchen',
    'father': 'vater',
    'mother': 'mutter',
    'brother': 'bruder',
    'sister': 'schwester',
    'friend': 'freund',
    'family': 'familie',
    'dog': 'hund',
    'cat': 'katze',
    'bird': 'vogel',
    'fish': 'fisch',
    'horse': 'pferd',
    'apple': 'apfel',
    'banana': 'banane',
    'bread': 'brot',
    'water': 'wasser',
    'coffee': 'kaffee',
    'tea': 'tee',
    'milk': 'milch',
    'cheese': 'käse',
    'meat': 'fleisch',
    'rice': 'reis',
    'egg': 'ei',
    'sugar': 'zucker',
    'salt': 'salz',
    'sun': 'sonne',
    'moon': 'mond',
    'star': 'stern',
    'sky': 'himmel',
    'tree': 'baum',
    'flower': 'blume',
    'mountain': 'berg',
    'sea': 'meer',
    'ocean': 'meer',
    'river': 'fluss',
    'rain': 'regen',
    'wind': 'wind',
    'day': 'tag',
    'night': 'nacht',
    'morning': 'morgen',
    'evening': 'abend',
    'week': 'woche',
    'month': 'monat',
    'year': 'jahr',
    'time': 'zeit',
    'clock': 'uhr',
    'watch': 'uhr',
    'phone': 'handy',
    'mobile': 'handy',
    'computer': 'computer',
    'key': 'schlüssel',
    'bag': 'tasche',
    'money': 'geld',
    'work': 'arbeit',
    'job': 'job',
    'music': 'musik',
    'picture': 'bild',
    'word': 'wort',
    'language': 'sprache',
    'head': 'kopf',
    'hand': 'hand',
    'eye': 'auge',
    'heart': 'herz',
    'article': 'artikel',
    'party': 'party',
    'laptop': 'laptop',
    'tablet': 'tablet',
    'smartphone': 'smartphone',
    'internet': 'internet',
    'email': 'email',
    'blog': 'blog',
    'podcast': 'podcast',
    'video': 'video',
    'photo': 'foto',
    'film': 'film',
    'movie': 'film',
    'ticket': 'ticket',
    'hotel': 'hotel',
    'restaurant': 'restaurant',
    'supermarket': 'supermarkt',
    'team': 'team',
    'meeting': 'meeting',
    'project': 'projekt',
    'manager': 'manager',
    'boss': 'boss',
    'fan': 'fan',
    'hobby': 'hobby',
    'sport': 'sport',
    'training': 'training',
    'match': 'match',
    'game': 'game',
    'app': 'app',
    'link': 'link',
    'chat': 'chat',
    'post': 'post',
    'account': 'account',
    'password': 'passwort',
    'router': 'router',
    'server': 'server',
    'cloud': 'cloud',
    'code': 'code',
    'bug': 'bug',
    'update': 'update',
    'download': 'download',
    'upload': 'upload',
    'shop': 'shop',
    'trend': 'trend',
    'style': 'style',
    'look': 'look',
    'stress': 'stress',
    'park': 'park',
    'taxi': 'taxi',
    'baby': 'baby',
    'sandwich': 'sandwich',
    'burger': 'burger',
    'snack': 'snack',
    'drink': 'drink',
    'cocktail': 'cocktail',
    'festival': 'festival',
    'concert': 'konzert',
  };
}
