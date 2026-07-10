# Poker Chip Tracker

Flutter iOS uygulaması: fiziksel poker oyunları için chip/pot takipçisi (kart dağıtmaz, sadece sayaç). TR + EN lokalizasyonlu, App Store hedefli. Bundle ID: `com.dogualagoz.pokerchiptracker`.

## Mimari
- `lib/logic/game_engine.dart` — **tüm oyun kuralları burada** (pure Dart, Flutter importu yok): blindler, bahis turları, side potlar, eleme. Davranış sorularında önce buraya bak.
- `lib/models/` — Player, BlindLevel, GameSettings (JSON serileştirilebilir).
- `lib/controllers/game_controller.dart` — ChangeNotifier; engine + seviye sayacı + shared_preferences persistence.
- `lib/screens/` — setup, game, showdown, summary. Ekranlar sadece UI; kural mantığı ekranlara yazılmaz.
- `lib/widgets/` — poker_table, seat_pod, raise_sheet.
- `lib/theme.dart` — renkler/fontlar (koyu yeşil çuha + altın; Playfair Display + Inter, assets/fonts'ta bundle'lı).
- `lib/l10n/*.arb` — tüm UI metinleri (kaynak dil: tr). Koda hardcoded metin ekleme.

## Komutlar
- `flutter analyze` / `flutter test` — her değişiklikten sonra.
- `flutter gen-l10n` — ARB değişince.
- `flutter build ios --release --no-codesign` — release doğrulama.

## Notlar
- Token tasarrufu: bu repo için özel subagent/skill kurulmadı (bilinçli karar) — built-in araçlar yeterli.
- Signing/upload kullanıcı tarafında yapılır (Xcode, Team: kullanıcının Apple hesabı).
- Store metinleri: `store/metadata.md`.
