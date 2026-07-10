import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Poker Chip Tracker'**
  String get appTitle;

  /// No description provided for @setupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Masayı Kur'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncuları, başlangıç çipini ve blind yapısını ayarla'**
  String get setupSubtitle;

  /// No description provided for @playersHeader.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncular ({count}/{max})'**
  String playersHeader(int count, int max);

  /// No description provided for @addPlayer.
  ///
  /// In tr, this message translates to:
  /// **'+ Ekle'**
  String get addPlayer;

  /// No description provided for @playerNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu adı'**
  String get playerNameHint;

  /// No description provided for @defaultPlayerName.
  ///
  /// In tr, this message translates to:
  /// **'Oyuncu {n}'**
  String defaultPlayerName(int n);

  /// No description provided for @startingStack.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç Çipi'**
  String get startingStack;

  /// No description provided for @chipsPerPlayer.
  ///
  /// In tr, this message translates to:
  /// **'chip / oyuncu'**
  String get chipsPerPlayer;

  /// No description provided for @blindStructure.
  ///
  /// In tr, this message translates to:
  /// **'Blind Yapısı'**
  String get blindStructure;

  /// No description provided for @addLevel.
  ///
  /// In tr, this message translates to:
  /// **'+ Seviye'**
  String get addLevel;

  /// No description provided for @colSb.
  ///
  /// In tr, this message translates to:
  /// **'SB'**
  String get colSb;

  /// No description provided for @colBb.
  ///
  /// In tr, this message translates to:
  /// **'BB'**
  String get colBb;

  /// No description provided for @colAnte.
  ///
  /// In tr, this message translates to:
  /// **'ANTE'**
  String get colAnte;

  /// No description provided for @colMinutes.
  ///
  /// In tr, this message translates to:
  /// **'DK'**
  String get colMinutes;

  /// No description provided for @seating.
  ///
  /// In tr, this message translates to:
  /// **'Masa Yerleşimi'**
  String get seating;

  /// No description provided for @seatingHint.
  ///
  /// In tr, this message translates to:
  /// **'İki koltuğa dokunarak yerlerini değiştir'**
  String get seatingHint;

  /// No description provided for @startGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyunu Başlat'**
  String get startGame;

  /// No description provided for @levelLabel.
  ///
  /// In tr, this message translates to:
  /// **'SEVİYE {n}'**
  String levelLabel(int n);

  /// No description provided for @potLabel.
  ///
  /// In tr, this message translates to:
  /// **'POT'**
  String get potLabel;

  /// No description provided for @phasePreflop.
  ///
  /// In tr, this message translates to:
  /// **'Preflop'**
  String get phasePreflop;

  /// No description provided for @phaseFlop.
  ///
  /// In tr, this message translates to:
  /// **'Flop'**
  String get phaseFlop;

  /// No description provided for @phaseTurn.
  ///
  /// In tr, this message translates to:
  /// **'Turn'**
  String get phaseTurn;

  /// No description provided for @phaseRiver.
  ///
  /// In tr, this message translates to:
  /// **'River'**
  String get phaseRiver;

  /// No description provided for @turnOf.
  ///
  /// In tr, this message translates to:
  /// **'Sıra:'**
  String get turnOf;

  /// No description provided for @toCall.
  ///
  /// In tr, this message translates to:
  /// **' · Ödemek için {amount}'**
  String toCall(String amount);

  /// No description provided for @fold.
  ///
  /// In tr, this message translates to:
  /// **'Fold'**
  String get fold;

  /// No description provided for @check.
  ///
  /// In tr, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @call.
  ///
  /// In tr, this message translates to:
  /// **'Call {amount}'**
  String call(String amount);

  /// No description provided for @raise.
  ///
  /// In tr, this message translates to:
  /// **'Raise'**
  String get raise;

  /// No description provided for @allIn.
  ///
  /// In tr, this message translates to:
  /// **'All-in'**
  String get allIn;

  /// No description provided for @goToShowdown.
  ///
  /// In tr, this message translates to:
  /// **'Showdown\'a Geç'**
  String get goToShowdown;

  /// No description provided for @raiseAmountTitle.
  ///
  /// In tr, this message translates to:
  /// **'RAISE TUTARI'**
  String get raiseAmountTitle;

  /// No description provided for @manualEntry.
  ///
  /// In tr, this message translates to:
  /// **'Manuel:'**
  String get manualEntry;

  /// No description provided for @confirmAction.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get confirmAction;

  /// No description provided for @quickMin.
  ///
  /// In tr, this message translates to:
  /// **'Min'**
  String get quickMin;

  /// No description provided for @quickPot.
  ///
  /// In tr, this message translates to:
  /// **'Pot'**
  String get quickPot;

  /// No description provided for @actionFold.
  ///
  /// In tr, this message translates to:
  /// **'Fold'**
  String get actionFold;

  /// No description provided for @actionCheck.
  ///
  /// In tr, this message translates to:
  /// **'Check'**
  String get actionCheck;

  /// No description provided for @actionCall.
  ///
  /// In tr, this message translates to:
  /// **'Call'**
  String get actionCall;

  /// No description provided for @actionRaise.
  ///
  /// In tr, this message translates to:
  /// **'Raise'**
  String get actionRaise;

  /// No description provided for @actionAllIn.
  ///
  /// In tr, this message translates to:
  /// **'All-in'**
  String get actionAllIn;

  /// No description provided for @showdownTitle.
  ///
  /// In tr, this message translates to:
  /// **'Showdown'**
  String get showdownTitle;

  /// No description provided for @showdownSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Her pot için kazananı seç'**
  String get showdownSubtitle;

  /// No description provided for @mainPot.
  ///
  /// In tr, this message translates to:
  /// **'Ana Pot'**
  String get mainPot;

  /// No description provided for @sidePot.
  ///
  /// In tr, this message translates to:
  /// **'Side Pot {n}'**
  String sidePot(int n);

  /// No description provided for @confirmWinner.
  ///
  /// In tr, this message translates to:
  /// **'Kazananı Onayla'**
  String get confirmWinner;

  /// No description provided for @distributed.
  ///
  /// In tr, this message translates to:
  /// **'Dağıtıldı ✓'**
  String get distributed;

  /// No description provided for @nextHand.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki El'**
  String get nextHand;

  /// No description provided for @endGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyunu Bitir'**
  String get endGame;

  /// No description provided for @summaryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyun Özeti'**
  String get summaryTitle;

  /// No description provided for @handsPlayed.
  ///
  /// In tr, this message translates to:
  /// **'EL SAYISI'**
  String get handsPlayed;

  /// No description provided for @biggestPot.
  ///
  /// In tr, this message translates to:
  /// **'EN BÜYÜK POT'**
  String get biggestPot;

  /// No description provided for @finishOrder.
  ///
  /// In tr, this message translates to:
  /// **'BİTİŞ SIRALAMASI'**
  String get finishOrder;

  /// No description provided for @newGame.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Oyun'**
  String get newGame;

  /// No description provided for @resumeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Devam eden oyun'**
  String get resumeTitle;

  /// No description provided for @resumeBody.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilmiş bir oyun bulundu. Devam etmek ister misin?'**
  String get resumeBody;

  /// No description provided for @resume.
  ///
  /// In tr, this message translates to:
  /// **'Devam Et'**
  String get resume;

  /// No description provided for @discard.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Başla'**
  String get discard;

  /// No description provided for @endGameConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyunu bitir?'**
  String get endGameConfirmTitle;

  /// No description provided for @endGameConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Oyun özet ekranına gidecek. Emin misin?'**
  String get endGameConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
