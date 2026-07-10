// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Poker Chip Tracker';

  @override
  String get setupTitle => 'Masayı Kur';

  @override
  String get setupSubtitle =>
      'Oyuncuları, başlangıç çipini ve blind yapısını ayarla';

  @override
  String playersHeader(int count, int max) {
    return 'Oyuncular ($count/$max)';
  }

  @override
  String get addPlayer => '+ Ekle';

  @override
  String get playerNameHint => 'Oyuncu adı';

  @override
  String defaultPlayerName(int n) {
    return 'Oyuncu $n';
  }

  @override
  String get startingStack => 'Başlangıç Çipi';

  @override
  String get chipsPerPlayer => 'chip / oyuncu';

  @override
  String get blindStructure => 'Blind Yapısı';

  @override
  String get addLevel => '+ Seviye';

  @override
  String get colSb => 'SB';

  @override
  String get colBb => 'BB';

  @override
  String get colAnte => 'ANTE';

  @override
  String get colMinutes => 'DK';

  @override
  String get seating => 'Masa Yerleşimi';

  @override
  String get seatingHint => 'İki koltuğa dokunarak yerlerini değiştir';

  @override
  String get startGame => 'Oyunu Başlat';

  @override
  String levelLabel(int n) {
    return 'SEVİYE $n';
  }

  @override
  String get potLabel => 'POT';

  @override
  String get phasePreflop => 'Preflop';

  @override
  String get phaseFlop => 'Flop';

  @override
  String get phaseTurn => 'Turn';

  @override
  String get phaseRiver => 'River';

  @override
  String get turnOf => 'Sıra:';

  @override
  String toCall(String amount) {
    return ' · Ödemek için $amount';
  }

  @override
  String get fold => 'Fold';

  @override
  String get check => 'Check';

  @override
  String call(String amount) {
    return 'Call $amount';
  }

  @override
  String get raise => 'Raise';

  @override
  String get allIn => 'All-in';

  @override
  String get goToShowdown => 'Showdown\'a Geç';

  @override
  String get raiseAmountTitle => 'RAISE TUTARI';

  @override
  String get manualEntry => 'Manuel:';

  @override
  String get confirmAction => 'Onayla';

  @override
  String get quickMin => 'Min';

  @override
  String get quickPot => 'Pot';

  @override
  String get actionFold => 'Fold';

  @override
  String get actionCheck => 'Check';

  @override
  String get actionCall => 'Call';

  @override
  String get actionRaise => 'Raise';

  @override
  String get actionAllIn => 'All-in';

  @override
  String get showdownTitle => 'Showdown';

  @override
  String get showdownSubtitle => 'Her pot için kazananı seç';

  @override
  String get mainPot => 'Ana Pot';

  @override
  String sidePot(int n) {
    return 'Side Pot $n';
  }

  @override
  String get confirmWinner => 'Kazananı Onayla';

  @override
  String get distributed => 'Dağıtıldı ✓';

  @override
  String get nextHand => 'Sonraki El';

  @override
  String get endGame => 'Oyunu Bitir';

  @override
  String get summaryTitle => 'Oyun Özeti';

  @override
  String get handsPlayed => 'EL SAYISI';

  @override
  String get biggestPot => 'EN BÜYÜK POT';

  @override
  String get finishOrder => 'BİTİŞ SIRALAMASI';

  @override
  String get newGame => 'Yeni Oyun';

  @override
  String get resumeTitle => 'Devam eden oyun';

  @override
  String get resumeBody =>
      'Kaydedilmiş bir oyun bulundu. Devam etmek ister misin?';

  @override
  String get resume => 'Devam Et';

  @override
  String get discard => 'Yeni Başla';

  @override
  String get endGameConfirmTitle => 'Oyunu bitir?';

  @override
  String get endGameConfirmBody => 'Oyun özet ekranına gidecek. Emin misin?';

  @override
  String get cancel => 'Vazgeç';
}
