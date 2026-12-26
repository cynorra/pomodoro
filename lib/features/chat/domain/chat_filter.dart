// Pure rules for the cafe chat: what may be sent and shown. No Flutter or
// Firebase here, so everything can be unit-tested directly.

/// Longest message, also enforced by the security rules.
const chatMaxLength = 200;

/// Shortest wait between two messages of one account; the security rules
/// enforce the same value.
const chatCooldown = Duration(seconds: 8);

enum ChatIssue { empty, tooLong, link, contact, profanity }

/// Words blocked only when they are the whole word, because they also occur
/// inside harmless ones.
const _exactWords = {
  // Turkish swearing and abbreviations
  'amk', 'amq', 'aq', 'amını', 'amina', 'oç', 'piç', 'sik', 'göt', 'mk',
  'yarak', 'ibne', 'puşt', 'döl', 'sg', 'skm', 'sktr',
  // Turkish slang and insults
  'lan', 'ulan', 'salak', 'aptal', 'ahmak', 'mal', 'hıyar', 'öküz', 'eşek',
  // English
  'ass', 'fuk', 'fck', 'wtf', 'stfu', 'kys', 'dick', 'cock', 'pussy', 'hoe',
  'fag', 'slut',
};

/// Words blocked together with any ending ("orospular", "fucking").
const _stems = [
  'orospu', 'orusbu', 'siktir', 'sikeyim', 'sikeri', 'sikim', 'sikik', 'sikiş',
  'sokayım', 'yarrak', 'amcık', 'amcik', 'amınak', 'aminak', 'amınako',
  'aminako', 'götver', 'gotver', 'pezevenk', 'kahpe', 'gavat', 'kaltak',
  'şerefsiz', 'serefsiz', 'yavşak', 'yavsak', 'gerizekal', 'dangalak',
  'fuck', 'shit', 'bitch', 'asshole', 'cunt', 'dickhead', 'nigger', 'nigga',
  'faggot', 'motherfuck', 'whore', 'bastard', 'retard',
];

const _leet = {
  '0': 'o',
  '1': 'i',
  '3': 'e',
  '4': 'a',
  '5': 's',
  '7': 't',
  '@': 'a',
  r'$': 's',
};

const _letters = 'a-zçğıöşüâîû';
final _notLetter = RegExp('[^$_letters]+');
final _link = RegExp(
  r'(https?://|www\.|\b[a-z0-9-]+\.(com|net|org|io|me|co|tr|gg|ly|app|xyz)\b)',
);
final _email = RegExp(r'[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}');
final _phone = RegExp(r'(\d[\s().-]*){9,}');
final _handle = RegExp(r'(^|\s)@[a-z0-9._]{3,}');

String _lower(String text) =>
    text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

/// Lower case that keeps English words matchable: "FUCK" must not become
/// "fuck" with a dotless i.
Iterable<String> _lowerForms(String text) =>
    {_lower(text), text.replaceAll('İ', 'i').toLowerCase()};

/// Turns "s1kt1r" into "siktir". Digits are only rewritten inside words that
/// also contain letters, so plain numbers stay numbers.
String _unleet(String text) => text.split(RegExp(r'\s+')).map((word) {
      if (!RegExp('[$_letters]').hasMatch(word)) return word;
      return word.split('').map((c) => _leet[c] ?? c).join();
    }).join(' ');

/// The word as typed, and with repeated letters squeezed to two and to one
/// ("siktiiir" -> "siktir").
Set<String> _variants(String word) {
  String squeeze(String to) => word.replaceAllMapped(
        RegExp(r'(.)\1{2,}'),
        (m) => to == 'one' ? m[1]! : '${m[1]}${m[1]}',
      );
  return {
    word,
    squeeze('one'),
    squeeze('two'),
  };
}

bool _isBadWord(String word) => _variants(word).any(
      (w) => _exactWords.contains(w) || _stems.any(w.startsWith),
    );

/// Words of [text], with spelled-out runs ("a m k", "s.i.k") joined back.
List<String> _words(String text) {
  final words = <String>[];
  final spelled = StringBuffer();
  void flush() {
    if (spelled.isNotEmpty) words.add(spelled.toString());
    spelled.clear();
  }

  for (final part in text.split(_notLetter)) {
    if (part.isEmpty) continue;
    if (part.length == 1) {
      spelled.write(part);
    } else {
      flush();
      words.add(part);
    }
  }
  flush();
  return words;
}

bool containsProfanity(String text) {
  for (final form in _lowerForms(text)) {
    final words = _words(_unleet(form));
    if (words.any(_isBadWord)) return true;
    // "amina koyayim", "got veren": two words that are one swear word.
    for (var i = 0; i + 1 < words.length; i++) {
      final joined = words[i] + words[i + 1];
      if (_stems.any(joined.startsWith)) return true;
    }
  }
  return false;
}

/// Why [text] may not be sent or shown, or null when it is fine.
ChatIssue? chatIssue(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return ChatIssue.empty;
  if (trimmed.runes.length > chatMaxLength) return ChatIssue.tooLong;
  final lower = trimmed.toLowerCase();
  if (_email.hasMatch(lower) || _phone.hasMatch(lower)) {
    return ChatIssue.contact;
  }
  if (_link.hasMatch(lower)) return ChatIssue.link;
  if (_handle.hasMatch(lower)) return ChatIssue.contact;
  if (containsProfanity(trimmed)) return ChatIssue.profanity;
  return null;
}
