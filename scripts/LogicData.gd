extends Node

## ZekaKöprü 3D — LogicLike Tarzı Mantık & Zeka Akademisi (1–12. Sınıf, 12 Dünya, 60 Bölüm)
## Sayı Dizileri, Emoji Teraziler, 2×2 & 3×3 Görsel/Sayısal Matrisler, Şifreler, Analojiler ve Çıkarım Bilmeceleri

var LOGIC_WORLDS: Array[Dictionary] = []

const WORLD_META: Array[Dictionary] = [
	{"id": "l_orman", "grade": 1, "tier": "ilkokul", "name": "Mantık Ormanı", "subtitle": "1. Sınıf • İlk Bulmacalar", "badge": "Dizi & Matris", "icon": "🌲",
		"levels": [
			{"id": 301, "title": "Sayı Adımları", "kinds": ["seq_easy", "seq_easy", "scale_easy"]},
			{"id": 302, "title": "Mini Matris", "kinds": ["matrix_2x2", "matrix_2x2", "seq_easy"]},
			{"id": 303, "title": "Meyve Terazisi", "kinds": ["scale_easy", "scale_easy", "matrix_2x2"]},
			{"id": 304, "title": "İlk Bilmeceler", "kinds": ["riddle_ilkokul", "seq_easy", "riddle_ilkokul"]},
			{"id": 305, "title": "Orman Zekası", "kinds": ["seq_easy", "matrix_2x2", "scale_easy", "riddle_ilkokul"]}
		]},
	{"id": "l_nehir", "grade": 2, "tier": "ilkokul", "name": "Örüntü Nehri", "subtitle": "2. Sınıf • Şifre & İlişki", "badge": "Şifre & Analoji", "icon": "🌊",
		"levels": [
			{"id": 306, "title": "Hızlı Diziler", "kinds": ["seq_easy", "code_easy", "seq_easy"]},
			{"id": 307, "title": "İlk Şifreler", "kinds": ["code_easy", "code_easy", "scale_easy"]},
			{"id": 308, "title": "Bağlantı Köprüsü", "kinds": ["analogy_easy", "analogy_easy", "matrix_2x2"]},
			{"id": 309, "title": "Nehir Bulmacaları", "kinds": ["scale_easy", "code_easy", "riddle_ilkokul"]},
			{"id": 310, "title": "Nehir Ustası", "kinds": ["seq_easy", "code_easy", "analogy_easy", "scale_easy"]}
		]},
	{"id": "l_kumsal", "grade": 3, "tier": "ilkokul", "name": "Terazi Kumsalı", "subtitle": "3. Sınıf • 3×3 & Terazi", "badge": "3×3 & Terazi", "icon": "🏝️",
		"levels": [
			{"id": 311, "title": "İki Meyve Dengesi", "kinds": ["scale_mid", "scale_mid", "seq_mid"]},
			{"id": 312, "title": "Renk Matrisi 3×3", "kinds": ["matrix_3x3_latin", "matrix_3x3_latin", "scale_mid"]},
			{"id": 313, "title": "Kural Avcısı", "kinds": ["seq_mid", "seq_mid", "matrix_3x3_latin"]},
			{"id": 314, "title": "Kumsal Bilmecesi", "kinds": ["riddle_ilkokul", "scale_mid", "riddle_ilkokul"]},
			{"id": 315, "title": "Kumsal Şampiyonu", "kinds": ["scale_mid", "matrix_3x3_latin", "seq_mid", "riddle_ilkokul"]}
		]},
	{"id": "l_vadi", "grade": 4, "tier": "ilkokul", "name": "Şifre Vadisi", "subtitle": "4. Sınıf • Kod & Analoji", "badge": "Kripto", "icon": "🌷",
		"levels": [
			{"id": 316, "title": "Dönüşlü Matris", "kinds": ["matrix_3x3_shift", "matrix_3x3_shift", "code_easy"]},
			{"id": 317, "title": "Gizli Semboller", "kinds": ["code_easy", "scale_mid", "code_easy"]},
			{"id": 318, "title": "Akıllı İlişkiler", "kinds": ["analogy_easy", "matrix_3x3_shift", "analogy_easy"]},
			{"id": 319, "title": "Vadi Çıkarımı", "kinds": ["seq_mid", "code_easy", "riddle_ilkokul"]},
			{"id": 320, "title": "Vadi Ustası", "kinds": ["matrix_3x3_shift", "scale_mid", "code_easy", "analogy_easy"]}
		]},
	{"id": "l_bulut", "grade": 5, "tier": "ortaokul", "name": "Dizi Bulutu", "subtitle": "5. Sınıf • Kare & Fibonacci", "badge": "Diziler", "icon": "☁️",
		"levels": [
			{"id": 321, "title": "Gizli Diziler", "kinds": ["seq_fib_sq", "seq_fib_sq", "scale_mid"]},
			{"id": 322, "title": "Bulut Matrisi", "kinds": ["matrix_3x3_latin", "matrix_3x3_shift", "seq_fib_sq"]},
			{"id": 323, "title": "Mantık Bilmecesi", "kinds": ["riddle_ortaokul", "riddle_ortaokul", "scale_mid"]},
			{"id": 324, "title": "Denge & Kural", "kinds": ["scale_mid", "seq_fib_sq", "riddle_ortaokul"]},
			{"id": 325, "title": "Bulut Ustası", "kinds": ["seq_fib_sq", "matrix_3x3_latin", "scale_mid", "riddle_ortaokul"]}
		]},
	{"id": "l_col", "grade": 6, "tier": "ortaokul", "name": "Akıl Çölü", "subtitle": "6. Sınıf • Sayı Matrisi", "badge": "Matris & Kod", "icon": "🏜️",
		"levels": [
			{"id": 326, "title": "Sayı Matrisi", "kinds": ["matrix_num_sum", "matrix_num_sum", "code_mid"]},
			{"id": 327, "title": "Çift Kural Kodu", "kinds": ["code_mid", "code_mid", "scale_hard"]},
			{"id": 328, "title": "Üçlü Terazi", "kinds": ["scale_hard", "scale_hard", "matrix_num_sum"]},
			{"id": 329, "title": "Çöl Çıkarımı", "kinds": ["riddle_ortaokul", "code_mid", "riddle_ortaokul"]},
			{"id": 330, "title": "Vaha Dehası", "kinds": ["matrix_num_sum", "code_mid", "scale_hard", "riddle_ortaokul"]}
		]},
	{"id": "l_buzul", "grade": 7, "tier": "ortaokul", "name": "Çıkarım Buzulu", "subtitle": "7. Sınıf • İki Adımlı Dizi", "badge": "Çıkarım", "icon": "❄️",
		"levels": [
			{"id": 331, "title": "İki Adımlı Kural", "kinds": ["seq_step2", "seq_step2", "scale_hard"]},
			{"id": 332, "title": "Çarpım Matrisi", "kinds": ["matrix_num_mul", "matrix_num_mul", "seq_step2"]},
			{"id": 333, "title": "Kavram Analojisi", "kinds": ["analogy_mid", "analogy_mid", "scale_hard"]},
			{"id": 334, "title": "Buzul Sınavı", "kinds": ["seq_step2", "matrix_num_mul", "analogy_mid"]},
			{"id": 335, "title": "Kutup Ustası", "kinds": ["seq_step2", "scale_hard", "matrix_num_mul", "analogy_mid"]}
		]},
	{"id": "l_volkan", "grade": 8, "tier": "ortaokul", "name": "LGS Mantık Dağı", "subtitle": "8. Sınıf • LGS Sözel/Sayısal", "badge": "LGS", "icon": "🌋",
		"levels": [
			{"id": 336, "title": "LGS Çıkarım", "kinds": ["riddle_ortaokul", "riddle_ortaokul", "scale_hard"]},
			{"id": 337, "title": "Zorlu Matris", "kinds": ["matrix_num_mul", "scale_hard", "matrix_num_mul"]},
			{"id": 338, "title": "Hızlı Kurallar", "kinds": ["seq_step2", "code_mid", "riddle_ortaokul"]},
			{"id": 339, "title": "LGS Provası", "kinds": ["riddle_ortaokul", "scale_hard", "matrix_num_mul", "seq_step2"]},
			{"id": 340, "title": "Volkan Finali", "kinds": ["scale_hard", "matrix_num_mul", "seq_step2", "riddle_ortaokul"]}
		]},
	{"id": "l_kristal", "grade": 9, "tier": "lise", "name": "Matris Kanyonu", "subtitle": "9. Sınıf • Fonksiyon Şifre", "badge": "f(x) & Matris", "icon": "💎",
		"levels": [
			{"id": 341, "title": "İşlem Şifresi", "kinds": ["code_func", "code_func", "matrix_num_mul"]},
			{"id": 342, "title": "Büyüme Dizileri", "kinds": ["seq_lise", "seq_lise", "code_func"]},
			{"id": 343, "title": "Lise Bilmecesi", "kinds": ["riddle_lise", "riddle_lise", "matrix_num_mul"]},
			{"id": 344, "title": "Kanyon Karması", "kinds": ["matrix_num_mul", "code_func", "seq_lise", "riddle_lise"]},
			{"id": 345, "title": "Elmas Zeka", "kinds": ["code_func", "seq_lise", "matrix_num_mul", "riddle_lise"]}
		]},
	{"id": "l_kale", "grade": 10, "tier": "lise", "name": "Kriptoloji Kalesi", "subtitle": "10. Sınıf • Sistem & Analoji", "badge": "Kriptoloji", "icon": "🏰",
		"levels": [
			{"id": 346, "title": "Üçlü Denklem", "kinds": ["scale_yks", "scale_yks", "code_func"]},
			{"id": 347, "title": "Özel Operatör", "kinds": ["code_func", "seq_lise", "code_func"]},
			{"id": 348, "title": "Üst Analoji", "kinds": ["analogy_lise", "analogy_lise", "scale_yks"]},
			{"id": 349, "title": "Kale Savunması", "kinds": ["code_func", "scale_yks", "seq_lise", "analogy_lise"]},
			{"id": 350, "title": "Kale Tacı", "kinds": ["scale_yks", "code_func", "analogy_lise", "seq_lise"]}
		]},
	{"id": "l_uzay", "grade": 11, "tier": "lise", "name": "Strateji Uzayı", "subtitle": "11. Sınıf • Analitik Mantık", "badge": "Analitik", "icon": "🚀",
		"levels": [
			{"id": 351, "title": "Uzay Paradoksu", "kinds": ["riddle_lise", "riddle_lise", "scale_yks"]},
			{"id": 352, "title": "Galaktik Matris", "kinds": ["matrix_num_mul", "seq_lise", "matrix_num_mul"]},
			{"id": 353, "title": "Yörünge Denklemi", "kinds": ["scale_yks", "code_func", "riddle_lise"]},
			{"id": 354, "title": "Yıldız Karması", "kinds": ["riddle_lise", "scale_yks", "matrix_num_mul", "seq_lise"]},
			{"id": 355, "title": "Galaksi Dehası", "kinds": ["scale_yks", "matrix_num_mul", "riddle_lise", "seq_lise"]}
		]},
	{"id": "l_sampiyon", "grade": 12, "tier": "lise", "name": "Dahi Şatosu (YKS)", "subtitle": "12. Sınıf • ALES & YKS Mantık", "badge": "YKS Dahi", "icon": "👑",
		"levels": [
			{"id": 356, "title": "Dahi Terazisi", "kinds": ["scale_yks", "code_func", "scale_yks"]},
			{"id": 357, "title": "Kripto Finali", "kinds": ["code_func", "seq_lise", "riddle_lise"]},
			{"id": 358, "title": "Matris Zirvesi", "kinds": ["matrix_num_mul", "analogy_lise", "matrix_num_mul"]},
			{"id": 359, "title": "YKS Provası", "kinds": ["scale_yks", "code_func", "riddle_lise", "seq_lise"]},
			{"id": 360, "title": "Büyük Dahi Finali", "kinds": ["scale_yks", "code_func", "riddle_lise", "seq_lise", "matrix_num_mul"]}
		]}
]

const FRUIT_SETS: Array = [
	["🍎", "🍌", "🍇"],
	["🍓", "🍊", "🍐"],
	["🍒", "🍋", "🥝"],
	["⭐", "🌙", "☀️"],
	["🔵", "🟡", "🟢"],
	["💎", "🔶", "🔺"]
]

const SHAPE_SETS: Array = [
	["🔴", "🟦", "🔺"],
	["⭐", "🌙", "☀️"],
	["🍎", "🍌", "🍇"],
	["🟢", "🟡", "🟣"],
	["💎", "❤️", "🍀"]
]

const RIDDLES_ILKOKUL: Array[Dictionary] = [
	{"q": "Ali, Ayşe'den uzundur. Ayşe de Can'dan uzundur. En KISA kimdir?", "rule": "Ali > Ayşe > Can", "opts": ["Can", "Ali", "Ayşe", "Bilinmez"], "ans": 0, "hint": "Sıralamayı küçükten büyüğe yaz!", "exp": "Ali en uzun, ortada Ayşe, en kısa Can'dır."},
	{"q": "Bir çiftlikte 3 tavuk ve 2 kedi var. Toplam kaç ayak vardır?", "rule": "Tavuk = 2 ayak  •  Kedi = 4 ayak", "opts": ["14", "10", "12", "16"], "ans": 0, "hint": "3×2 ve 2×4'ü ayrı hesapla, sonra topla!", "exp": "3×2 = 6 ve 2×4 = 8 → toplam 14 ayak!"},
	{"q": "Elif'in 3 elması var. Mert'in elmaları Elif'inkinden 4 fazla. Mert'in kaç elması var?", "rule": "Elif = 3  •  Mert = Elif + 4", "opts": ["7", "6", "8", "5"], "ans": 0, "hint": "3'ün üstüne 4 ekle!", "exp": "3 + 4 = 7 elma!"},
	{"q": "Sırada Zeynep'in önünde 2 kişi, arkasında 3 kişi var. Sırada kaç kişi var?", "rule": "Önde 2  •  Zeynep  •  Arkada 3", "opts": ["6", "5", "7", "4"], "ans": 0, "hint": "Zeynep'i de saymayı unutma!", "exp": "2 + 1 + 3 = 6 kişi!"},
	{"q": "Bugün Salı ise, 3 gün sonra hangi gün olur?", "rule": "Salı → ? → ? → ?", "opts": ["Cuma", "Perşembe", "Cumartesi", "Çarşamba"], "ans": 0, "hint": "Çarşamba (1), Perşembe (2), ...", "exp": "Salı'dan 3 gün sonrası Cuma'dır!"},
	{"q": "Kırmızı kutu mavi kutudan ağır, mavi kutu sarı kutudan ağır. En AĞIR kutu hangisi?", "rule": "Kırmızı > Mavi > Sarı", "opts": ["Kırmızı", "Mavi", "Sarı", "Eşit"], "ans": 0, "hint": "En başta olan en ağırdır!", "exp": "Kırmızı hepsinden ağırdır!"},
	{"q": "Saat 09:00'dan 2 saat 30 dakika sonra saat kaç olur?", "rule": "09:00 + 2 saat 30 dk", "opts": ["11:30", "11:00", "12:00", "10:30"], "ans": 0, "hint": "Önce 2 saat, sonra 30 dakika ekle!", "exp": "09:00 + 2 saat = 11:00 → 11:30!"},
	{"q": "Bir sepette 5 kırmızı, 4 sarı, 3 yeşil top var. Kaç top vardır?", "rule": "5 + 4 + 3 = ?", "opts": ["12", "11", "13", "10"], "ans": 0, "hint": "5+4 = 9, sonra +3!", "exp": "5 + 4 + 3 = 12 top!"},
	{"q": "Bir köpek 1 dakikada 4 kere havlarsa, 3 dakikada kaç kere havlar?", "rule": "1 dk → 4 hav", "opts": ["12", "9", "7", "16"], "ans": 0, "hint": "4 + 4 + 4 = ?", "exp": "3 × 4 = 12 kere havlar!"},
	{"q": "Mert 1. katta, Ece 4. katta, Deniz 2. katta oturuyor. En YUKARIDA kim var?", "rule": "Mert=1  •  Ece=4  •  Deniz=2", "opts": ["Ece", "Deniz", "Mert", "Hepsi aynı"], "ans": 0, "hint": "En büyük kat sayısını bul!", "exp": "4. kat en yukarısıdır: Ece!"},
	{"q": "Bir üçgenin 3, bir karenin 4 köşesi vardır. 2 üçgen ve 1 karenin toplam kaç köşesi olur?", "rule": "2×3 + 1×4 = ?", "opts": ["10", "9", "11", "8"], "ans": 0, "hint": "6 ile 4'ü topla!", "exp": "2×3 = 6, +4 = 10 köşe!"},
	{"q": "Hangi sayı hem 2'den büyük hem 5'ten küçük ÇİFT sayıdır?", "rule": "2 < ? < 5  ve  çift", "opts": ["4", "3", "2", "6"], "ans": 0, "hint": "3 tek, 4 çift!", "exp": "2 ile 5 arasındaki tek çift sayı 4'tür!"}
]

const RIDDLES_ORTAOKUL: Array[Dictionary] = [
	{"q": "Yarışta 2. olan kişiyi geçersen kaçıncı olursun?", "rule": "Sen, 2. sıradakinin yerine geçtin!", "opts": ["2.", "1.", "3.", "4."], "ans": 0, "hint": "1.'yi geçmedin, 2.'yi geçtin!", "exp": "2. sıradaki kişiyi geçince onun yerini yani 2.'liği alırsın!"},
	{"q": "Bir ailede 2 baba ve 2 oğul balığa gidip toplam 3 balık tuttu. Herkes 1 balık aldı. Bu nasıl olur?", "rule": "Dede → Baba → Oğul", "opts": ["3 kişiydiler", "1 balık kaçtı", "4 kişiydiler", "2 balık bölündü"], "ans": 0, "hint": "Baba aynı zamanda dedenin oğludur!", "exp": "Dede, baba ve oğul toplam 3 kişidir!"},
	{"q": "Karanlık bir odada 10 siyah, 10 beyaz çorap var. Bakmadan aynı renk 1 çift için EN AZ kaç çorap almalısın?", "rule": "En kötü ihtimali düşün!", "opts": ["3", "2", "11", "4"], "ans": 0, "hint": "İlk ikisi farklı renk gelse, 3. kesin eşleşir!", "exp": "1 siyah + 1 beyaz gelirse 3. çorap kesin çift yapar!"},
	{"q": "Bir salyangoz gündüz 3 m tırmanır, gece 2 m kayar. 5 m kuyudan KAÇINCI gün çıkar?", "rule": "Her gün net +1 m, ama 5.'ye ulaşınca kaymaz!", "opts": ["3. gün", "5. gün", "4. gün", "2. gün"], "ans": 0, "hint": "2. gün sonunda 2 m'dedir. 3. gün +3 m!", "exp": "2. gün sonu 2 m; 3. gün 2+3=5 m'ye çıkıp kurtulur!"},
	{"q": "Ayşe'nin yaşı ablasından 4 eksiktir. İkisinin yaşları toplamı 20 ise Ayşe kaç yaşındadır?", "rule": "A + (A+4) = 20", "opts": ["8", "10", "12", "6"], "ans": 0, "hint": "20'den 4 çıkar, ikiye böl!", "exp": "2A = 16 → Ayşe 8, ablası 12 yaşında!"},
	{"q": "Bir terzi 12 metrelik kumaşı her seferinde 3 m kesiyor. KAÇ kesim yapar?", "rule": "12 ÷ 3 = 4 parça", "opts": ["3 kesim", "4 kesim", "5 kesim", "2 kesim"], "ans": 0, "hint": "Son kesim iki parçayı birden ayırır!", "exp": "4 parça elde etmek için 4−1 = 3 kesim yeterlidir!"},
	{"q": "Bir küpte 6 yüz vardır. 2 küp yan yana yapıştırılırsa dışarıda KAÇ yüz görünür?", "rule": "6 + 6 − yapışan yüzler", "opts": ["10", "12", "11", "8"], "ans": 0, "hint": "İki yüz birbirine yapıştığı için gizlenir!", "exp": "6 + 6 − 2 = 10 yüz görünür!"},
	{"q": "Bir kitapçıdaki 3 rafın her birinde önce 8 kitap vardı. Her raftan 2 kitap satılıp 1 kitap eklendi. Kaç kitap kaldı?", "rule": "Raf başı: 8 − 2 + 1", "opts": ["21", "18", "24", "15"], "ans": 0, "hint": "Her rafta 7 kitap kaldı!", "exp": "3 × (8−2+1) = 3 × 7 = 21 kitap!"},
	{"q": "Bir sayının 3 katının 5 eksiği 19'dur. Bu sayı kaçtır?", "rule": "3x − 5 = 19", "opts": ["8", "7", "9", "6"], "ans": 0, "hint": "19 + 5 = 24, sonra ÷3!", "exp": "3x = 24 → x = 8!"},
	{"q": "1'den 10'a kadar tüm doğal sayıların toplamı kaçtır?", "rule": "(1+10) + (2+9) + ...", "opts": ["55", "50", "45", "60"], "ans": 0, "hint": "5 tane 11'lik çift var!", "exp": "10×11 ÷ 2 = 55!"},
	{"q": "Bir saatin akrep ile yelkovanı tam 03:00'te kaç derecelik açı yapar?", "rule": "360° ÷ 12 saat = 30°", "opts": ["90°", "60°", "120°", "45°"], "ans": 0, "hint": "3 saat aralığı vardır!", "exp": "3 × 30° = 90° dik açı!"},
	{"q": "5 işçi bir işi 6 günde yapıyorsa, aynı hızda 10 işçi kaç günde yapar?", "rule": "İşçi × Gün = Sabit (Ters Orantı)", "opts": ["3 gün", "12 gün", "4 gün", "2 gün"], "ans": 0, "hint": "İşçi 2 katına çıkarsa süre yarıya iner!", "exp": "5×6 = 30 → 30 ÷ 10 = 3 gün!"}
]

const RIDDLES_LISE: Array[Dictionary] = [
	{"q": "A, B'den doğrucu değildir. Bu şehirde sadece hep doğrular ve hep yalanlar yaşar. 'İkimiz de yalancıyız' diyen kişi nedir?", "rule": "Çelişki (Reductio ad Absurdum) kullan!", "opts": ["Yalancıdır, diğeri doğrucu", "İkisi de yalancı", "İkisi de doğrucu", "Doğrucudur, diğeri yalancı"], "ans": 0, "hint": "Doğrucu olsaydı 'ikimiz de yalancıyız' diyemezdi!", "exp": "Doğrucu bu cümleyi kuramaz; yani konuşan yalancı, cümle yanlış olduğundan diğeri doğrucudur!"},
	{"q": "Bir bakteri kültürü her dakika 2 katına çıkarak 40 dakikada kabı tamamen doldurur. Kap ne zaman YARISI doluydu?", "rule": "Her 1 dk = ×2", "opts": ["39. dakikada", "20. dakikada", "38. dakikada", "35. dakikada"], "ans": 0, "hint": "40. dk tam doluysa, 1 dk öncesi ne kadardı?", "exp": "Bir dakika sonra 2 katına çıkıp dolduğuna göre 39. dakikada yarısı doluydu!"},
	{"q": "5 kişilik bir odada herkes birbiriyle tam 1 kez tokalaşırsa TOPLAM kaç tokalaşma olur?", "rule": "C(5,2) = n×(n−1) ÷ 2", "opts": ["10", "20", "15", "12"], "ans": 0, "hint": "5×4'ü ikiye böl!", "exp": "5×4 ÷ 2 = 10 tokalaşma!"},
	{"q": "Bir kutuda 4 kırmızı, 5 mavi, 6 yeşil kalem var. Aynı renkten kesinlikle 3 kalem seçmek için EN AZ kaç kalem çekilmeli?", "rule": "Güvercin Yuvası İlkesi", "opts": ["7", "6", "9", "8"], "ans": 0, "hint": "En kötü ihtimalde her renkten 2'şer gelir!", "exp": "2+2+2 = 6; 7. kalem kesinlikle bir rengi 3 yapar!"},
	{"q": "Eğer 4 makine 4 parçayı 4 dakikada üretiyorsa, 100 makine 100 parçayı kaç dakikada üretir?", "rule": "1 makine → 1 parça = 4 dk", "opts": ["4 dk", "100 dk", "25 dk", "1 dk"], "ans": 0, "hint": "Her makine kendi parçasını aynı anda üretir!", "exp": "100 makine aynı anda çalışıp 4 dakikada 100 parça üretir!"},
	{"q": "Toplamları 1,10 TL olan raket ve top var. Raket toptan 1,00 TL daha pahalıysa top kaç kuruştur?", "rule": "T + (T+100) = 110", "opts": ["5 kuruş", "10 kuruş", "15 kuruş", "1 kuruş"], "ans": 0, "hint": "10 kuruş dersen raket 110 kuruş olur (toplam 120)!", "exp": "2T = 10 → Top 5 kuruş, raket 105 kuruştur!"},
	{"q": "3 anahtardan yalnızca 1'i yandaki kapalı odadaki lambayı yakıyor. Odaya sadece 1 kez girip hangisi olduğunu nasıl bulursun?", "rule": "Sadece ışık değil, ISI da bir bilgidir!", "opts": ["1. aç-bekle-kapat, 2. aç-gir", "Rastgele girip dene", "Hepsini aynı anda aç", "İki kez girmek şart"], "ans": 0, "hint": "Ampulün sıcaklığı hangi anahtar olduğunu ele verir!", "exp": "Yanıyorsa 2., sönük ama sıcaksa 1., soğuksa 3. anahtardır!"},
	{"q": "Ardışık 3 tek tam sayının toplamı 57 ise en BÜYÜK sayı kaçtır?", "rule": "(n−2) + n + (n+2) = 57", "opts": ["21", "19", "23", "17"], "ans": 0, "hint": "57 ÷ 3 ortadaki sayıyı verir!", "exp": "Ortanca 19 → 17, 19, 21 (en büyüğü 21)!"},
	{"q": "Bir zarın art arda 2 atışında toplamın 7 gelme olasılığı kaçtır?", "rule": "36 durumdan (1,6),(2,5),(3,4),(4,3),(5,2),(6,1)", "opts": ["1/6", "1/12", "1/9", "1/4"], "ans": 0, "hint": "6 olumlu durum / 36 toplam durum!", "exp": "6 / 36 = 1/6!"},
	{"q": "p ⇒ q önermesi YANLIŞ ise (p, q) doğruluk değerleri sırasıyla nedir?", "rule": "İse bağlacının tek yanlış hali: 1 ⇒ 0", "opts": ["(1, 0)", "(0, 1)", "(0, 0)", "(1, 1)"], "ans": 0, "hint": "Doğru bir öncülden yanlış sonuç çıkmaz!", "exp": "p ⇒ q sadece p=1 ve q=0 iken yanlıştır!"},
	{"q": "Bir sayının karesi kendisinin 5 katına eşitse ve sayı 0 değilse kaçtır?", "rule": "x² = 5x, x ≠ 0", "opts": ["5", "25", "10", "1"], "ans": 0, "hint": "Her iki tarafı x'e böl!", "exp": "x(x − 5) = 0 ve x ≠ 0 → x = 5!"},
	{"q": "Aşağıdakilerden hangisi 1'den büyük ve sadece 1'e ve kendisine bölünen tek ÇİFT sayıdır?", "rule": "Asal + Çift", "opts": ["2", "4", "0", "6"], "ans": 0, "hint": "En küçük asal sayı!", "exp": "2 hem asal hem çift olan tek sayıdır!"}
]

const ANALOGY_EASY: Array[Dictionary] = [
	{"l1": "Güneş", "r1": "Gündüz", "l2": "Ay", "ans": "Gece", "wrong": ["Sabah", "Bulut", "Yağmur"], "icon": "🌙"},
	{"l1": "Kuş", "r1": "Uçmak", "l2": "Balık", "ans": "Yüzmek", "wrong": ["Koşmak", "Zıplamak", "Uyumak"], "icon": "🐟"},
	{"l1": "El", "r1": "Eldiven", "l2": "Ayak", "ans": "Çorap", "wrong": ["Şapka", "Atkı", "Gözlük"], "icon": "🧦"},
	{"l1": "Arı", "r1": "Bal", "l2": "İnek", "ans": "Süt", "wrong": ["Yumurta", "Un", "Su"], "icon": "🥛"},
	{"l1": "Doktor", "r1": "Hastane", "l2": "Öğretmen", "ans": "Okul", "wrong": ["Market", "Park", "Fırın"], "icon": "🏫"},
	{"l1": "Göz", "r1": "Görmek", "l2": "Kulak", "ans": "Duymak", "wrong": ["Tatmak", "Koklamak", "Tutmak"], "icon": "👂"},
	{"l1": "Kış", "r1": "Kar", "l2": "Yaz", "ans": "Güneş", "wrong": ["Buz", "Fırtına", "Atkı"], "icon": "☀️"},
	{"l1": "Fırın", "r1": "Ekmek", "l2": "Ağaç", "ans": "Meyve", "wrong": ["Taş", "Cam", "Plastik"], "icon": "🍎"}
]

const ANALOGY_MID: Array[Dictionary] = [
	{"l1": "Yazar", "r1": "Kitap", "l2": "Ressam", "ans": "Tablo", "wrong": ["Nota", "Heykel", "Sahne"], "icon": "🎨"},
	{"l1": "Termometre", "r1": "Sıcaklık", "l2": "Cetvel", "ans": "Uzunluk", "wrong": ["Ağırlık", "Hız", "Zaman"], "icon": "📏"},
	{"l1": "Başkent", "r1": "Ankara", "l2": "Kıta", "ans": "Asya", "wrong": ["İzmir", "Van", "Marmara"], "icon": "🌍"},
	{"l1": "Kalp", "r1": "Kan", "l2": "Akciğer", "ans": "Oksijen", "wrong": ["Kemik", "Su", "Işık"], "icon": "🫁"},
	{"l1": "Hücre", "r1": "Doku", "l2": "Harf", "ans": "Kelime", "wrong": ["Nokta", "Kalem", "Kağıt"], "icon": "📝"},
	{"l1": "Kaptan", "r1": "Gemi", "l2": "Pilot", "ans": "Uçak", "wrong": ["Tren", "Bisiklet", "Taksi"], "icon": "✈️"},
	{"l1": "Tohum", "r1": "Fidan", "l2": "Yumurta", "ans": "Civciv", "wrong": ["Tüy", "Yuva", "Su"], "icon": "🐥"},
	{"l1": "Müzisyen", "r1": "Beste", "l2": "Mimar", "ans": "Proje", "wrong": ["Şiir", "İlaç", "Yemek"], "icon": "🏛️"}
]

const ANALOGY_LISE: Array[Dictionary] = [
	{"l1": "Hipotez", "r1": "Deney", "l2": "Teorem", "ans": "İspat", "wrong": ["Tahmin", "Anket", "Kopya"], "icon": "📐"},
	{"l1": "Özne", "r1": "Yüklem", "l2": "Neden", "ans": "Sonuç", "wrong": ["Sıfat", "Zaman", "Yer"], "icon": "⚖️"},
	{"l1": "Algoritma", "r1": "Kod", "l2": "Nota", "ans": "Melodi", "wrong": ["Tuval", "Mikrofon", "Kablo"], "icon": "🎼"},
	{"l1": "Fotosentez", "r1": "Kloroplast", "l2": "Solunum", "ans": "Mitokondri", "wrong": ["Ribozom", "Çekirdek", "Koful"], "icon": "🔬"},
	{"l1": "Harita", "r1": "Ölçek", "l2": "Müzik", "ans": "Ritim", "wrong": ["Pusulası", "Kalem", "Teleskop"], "icon": "🗺️"},
	{"l1": "Demokrasi", "r1": "Oy", "l2": "Ekonomi", "ans": "Üretim", "wrong": ["Şiir", "Renk", "Bulut"], "icon": "🗳️"},
	{"l1": "Eğim", "r1": "Türev", "l2": "Alan", "ans": "İntegral", "wrong": ["Limit", "Logaritma", "Vektör"], "icon": "∫"},
	{"l1": "Yörünge", "r1": "Gezegen", "l2": "Yörüngemsi", "ans": "Elektron", "wrong": ["Kuyruklu", "Foton", "Bulutsu"], "icon": "⚛️"}
]


func _ready() -> void:
	_build_worlds()


func _build_worlds() -> void:
	LOGIC_WORLDS.clear()
	for meta in WORLD_META:
		var grade: int = int(meta["grade"])
		var theme_d: Dictionary = LevelData.WORLDS[clampi(grade - 1, 0, LevelData.WORLDS.size() - 1)]["theme"]
		var built_levels: Array[Dictionary] = []
		for lv in meta["levels"]:
			var kinds: Array = lv["kinds"]
			var bridges: Array[Dictionary] = []
			for i in range(kinds.size()):
				var is_bonus: bool = (i == kinds.size() - 1 and kinds.size() >= 3)
				bridges.append({"kind": str(kinds[i]), "bonus": is_bonus})
			built_levels.append({
				"id": int(lv["id"]),
				"title": str(lv["title"]),
				"grade": grade,
				"bridges": bridges
			})
		LOGIC_WORLDS.append({
			"id": str(meta["id"]),
			"grade": grade,
			"tier": str(meta["tier"]),
			"name": str(meta["name"]),
			"subtitle": str(meta["subtitle"]),
			"badge": str(meta["badge"]),
			"icon": str(meta["icon"]),
			"theme": theme_d,
			"levels": built_levels
		})


func get_worlds_for_tier(tier_id: String) -> Array[Dictionary]:
	if LOGIC_WORLDS.is_empty():
		_build_worlds()
	var res: Array[Dictionary] = []
	for w in LOGIC_WORLDS:
		if str(w.get("tier", "ilkokul")) == tier_id:
			res.append(w)
	return res


func get_level_by_id(level_id: int) -> Dictionary:
	if LOGIC_WORLDS.is_empty():
		_build_worlds()
	for world in LOGIC_WORLDS:
		for level in world["levels"]:
			if int(level["id"]) == level_id:
				return {"world": world, "level": level}
	return {"world": LOGIC_WORLDS[0], "level": LOGIC_WORLDS[0]["levels"][0]}


func get_next_level_id(level_id: int) -> int:
	if LOGIC_WORLDS.is_empty():
		_build_worlds()
	var all_levels: Array[Dictionary] = []
	for world in LOGIC_WORLDS:
		for level in world["levels"]:
			all_levels.append(level)
	for i in range(all_levels.size()):
		if int(all_levels[i]["id"]) == level_id and i < all_levels.size() - 1:
			return int(all_levels[i + 1]["id"])
	return -1


func get_daily_logic_level() -> Dictionary:
	if LOGIC_WORLDS.is_empty():
		_build_worlds()
	var date_str: String = Time.get_date_string_from_system()
	var s: int = abs(("logic_" + date_str).hash())
	var w_idx: int = s % LOGIC_WORLDS.size()
	var world: Dictionary = LOGIC_WORLDS[w_idx]
	var pools: Array[String] = ["seq_mid", "scale_mid", "matrix_3x3_latin", "code_easy", "riddle_ortaokul", "matrix_num_sum", "scale_hard", "analogy_mid", "code_func"]
	return {
		"world": world,
		"level": {
			"id": -301,
			"title": "Günlük Zeka Egzersizi",
			"grade": int(world["grade"]),
			"bridges": [
				{"kind": pools[s % pools.size()], "bonus": false},
				{"kind": pools[(s >> 3) % pools.size()], "bonus": true},
				{"kind": pools[(s >> 6) % pools.size()], "bonus": true}
			]
		}
	}


func generate_endless_puzzle(streak: int, avoid_keys: Dictionary = {}) -> Dictionary:
	var pool: Array[String]
	if streak < 3:
		pool = ["seq_easy", "matrix_2x2", "scale_easy", "riddle_ilkokul"]
	elif streak < 7:
		pool = ["seq_mid", "code_easy", "analogy_easy", "matrix_3x3_latin", "scale_mid"]
	elif streak < 13:
		pool = ["seq_fib_sq", "matrix_3x3_shift", "matrix_num_sum", "code_mid", "riddle_ortaokul"]
	elif streak < 20:
		pool = ["seq_step2", "scale_hard", "matrix_num_mul", "analogy_mid"]
	else:
		pool = ["seq_lise", "scale_yks", "code_func", "riddle_lise", "analogy_lise"]
	var bonus: bool = (streak > 0 and streak % 3 == 0)
	return generate_puzzle(pool[randi() % pool.size()], bonus, avoid_keys)


func generate_puzzle(kind: String, bonus: bool = false, avoid_keys: Dictionary = {}) -> Dictionary:
	for _i in range(6):
		var p: Dictionary = _gen_once(kind, bonus)
		if not avoid_keys.has(str(p.get("puzzle_key", ""))):
			return p
	return _gen_once(kind, bonus)


func _shuffle_str_opts(raw_opts: Array[String], ans_idx: int) -> Dictionary:
	var tagged: Array[Dictionary] = []
	for i in range(raw_opts.size()):
		tagged.append({"t": raw_opts[i], "ok": i == ans_idx})
	tagged.shuffle()
	var out: Array[String] = []
	var new_ans: int = 0
	for i in range(tagged.size()):
		if bool(tagged[i]["ok"]):
			new_ans = i
		out.append(str(tagged[i]["t"]))
	return {"options": out, "answer_idx": new_ans}


func _make_num_choices(ans: int, allow_neg: bool = false) -> Dictionary:
	var used: Dictionary = {ans: true}
	var raw: Array[String] = [str(ans)]
	var deltas: Array[int] = [1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, 8, 10, -10]
	deltas.shuffle()
	for d in deltas:
		if raw.size() >= 4:
			break
		var cand: int = ans + d
		if not allow_neg and cand <= 0:
			cand = ans + abs(d)
		if not used.has(cand):
			used[cand] = true
			raw.append(str(cand))
	var step: int = 1
	while raw.size() < 4:
		var c: int = ans + step
		if not used.has(c):
			used[c] = true
			raw.append(str(c))
		step += 1
	return _shuffle_str_opts(raw, 0)


func _gen_once(kind: String, bonus: bool) -> Dictionary:
	match kind:
		# === SEQUENCES ===
		"seq_easy":
			var start: int = randi_range(1, 10)
			var step: int = [2, 3, 4, 5][randi() % 4]
			var seq: Array[String] = []
			for i in range(4):
				seq.append(str(start + i * step))
			var ans: int = start + 4 * step
			seq.append("")
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "seqe_%d_%d" % [start, step],
				"kind": kind, "visual_type": "rule_box",
				"question": "Sıradaki sayı hangisi olmalı?",
				"speak_text": "Sıradaki sayı hangisi olmalı?",
				"equations": [], "matrix_cols": 0, "matrix_cells": [],
				"rule_text": "Dizi:  %s → %s → %s → %s → ?" % [seq[0], seq[1], seq[2], seq[3]],
				"bridge_tokens": seq, "bridge_colors": {0: Color("#74C0FC"), 1: Color("#63E6BE"), 2: Color("#FFE066"), 3: Color("#FFA94D")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "Her adımda +%d artıyor!" % step,
				"explain_text": "Kural: +%d → %s + %d = %d!" % [step, seq[3], step, ans],
				"win_chip": "Dizi: %d" % ans, "bonus": bonus
			}

		"seq_mid":
			var mode: int = randi() % 2
			var seq: Array[String] = []
			var ans: int
			var hint_s: String
			var exp_s: String
			if mode == 0:
				var a0: int = randi_range(1, 4)
				ans = a0 * 16
				for i in range(4):
					seq.append(str(a0 * int(pow(2.0, float(i)))))
				hint_s = "Her adımda 2 katına çıkıyor!"
				exp_s = "Kural: ×2 → %s × 2 = %d!" % [seq[3], ans]
			else:
				var a0: int = randi_range(2, 6)
				var diff: int = randi_range(2, 4)
				var cur: int = a0
				seq.append(str(cur))
				for i in range(3):
					cur += diff + i * 2
					seq.append(str(cur))
				ans = cur + diff + 6
				hint_s = "Farklara bak: +%d, +%d, +%d..." % [diff, diff + 2, diff + 4]
				exp_s = "Artış her seferinde +2 büyüyor → +%d = %d!" % [diff + 6, ans]
			seq.append("")
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "seqm_%s" % seq[0] + "_" + seq[3],
				"kind": kind, "visual_type": "rule_box",
				"question": "Örüntüyü çöz ve ? yerine geleni bul!",
				"speak_text": "Örüntüyü çöz ve soru işaretine geleni bul!",
				"equations": [], "matrix_cols": 0, "matrix_cells": [],
				"rule_text": "Dizi:  %s → %s → %s → %s → ?" % [seq[0], seq[1], seq[2], seq[3]],
				"bridge_tokens": seq, "bridge_colors": {0: Color("#74C0FC"), 2: Color("#FFE066")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": hint_s, "explain_text": exp_s,
				"win_chip": "Kural: %d" % ans, "bonus": bonus
			}

		"seq_fib_sq":
			var seq: Array[String] = []
			var ans: int
			var hint_s: String
			var exp_s: String
			if randf() > 0.45:
				var a: int = randi_range(1, 3)
				var b: int = a + randi_range(1, 2)
				var c: int = a + b
				var d: int = b + c
				ans = c + d
				seq = [str(a), str(b), str(c), str(d), ""]
				hint_s = "Her sayı önceki İKİ sayının toplamı!"
				exp_s = "Fibonacci mantığı: %d + %d = %d!" % [c, d, ans]
			else:
				var k0: int = randi_range(1, 4)
				for i in range(4):
					var v: int = (k0 + i) * (k0 + i)
					seq.append(str(v))
				ans = (k0 + 4) * (k0 + 4)
				seq.append("")
				hint_s = "Bunlar ardışık sayıların kareleri (n²)!"
				exp_s = "%d² = %d!" % [k0 + 4, ans]
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "seqf_%s_%s" % [seq[0], seq[2]],
				"kind": kind, "visual_type": "rule_box",
				"question": "Özel sayı dizisinin devamı nedir?",
				"speak_text": "Özel sayı dizisinin devamı nedir?",
				"equations": [], "matrix_cols": 0, "matrix_cells": [],
				"rule_text": "Dizi:  %s ,  %s ,  %s ,  %s ,  ?" % [seq[0], seq[1], seq[2], seq[3]],
				"bridge_tokens": seq, "bridge_colors": {1: Color("#B197FC"), 3: Color("#63E6BE")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": hint_s, "explain_text": exp_s,
				"win_chip": "Dizi: %d" % ans, "bonus": bonus
			}

		"seq_step2":
			var a0: int = randi_range(2, 5)
			var k: int = 2
			var add_v: int = [1, 2, -1][randi() % 3]
			var vals: Array[int] = [a0]
			for _i in range(4):
				vals.append(vals[vals.size() - 1] * k + add_v)
			var ans: int = vals[4]
			var seq: Array[String] = [str(vals[0]), str(vals[1]), str(vals[2]), str(vals[3]), ""]
			var sign_s: String = "+ %d" % add_v if add_v > 0 else "− %d" % abs(add_v)
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "seq2_%d_%d" % [a0, add_v],
				"kind": kind, "visual_type": "rule_box",
				"question": "İki adımlı kuralı keşfet!",
				"speak_text": "İki adımlı kuralı keşfet!",
				"equations": [], "matrix_cols": 0, "matrix_cells": [],
				"rule_text": "Dizi:  %s → %s → %s → %s → ?" % [seq[0], seq[1], seq[2], seq[3]],
				"bridge_tokens": seq, "bridge_colors": {0: Color("#74C0FC"), 2: Color("#FFA94D")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "2 katını alıp %s dene!" % sign_s,
				"explain_text": "Kural: (×2 %s) → %d×2 %s = %d!" % [sign_s, vals[3], sign_s, ans],
				"win_chip": "Kural: %d" % ans, "bonus": bonus
			}

		"seq_lise":
			var k0: int = randi_range(1, 3)
			var mode: int = randi() % 2
			var seq: Array[String] = []
			var ans: int
			var hint_s: String
			var exp_s: String
			if mode == 0:
				for i in range(4):
					var n: int = k0 + i
					seq.append(str(n * n * n))
				var n5: int = k0 + 4
				ans = n5 * n5 * n5
				hint_s = "Sayıların küplerini düşün (n³)!"
				exp_s = "%d³ = %d!" % [n5, ans]
			else:
				for i in range(4):
					var n: int = k0 + i
					seq.append(str(n * (n + 1)))
				var n5: int = k0 + 4
				ans = n5 * (n5 + 1)
				hint_s = "Ardışık iki sayının çarpımı: n × (n+1)!"
				exp_s = "%d × %d = %d!" % [n5, n5 + 1, ans]
			seq.append("")
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "seql_%d_%d" % [k0, mode],
				"kind": kind, "visual_type": "rule_box",
				"question": "Genel terimi bul, ? yerine ne gelir?",
				"speak_text": "Genel terimi bul, soru işaretine ne gelir?",
				"equations": [], "matrix_cols": 0, "matrix_cells": [],
				"rule_text": "Dizi:  %s ,  %s ,  %s ,  %s ,  ?" % [seq[0], seq[1], seq[2], seq[3]],
				"bridge_tokens": seq, "bridge_colors": {0: Color("#B197FC"), 2: Color("#74C0FC")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": hint_s, "explain_text": exp_s,
				"win_chip": "Genel: %d" % ans, "bonus": bonus
			}

		# === EMOJI SCALES ===
		"scale_easy":
			var fs: Array = FRUIT_SETS[randi() % FRUIT_SETS.size()]
			var a: int = randi_range(2, 8)
			var b: int = randi_range(2, 9)
			var ch: Dictionary = _make_num_choices(b)
			return {
				"puzzle_key": "sce_%s_%d_%d" % [fs[0], a, b],
				"kind": kind, "visual_type": "equations",
				"question": "%s değerini bul!" % fs[1],
				"speak_text": "İkinci sembolün değerini bul!",
				"equations": [
					"%s + %s = %d" % [fs[0], fs[0], a * 2],
					"%s + %s = %d" % [fs[0], fs[1], a + b],
					"%s = ?" % fs[1]
				],
				"matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": [str(fs[0]), "+", str(fs[1]), "=", ""],
				"bridge_colors": {0: Color("#FFE066"), 2: Color("#63E6BE")},
				"missing_idx": 4, "answer_bridge_token": str(b),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "İlk satırdan %s = %d bulunur!" % [fs[0], a],
				"explain_text": "%s = %d ise %d + %s = %d → %s = %d!" % [fs[0], a, a, fs[1], a + b, fs[1], b],
				"win_chip": "%s=%d" % [fs[1], b], "bonus": bonus
			}

		"scale_mid":
			var fs: Array = FRUIT_SETS[randi() % FRUIT_SETS.size()]
			var a: int = randi_range(3, 9)
			var b: int = randi_range(2, 8)
			var c: int = randi_range(1, 7)
			var ans: int = a + b + c
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "scm_%s_%d_%d_%d" % [fs[0], a, b, c],
				"kind": kind, "visual_type": "equations",
				"question": "Son satırın toplamı kaçtır?",
				"speak_text": "Son satırın toplamı kaçtır?",
				"equations": [
					"%s + %s = %d" % [fs[0], fs[0], a * 2],
					"%s + %s = %d" % [fs[0], fs[1], a + b],
					"%s − %s = %d" % [fs[1], fs[2], b - c] if b > c else "%s + %s = %d" % [fs[1], fs[2], b + c],
					"%s + %s + %s = ?" % [fs[0], fs[1], fs[2]]
				],
				"matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": [str(fs[0]), str(fs[1]), str(fs[2]), "=", ""],
				"bridge_colors": {0: Color("#FFE066"), 1: Color("#74C0FC"), 2: Color("#FFA94D")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "%s = %d ve %s = %d buldun!" % [fs[0], a, fs[1], b],
				"explain_text": "%s=%d, %s=%d, %s=%d → Toplam %d!" % [fs[0], a, fs[1], b, fs[2], c, ans],
				"win_chip": "Toplam %d" % ans, "bonus": bonus
			}

		"scale_hard":
			var fs: Array = FRUIT_SETS[randi() % FRUIT_SETS.size()]
			var a: int = randi_range(3, 8)
			var b: int = randi_range(2, 7)
			var c: int = randi_range(2, 6)
			var ans: int = a + b * c
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "sch_%s_%d_%d_%d" % [fs[0], a, b, c],
				"kind": kind, "visual_type": "equations",
				"question": "İşlem önceliğine dikkat! Sonuç kaç?",
				"speak_text": "İşlem önceliğine dikkat et, sonuç kaç?",
				"equations": [
					"%s × %s = %d" % [fs[0], fs[0], a * a],
					"%s + %s = %d" % [fs[0], fs[1], a + b],
					"%s + %s = %d" % [fs[1], fs[2], b + c],
					"%s + %s × %s = ?" % [fs[0], fs[1], fs[2]]
				],
				"matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": [str(fs[0]), "+", str(fs[1]), "×", str(fs[2]), ""],
				"bridge_colors": {0: Color("#FFE066"), 1: Color("#74C0FC"), 3: Color("#74C0FC")},
				"missing_idx": 5, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "Önce çarpma: %s × %s!" % [fs[1], fs[2]],
				"explain_text": "%s=%d, %s=%d, %s=%d → %d + %d×%d = %d!" % [fs[0], a, fs[1], b, fs[2], c, a, b, c, ans],
				"win_chip": "Sonuç %d" % ans, "bonus": bonus
			}

		"scale_yks":
			var fs: Array = FRUIT_SETS[randi() % FRUIT_SETS.size()]
			var a: int = randi_range(4, 11)
			var b: int = randi_range(3, 9)
			var c: int = randi_range(2, 8)
			var s_ab: int = a + b
			var d_ab: int = a - b
			# Ensure even sum/diff
			if (s_ab % 2) != 0:
				b += 1
				s_ab = a + b
				d_ab = a - b
			var ans: int = a * b - c
			var ch: Dictionary = _make_num_choices(ans, true)
			return {
				"puzzle_key": "scy_%d_%d_%d" % [a, b, c],
				"kind": kind, "visual_type": "equations",
				"question": "Denklem sistemini çöz!",
				"speak_text": "Denklem sistemini çöz!",
				"equations": [
					"%s + %s = %d" % [fs[0], fs[1], s_ab],
					"%s − %s = %d" % [fs[0], fs[1], d_ab],
					"%s + %s = %d" % [fs[1], fs[2], b + c],
					"%s × %s − %s = ?" % [fs[0], fs[1], fs[2]]
				],
				"matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": [str(fs[0]), "×", str(fs[1]), "−", str(fs[2]), ""],
				"bridge_colors": {1: Color("#74C0FC"), 3: Color("#74C0FC")},
				"missing_idx": 5, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "İlk iki satırı alt alta topla → 2×%s = %d!" % [fs[0], s_ab + d_ab],
				"explain_text": "%s=%d, %s=%d, %s=%d → %d×%d − %d = %d!" % [fs[0], a, fs[1], b, fs[2], c, a, b, c, ans],
				"win_chip": "Sistem: %d" % ans, "bonus": bonus
			}

		# === MATRICES ===
		"matrix_2x2":
			var ss: Array = SHAPE_SETS[randi() % SHAPE_SETS.size()]
			var s0: String = str(ss[0])
			var s1: String = str(ss[1])
			var s2: String = str(ss[2])
			var cells: Array[String] = [s0, s1, s1, "?"]
			var ans_sym: String = s0
			var raw: Array[String] = [s0, s1, s2, "⭐" if s0 != "⭐" and s1 != "⭐" and s2 != "⭐" else "🟢"]
			var sh: Dictionary = _shuffle_str_opts(raw, 0)
			return {
				"puzzle_key": "m2_%s_%s" % [s0, s1],
				"kind": kind, "visual_type": "matrix",
				"question": "Matristeki ? kutusuna ne gelmeli?",
				"speak_text": "Matristeki soru işareti kutusuna ne gelmeli?",
				"equations": [], "matrix_cols": 2, "matrix_cells": cells, "rule_text": "",
				"bridge_tokens": [s0, s1, s1, ""], "bridge_colors": {0: Color("#74C0FC"), 2: Color("#FFE066")},
				"missing_idx": 3, "answer_bridge_token": ans_sym,
				"options": sh["options"], "answer_idx": sh["answer_idx"],
				"hint_text": "Her satır ve sütunda aynı şekiller çapraz duruyor!",
				"explain_text": "Çapraz eşleşme: %s karşısında %s!" % [s0, ans_sym],
				"win_chip": "Matris %s" % ans_sym, "bonus": bonus
			}

		"matrix_3x3_latin", "matrix_3x3_shift":
			var ss: Array = SHAPE_SETS[randi() % SHAPE_SETS.size()]
			var base: Array[String] = [str(ss[0]), str(ss[1]), str(ss[2])]
			base.shuffle()
			var grid: Array[String] = [
				base[0], base[1], base[2],
				base[1], base[2], base[0],
				base[2], base[0], base[1]
			]
			var miss: int = [8, 7, 5][randi() % 3]
			var ans_sym: String = grid[miss]
			grid[miss] = "?"
			var extra: String = "🍀" if not base.has("🍀") else "⚡"
			var raw: Array[String] = [base[0], base[1], base[2], extra]
			var ans_raw_i: int = raw.find(ans_sym)
			var sh: Dictionary = _shuffle_str_opts(raw, ans_raw_i)
			return {
				"puzzle_key": "m3_%s_%d" % [base[0], miss],
				"kind": kind, "visual_type": "matrix",
				"question": "Her satır ve sütunda tüm şekiller 1 kez olmalı!",
				"speak_text": "Her satır ve sütunda her şekil bir kez olmalı!",
				"equations": [], "matrix_cols": 3, "matrix_cells": grid, "rule_text": "",
				"bridge_tokens": [base[0], base[1], base[2], ""],
				"bridge_colors": {0: Color("#FFE066"), 1: Color("#74C0FC"), 2: Color("#63E6BE")},
				"missing_idx": 3, "answer_bridge_token": ans_sym,
				"options": sh["options"], "answer_idx": sh["answer_idx"],
				"hint_text": "Boş kutunun satırında hangi şekil eksik?",
				"explain_text": "Satır ve sütunda eksik olan tek şekil: %s!" % ans_sym,
				"win_chip": "Sudoku %s" % ans_sym, "bonus": bonus
			}

		"matrix_num_sum":
			var a: int = randi_range(2, 9)
			var b: int = randi_range(2, 9)
			var c: int = randi_range(2, 9)
			var d: int = randi_range(2, 9)
			var e: int = randi_range(2, 9)
			var f: int = randi_range(2, 9)
			var ans: int = e + f
			var cells: Array[String] = [
				str(a), str(b), str(a + b),
				str(c), str(d), str(c + d),
				str(e), str(f), "?"
			]
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "mns_%d_%d_%d" % [a, d, e],
				"kind": kind, "visual_type": "matrix",
				"question": "Satırlardaki sayı kuralını bul!",
				"speak_text": "Satırlardaki sayı kuralını bul!",
				"equations": [], "matrix_cols": 3, "matrix_cells": cells, "rule_text": "",
				"bridge_tokens": [str(e), "+", str(f), "=", ""],
				"bridge_colors": {1: Color("#74C0FC"), 3: Color("#74C0FC")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "1. kutu + 2. kutu = 3. kutu!",
				"explain_text": "%d + %d = %d!" % [e, f, ans],
				"win_chip": "Matris %d" % ans, "bonus": bonus
			}

		"matrix_num_mul":
			var a: int = randi_range(2, 7)
			var b: int = randi_range(2, 6)
			var k: int = randi_range(1, 5)
			var c: int = randi_range(2, 7)
			var d: int = randi_range(2, 6)
			var e: int = randi_range(2, 7)
			var f: int = randi_range(2, 6)
			var ans: int = e * f + k
			var cells: Array[String] = [
				str(a), str(b), str(a * b + k),
				str(c), str(d), str(c * d + k),
				str(e), str(f), "?"
			]
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "mnm_%d_%d_%d" % [e, f, k],
				"kind": kind, "visual_type": "matrix",
				"question": "Matris kuralını çöz ve ? değerini bul!",
				"speak_text": "Matris kuralını çöz ve soru işaretinin değerini bul!",
				"equations": [], "matrix_cols": 3, "matrix_cells": cells, "rule_text": "",
				"bridge_tokens": [str(e), "×", str(f), "+%d" % k, ""],
				"bridge_colors": {1: Color("#74C0FC"), 3: Color("#B197FC")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "İki sayıyı çarpıp sabit bir sayı ekle!",
				"explain_text": "Kural: (a × b) + %d → %d×%d + %d = %d!" % [k, e, f, k, ans],
				"win_chip": "Kural %d" % ans, "bonus": bonus
			}

		# === CODES / CRYPTO ===
		"code_easy", "code_mid":
			var words_pool := [
				{"w": "ELMA", "vals": [1, 2, 3, 4]},
				{"w": "KALE", "vals": [5, 4, 2, 1]},
				{"w": "MASA", "vals": [3, 4, 6, 4]},
				{"w": "ORMAN", "vals": [7, 8, 3, 4, 9]},
				{"w": "OKUL", "vals": [7, 5, 1, 2]},
				{"w": "KEDİ", "vals": [5, 1, 8, 6]}
			]
			var item: Dictionary = words_pool[randi() % words_pool.size()]
			var w: String = str(item["w"])
			var vals: Array = item["vals"]
			var code_parts: Array[String] = []
			var pairs_txt: Array[String] = []
			for i in range(w.length()):
				code_parts.append(str(vals[i]))
				var entry: String = "%s=%s" % [w.substr(i, 1), str(vals[i])]
				if not pairs_txt.has(entry):
					pairs_txt.append(entry)
			var ans_code: String = "".join(code_parts)
			var rev_code: String = ans_code.reverse()
			if rev_code == ans_code:
				rev_code = str(int(ans_code) + 11)
			var d1: String = str(int(ans_code) + 1)
			var d2: String = str(maxi(10, int(ans_code) - 10))
			var raw: Array[String] = [ans_code, rev_code, d1, d2]
			var uniq: Dictionary = {}
			for idx in range(raw.size()):
				while uniq.has(raw[idx]):
					raw[idx] = str(int(raw[idx]) + 2)
				uniq[raw[idx]] = true
			var sh: Dictionary = _shuffle_str_opts(raw, 0)
			return {
				"puzzle_key": "cd_%s" % w,
				"kind": kind, "visual_type": "rule_box",
				"question": "%s kelimesinin şifresi hangisidir?" % w,
				"speak_text": "%s kelimesinin şifresi hangisidir?" % WordDB.to_tr_lower(w),
				"equations": [], "matrix_cols": 0, "matrix_cells": [],
				"rule_text": "Anahtar:  " + "   ".join(pairs_txt),
				"bridge_tokens": [w, "→", ""], "bridge_colors": {0: Color("#FFE066"), 1: Color("#74C0FC")},
				"missing_idx": 2, "answer_bridge_token": ans_code,
				"options": sh["options"], "answer_idx": sh["answer_idx"],
				"hint_text": "İlk harf %s → %s ile başlar!" % [w.substr(0, 1), str(vals[0])],
				"explain_text": "%s → %s!" % [w, ans_code],
				"win_chip": "%s=%s" % [w, ans_code], "bonus": bonus
			}

		"code_func":
			var m: int = randi_range(2, 4)
			var n: int = randi_range(1, 5)
			var a1: int = randi_range(2, 5)
			var b1: int = randi_range(1, 4)
			var a2: int = randi_range(3, 6)
			var b2: int = randi_range(2, 5)
			var a3: int = randi_range(4, 7)
			var b3: int = randi_range(1, 5)
			var ans: int = a3 * m + b3 * n
			var ch: Dictionary = _make_num_choices(ans)
			return {
				"puzzle_key": "cf_%d_%d_%d" % [m, n, a3],
				"kind": kind, "visual_type": "equations",
				"question": "Gizli ★ işleminin kuralını bul!",
				"speak_text": "Gizli yıldız işleminin kuralını bul!",
				"equations": [
					"%d ★ %d = %d" % [a1, b1, a1 * m + b1 * n],
					"%d ★ %d = %d" % [a2, b2, a2 * m + b2 * n],
					"%d ★ %d = ?" % [a3, b3]
				],
				"matrix_cols": 0, "matrix_cells": [], "rule_text": "",
				"bridge_tokens": [str(a3), "★", str(b3), "=", ""],
				"bridge_colors": {1: Color("#B197FC"), 3: Color("#74C0FC")},
				"missing_idx": 4, "answer_bridge_token": str(ans),
				"options": ch["options"], "answer_idx": ch["answer_idx"],
				"hint_text": "Kural: %d×a + %d×b biçiminde!" % [m, n],
				"explain_text": "a★b = %da + %db → %d + %d = %d!" % [m, n, a3 * m, b3 * n, ans],
				"win_chip": "★ = %d" % ans, "bonus": bonus
			}

		# === ANALOGIES ===
		"analogy_easy":
			return _gen_analogy(ANALOGY_EASY, kind, "ae", bonus)
		"analogy_mid":
			return _gen_analogy(ANALOGY_MID, kind, "am", bonus)
		"analogy_lise":
			return _gen_analogy(ANALOGY_LISE, kind, "al", bonus)

		# === DEDUCTION RIDDLES ===
		"riddle_ilkokul":
			return _gen_riddle(RIDDLES_ILKOKUL, kind, "ri", bonus)
		"riddle_ortaokul":
			return _gen_riddle(RIDDLES_ORTAOKUL, kind, "ro", bonus)
		_:
			return _gen_riddle(RIDDLES_LISE, kind, "rl", bonus)


func _gen_analogy(pool: Array[Dictionary], kind: String, prefix: String, bonus: bool) -> Dictionary:
	var idx: int = randi() % pool.size()
	var it: Dictionary = pool[idx]
	var raw: Array[String] = [str(it["ans"])]
	for wr in it["wrong"]:
		raw.append(str(wr))
	var sh: Dictionary = _shuffle_str_opts(raw, 0)
	return {
		"puzzle_key": "%s_%d" % [prefix, idx],
		"kind": kind, "visual_type": "rule_box",
		"question": "Aynı ilişkiyi kur: ? yerine ne gelir?",
		"speak_text": "%s ile %s arasındaki ilişkiye göre, %s ile ne eşleşir?" % [it["l1"], it["r1"], it["l2"]],
		"equations": [], "matrix_cols": 0, "matrix_cells": [],
		"rule_text": "%s → %s\n%s → ?" % [it["l1"], it["r1"], it["l2"]],
		"bridge_tokens": [str(it["l2"]), "→", ""], "bridge_colors": {0: Color("#FFE066"), 1: Color("#74C0FC")},
		"missing_idx": 2, "answer_bridge_token": str(it["icon"]),
		"options": sh["options"], "answer_idx": sh["answer_idx"],
		"hint_text": "%s ve %s arasındaki bağı düşün!" % [it["l1"], it["r1"]],
		"explain_text": "%s → %s  |  %s → %s!" % [it["l1"], it["r1"], it["l2"], it["ans"]],
		"win_chip": str(it["ans"]), "bonus": bonus
	}


func _gen_riddle(pool: Array[Dictionary], kind: String, prefix: String, bonus: bool) -> Dictionary:
	var idx: int = randi() % pool.size()
	var r: Dictionary = pool[idx]
	var raw: Array[String] = []
	for o in r["opts"]:
		raw.append(str(o))
	var sh: Dictionary = _shuffle_str_opts(raw, int(r["ans"]))
	return {
		"puzzle_key": "%s_%d" % [prefix, idx],
		"kind": kind, "visual_type": "riddle",
		"question": str(r["q"]),
		"speak_text": str(r["q"]),
		"equations": [], "matrix_cols": 0, "matrix_cells": [],
		"rule_text": str(r["rule"]),
		"bridge_tokens": ["🧠", "→", ""], "bridge_colors": {0: Color("#63E6BE"), 1: Color("#74C0FC")},
		"missing_idx": 2, "answer_bridge_token": "✓",
		"options": sh["options"], "answer_idx": sh["answer_idx"],
		"hint_text": str(r["hint"]),
		"explain_text": str(r["exp"]),
		"win_chip": str(r["opts"][int(r["ans"])]), "bonus": bonus
	}
