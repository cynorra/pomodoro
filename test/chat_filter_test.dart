import 'package:flutter_test/flutter_test.dart';
import 'package:cynora_focus/features/chat/domain/chat_filter.dart';

void main() {
  test('blocks swearing, slang and disguised spellings', () {
    for (final text in [
      'amk',
      'AMK ya',
      'siktir git',
      'SİKTİR',
      's1kt1r',
      'siktiiiir',
      's i k t i r',
      'a.m.k',
      'orospu çocuğu',
      'amina koyayim',
      'lan noldu',
      'salak mısın',
      'gerizekalı',
      'FUCK this',
      'fuuuck',
      'you b1tch',
    ]) {
      expect(chatIssue(text), ChatIssue.profanity, reason: text);
    }
  });

  test('lets ordinary study talk through', () {
    for (final text in [
      'Herkese verimli çalışmalar',
      'sık sık mola veriyorum',
      'Bu akşam 3 pomodoro yaptım',
      'Amasya elması ve ahşap masa',
      'I got an A on my class assignment',
      'Cocktail ve asansör',
      'Sınav 12.06.2027 tarihinde',
      'Malzeme dersi zor',
      'take a picture, it is a classic',
      '1000 puan oldu',
    ]) {
      expect(chatIssue(text), isNull, reason: text);
    }
  });

  test('blocks links and contact details', () {
    expect(chatIssue('bak https://x.y/z'), ChatIssue.link);
    expect(chatIssue('sitem ornek.com'), ChatIssue.link);
    expect(chatIssue('mail: ali@ornek.com'), ChatIssue.contact);
    expect(chatIssue('ara beni 0532 123 45 67'), ChatIssue.contact);
    expect(chatIssue('insta @ali_veli'), ChatIssue.contact);
  });

  test('length limits', () {
    expect(chatIssue('   '), ChatIssue.empty);
    expect(chatIssue('a ' * 101), ChatIssue.tooLong);
  });
}
