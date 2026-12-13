# App Store texts for the iOS app (limits: name 30, subtitle 30, keywords 100, promo 170).
_EN = """Study Cafe is a Pomodoro focus timer and study timer with a cozy late-night cafe theme. Focus for 25 minutes, take a short break, and earn points that you can spend in your own virtual cafe.

HOW IT WORKS
A focus session lasts 25 minutes and a short break 5 minutes. After every 4 focus sessions you get a 15-minute long break. The timer moves between them for you.

WHAT YOU GET
- Focus, short break and long break sessions
- Points for every finished session, spent on treats in your virtual cafe
- Daily streaks and achievements that reward consistent studying
- Calming ambient sounds: rain, fireplace and brown noise
- Statistics for the week, the month and all time
- Optional leaderboard and study rooms: sign in with Apple, Google or email
- A reminder when your session ends, even if the app is in the background
- Share your progress as a card with friends
- English and Turkish

No account is needed for the timer, the cafe, streaks, sounds or statistics. An account is only used for the social features, and you can delete it inside the app (Profile > Delete Account).

Study Cafe is free and supported by ads."""
_TR = """Study Cafe, sıcak bir gece kafesi temalı pomodoro odak sayacı ve ders çalışma zamanlayıcısıdır. 25 dakika odaklan, kısa bir mola ver ve kazandığın puanları kendi sanal kafende harca.

NASIL ÇALIŞIR
Bir odaklanma seansı 25 dakika, kısa mola 5 dakika sürer. Her 4 odaklanma seansından sonra 15 dakikalık uzun mola gelir. Sayaç seanslar arasında senin yerine geçiş yapar.

NELER VAR
- Odaklanma, kısa mola ve uzun mola seansları
- Biten her seans için puan; puanlarla sanal kafende ikramlar al
- Düzenli çalışmayı ödüllendiren günlük seriler ve başarımlar
- Sakinleştiren ortam sesleri: yağmur, şömine ve kahverengi gürültü
- Haftalık, aylık ve tüm zamanların istatistikleri
- İsteğe bağlı liderlik tablosu ve çalışma odaları: Apple, Google veya e-posta ile giriş
- Uygulama arka plandayken bile seans sonu hatırlatıcısı
- İlerlemeni kart olarak arkadaşlarınla paylaş
- Türkçe ve İngilizce

Sayaç, kafe, seriler, sesler ve istatistikler için hesap gerekmez. Hesap yalnızca sosyal özellikler içindir ve uygulama içinden silebilirsin (Profil > Hesabı Sil).

Study Cafe ücretsizdir ve reklamlarla desteklenir."""
LISTING = {
    "en-US": {
        "name": "Study Cafe: Pomodoro Timer",
        "subtitle": "Focus timer & study streaks",
        "keywords": "study,focus,pomodoro,timer,streak,concentration,productivity,exam,homework,deep work,ambient,rain",
        "promo": "A cozy Pomodoro timer: focus, take breaks, keep your streak and grow your cafe.",
        "description": _EN,
        "privacy": "https://cynorra.github.io/studycafe/privacy.html",
        "support": "https://cynorra.github.io/studycafe/",
    },
    "tr": {
        "name": "Study Cafe: Pomodoro Sayacı",
        "subtitle": "Odaklan, çalış, puan kazan",
        "keywords": "ders,çalışma,odaklanma,pomodoro,sayaç,zamanlayıcı,sınav,yks,kpss,verimlilik,yağmur sesi",
        "promo": "Sıcak bir pomodoro sayacı: odaklan, mola ver, serini koru ve kafeni büyüt.",
        "description": _TR,
        "privacy": "https://cynorra.github.io/studycafe/privacy-tr.html",
        "support": "https://cynorra.github.io/studycafe/",
    },
}
for _l, _x in LISTING.items():
    for _k, _n in (("name", 30), ("subtitle", 30), ("keywords", 100), ("promo", 170), ("description", 4000)):
        assert len(_x[_k]) <= _n, (_l, _k, len(_x[_k]))
