# App Store Metadata — Poker Chip Tracker

Bundle ID: `com.dogualagoz.pokerchiptracker`
Version: 1.0.0 (build 1)
Primary category: **Utilities** · Secondary: **Games / Card**
Age rating: **17+** — "Simulated Gambling: Frequent/Intense" (App Store requires this
whenever poker chips/blinds are shown, even though the app tracks physical chips and
involves **no real money, no in-app purchases, no wagering, no card dealing**).

Supported languages: Turkish (primary), English.
Data collection: **None.** Everything is stored locally on device (UserDefaults). No
accounts, no network, no analytics, no tracking → "Data Not Collected" in the privacy
questionnaire.

---

## Türkçe (tr)

**Ad:** Poker Chip Tracker
**Alt başlık:** Ev pokerinde çip ve pot takibi
**Anahtar kelimeler:** poker,çip,chip,pot,blind,turnuva,ev pokeri,texas holdem,sayaç,jeton

**Açıklama:**
Arkadaşlarınızla oynadığınız canlı poker gecelerinde çipleri, potu ve blind
seviyelerini zahmetsizce takip edin. Poker Chip Tracker kart dağıtmaz — fiziksel
masanızın dijital sayacıdır.

• 2–6 oyuncu, özelleştirilebilir başlangıç çipi
• Otomatik blind/ante yapısı ve duraklatılabilir seviye sayacı
• Fold, check, call, raise ve all-in ile tur tur bahis takibi
• Otomatik yan pot (side pot) hesabı ve showdown'da kazanan seçimi
• Eleme, dealer rotasyonu ve el geçişleri otomatik
• Oyun sonu özeti: el sayısı, en büyük pot, bitiş sıralaması
• Uygulama kapansa bile oyun kaldığı yerden devam eder
• Tamamen çevrimdışı, hesap yok, reklam yok, gerçek para yok

---

## English (en)

**Name:** Poker Chip Tracker
**Subtitle:** Chip & pot tracking for home poker
**Keywords:** poker,chip,chips,pot,blinds,tournament,home game,texas holdem,counter,tracker

**Description:**
Keep track of chips, the pot and blind levels during live poker nights with friends.
Poker Chip Tracker deals no cards — it's the digital scorekeeper for your physical
table.

• 2–6 players with a customizable starting stack
• Automatic blind/ante structure with a pausable level timer
• Street-by-street betting: fold, check, call, raise and all-in
• Automatic side-pot calculation and winner selection at showdown
• Eliminations, dealer rotation and hand transitions handled for you
• End-of-game summary: hands played, biggest pot, final standings
• Resumes an in-progress game even after the app is closed
• Fully offline — no account, no ads, no real money

---

## Screenshots to capture (user task)

Capture on a 6.7" iPhone (e.g. 15/16 Pro Max) and a 6.5" device — App Store requires
both sizes. Suggested five shots, in both languages:

1. **Setup** — 4–5 players filled in, a blind structure, table seating visible.
2. **Game table** — mid-hand with pot showing, one player's turn glowing, action buttons.
3. **Raise sheet** — the raise bottom sheet open with slider + quick options.
4. **Showdown** — a hand with a side pot and winner candidates selected.
5. **Summary** — final standings with the gold #1 rank.

## Remaining manual steps (Xcode / App Store Connect)

1. **Signing:** Xcode → Runner target → Signing & Capabilities → select your Team.
2. **Privacy manifest:** `ios/Runner/PrivacyInfo.xcprivacy` is already added to the
   Runner target and its *Copy Bundle Resources* phase. No action needed — just verify
   it appears under Runner in Xcode after opening the project.
3. **App record:** create the app in App Store Connect with the bundle ID above, then
   Product → Archive → Distribute App → App Store Connect → Upload.
4. Fill the privacy questionnaire as "Data Not Collected"; set age rating to 17+ with
   Simulated Gambling = Frequent/Intense.
5. Upload screenshots and paste the localized text above.
