extends Node

## ZekaKöprü 3D — Altın Mağazası Kataloğu (Aksesuarlar, 3D Köprü Kaplamaları, Parçacık İzleri, Güçlendiriciler)

const ACCESSORIES: Array[Dictionary] = [
	{
		"id": "none", "name": "Aksesuar Yok", "icon": "🦊", "price": 0,
		"desc": "Doğal kahraman görünümü"
	},
	{
		"id": "glasses", "name": "Bilge Gözlük", "icon": "🕶️", "price": 90,
		"desc": "Süper havalı akıllı gözlük!"
	},
	{
		"id": "crown", "name": "Altın Taç", "icon": "👑", "price": 120,
		"desc": "Zeka krallarına yakışan parlayan taç!"
	},
	{
		"id": "wizard", "name": "Büyücü Şapkası", "icon": "🧙", "price": 150,
		"desc": "Yıldızlı mor büyücü şapkası!"
	},
	{
		"id": "cape", "name": "Kahraman Pelerini", "icon": "🦸", "price": 180,
		"desc": "Rüzgarda dalgalanan kırmızı pelerin!"
	},
	{
		"id": "grad_cap", "name": "Mezuniyet Kepi", "icon": "🎓", "price": 200,
		"desc": "Akademi şampiyonlarının özel kepi!"
	},
	{
		"id": "halo", "name": "Altın Hale", "icon": "✨", "price": 250,
		"desc": "Başının üstünde süzülen ışık halkası!"
	}
]

const BRIDGE_SKINS: Array[Dictionary] = [
	{
		"id": "wood", "name": "Klasik Ahşap", "icon": "🌉", "price": 0,
		"desc": "Sıcak ve sağlam meşe kalaslar",
		"top": Color("#F7BE60"), "base": Color("#B06A1E"), "rope": Color("#C7925E"),
		"roughness": 0.52, "metallic": 0.05, "rainbow": false
	},
	{
		"id": "stone", "name": "Antik Taş", "icon": "🏰", "price": 120,
		"desc": "Kale surlarından güçlü taş bloklar",
		"top": Color("#ADB5BD"), "base": Color("#495057"), "rope": Color("#868E96"),
		"roughness": 0.80, "metallic": 0.12, "rainbow": false
	},
	{
		"id": "crystal", "name": "Kristal Buz", "icon": "💎", "price": 140,
		"desc": "Işıl ışıl parlayan turkuaz kristal",
		"top": Color("#74C0FC"), "base": Color("#1C7ED6"), "rope": Color("#A5F3FC"),
		"roughness": 0.18, "metallic": 0.35, "rainbow": false
	},
	{
		"id": "rainbow", "name": "Gökkuşağı", "icon": "🌈", "price": 180,
		"desc": "Her kalas gökkuşağının farklı rengi!",
		"top": Color("#FF6B6B"), "base": Color("#C92A2A"), "rope": Color("#FFE066"),
		"roughness": 0.38, "metallic": 0.12, "rainbow": true
	},
	{
		"id": "neon", "name": "Uzay Neonu", "icon": "⚡", "price": 220,
		"desc": "Siber galaksiden mor-neon köprü",
		"top": Color("#9775FA"), "base": Color("#3B2880"), "rope": Color("#63E6BE"),
		"roughness": 0.22, "metallic": 0.45, "rainbow": false
	},
	{
		"id": "gold", "name": "Saf Altın", "icon": "🌟", "price": 300,
		"desc": "Şampiyonların ışıldayan altın köprüsü!",
		"top": Color("#FFD43B"), "base": Color("#B8860B"), "rope": Color("#FFF3BF"),
		"roughness": 0.20, "metallic": 0.72, "rainbow": false
	}
]

const TRAILS: Array[Dictionary] = [
	{
		"id": "classic", "name": "Altın Kıvılcım", "icon": "✨", "price": 0,
		"desc": "Klasik neşeli yıldız parıltıları",
		"colors": [Color("#FFE066"), Color("#FFFFFF"), Color("#7CE063")]
	},
	{
		"id": "rainbow", "name": "Gökkuşağı İzi", "icon": "🌈", "price": 100,
		"desc": "Adım attıkça rengarenk parıltılar",
		"colors": [Color("#FF6B6B"), Color("#FFA94D"), Color("#FFE066"), Color("#51CF66"), Color("#4DABF7"), Color("#B197FC")]
	},
	{
		"id": "hearts", "name": "Pembe Yıldız", "icon": "💖", "price": 130,
		"desc": "Tatlı pembe ve mor parıltı yağmuru",
		"colors": [Color("#FF85A1"), Color("#FCC2D7"), Color("#DA77F2"), Color("#FFFFFF")]
	},
	{
		"id": "fire", "name": "Alev Kıvılcımı", "icon": "🔥", "price": 160,
		"desc": "Ejderha ateşi gibi kor kıvılcımlar!",
		"colors": [Color("#FF6B35"), Color("#FF922B"), Color("#FFE066"), Color("#FA5252")]
	},
	{
		"id": "galaxy", "name": "Galaksi Tozu", "icon": "🌌", "price": 200,
		"desc": "Uzay yıldızları ve neon turkuaz iz",
		"colors": [Color("#7950F2"), Color("#63E6BE"), Color("#4DABF7"), Color("#FFF3BF")]
	}
]

const BOOSTERS: Array[Dictionary] = [
	{
		"id": "streak_freeze", "name": "Seri Koruyucu", "icon": "🧊", "price": 80,
		"desc": "1 gün giriş yapamazsan Günlük Serini otomatik korur!"
	},
	{
		"id": "mistake_shield", "name": "Hata Kalkanı", "icon": "🛡️", "price": 60,
		"desc": "Bir yanlış cevapta altın, XP ve kupa kesintisini engeller!"
	}
]


func get_items_for_category(cat: String) -> Array[Dictionary]:
	match cat:
		"accessory": return ACCESSORIES
		"bridge": return BRIDGE_SKINS
		"trail": return TRAILS
		"booster": return BOOSTERS
		_: return []


func get_item(cat: String, item_id: String) -> Dictionary:
	var list: Array[Dictionary] = get_items_for_category(cat)
	for it in list:
		if str(it["id"]) == item_id:
			return it
	return list[0] if not list.is_empty() else {}


func get_bridge_skin(skin_id: String) -> Dictionary:
	return get_item("bridge", skin_id)


func get_trail_colors(trail_id: String) -> Array[Color]:
	var it: Dictionary = get_item("trail", trail_id)
	var raw: Array = it.get("colors", [Color("#FFE066"), Color("#FFFFFF"), Color("#7CE063")])
	var out: Array[Color] = []
	for c in raw:
		out.append(c)
	return out
