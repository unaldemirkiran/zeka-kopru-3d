extends Node

## ZekaKöprü 3D — Rozet & Başarım Sistemi (12 Başarım + Altın Ödülleri)

const ACHIEVEMENTS: Array[Dictionary] = [
	{
		"id": "first_bridge", "icon": "🌉", "title": "İlk Köprü",
		"desc": "İlk köprünü başarıyla kur ve karşıya geç!",
		"reward": 25, "goal": 1
	},
	{
		"id": "flawless_level", "icon": "💎", "title": "Kusursuz Geçiş",
		"desc": "Hiç hata yapmadan ve ipucu almadan bir bölüm bitir!",
		"reward": 40, "goal": 1
	},
	{
		"id": "combo_5", "icon": "🔥", "title": "Alev Alev x5",
		"desc": "Üst üste 5 doğru ile maksimum x5 komboya ulaş!",
		"reward": 45, "goal": 5
	},
	{
		"id": "spatial_10", "icon": "🧊", "title": "3D Mimar",
		"desc": "10 tane 3D Küp & Mekânsal Zeka bulmacası çöz!",
		"reward": 60, "goal": 10
	},
	{
		"id": "blitz_10", "icon": "⚡", "title": "Işık Hızı",
		"desc": "60 sn Hız Turunda en az 10 soru çöz!",
		"reward": 60, "goal": 10
	},
	{
		"id": "daily_streak_3", "icon": "📅", "title": "Kararlı Zihin",
		"desc": "3 gün üst üste Günlük Egzersiz tamamla!",
		"reward": 50, "goal": 3
	},
	{
		"id": "daily_streak_7", "icon": "🏆", "title": "Haftalık Dahi",
		"desc": "7 gün üst üste Günlük Egzersiz tamamla!",
		"reward": 120, "goal": 7
	},
	{
		"id": "star_30", "icon": "⭐", "title": "Yıldız Avcısı",
		"desc": "Tüm akademilerden toplam 30 yıldız topla!",
		"reward": 50, "goal": 30
	},
	{
		"id": "star_100", "icon": "🌟", "title": "Yıldız Şampiyonu",
		"desc": "Tüm akademilerden toplam 100 yıldız topla!",
		"reward": 120, "goal": 100
	},
	{
		"id": "word_50", "icon": "📚", "title": "Kelime Kurdu",
		"desc": "Kelime Defterinde 50 farklı Türkçe kelime biriktir!",
		"reward": 75, "goal": 50
	},
	{
		"id": "math_50", "icon": "🧮", "title": "Hesap Ustası",
		"desc": "Toplam 50 matematik işlemini doğru çöz!",
		"reward": 75, "goal": 50
	},
	{
		"id": "shop_buyer", "icon": "🛍️", "title": "Tarz Sahibi",
		"desc": "Altın Mağazasından ilk eşyanı satın al!",
		"reward": 35, "goal": 1
	}
]


func get_progress(ach_id: String) -> int:
	match ach_id:
		"first_bridge":
			return SaveManager.logic_solved_count + SaveManager.math_solved_count + SaveManager.discovered_words.size() + SaveManager.preschool_solved_count
		"flawless_level":
			return SaveManager.flawless_levels_count
		"combo_5":
			return SaveManager.best_combo
		"spatial_10":
			return SaveManager.spatial_solved_count
		"blitz_10":
			return SaveManager.get_best_blitz_overall()
		"daily_streak_3", "daily_streak_7":
			return SaveManager.daily_streak
		"star_30", "star_100":
			return SaveManager.get_total_stars()
		"word_50":
			return SaveManager.discovered_words.size()
		"math_50":
			return SaveManager.math_solved_count
		"shop_buyer":
			return SaveManager.get_purchased_items_count()
		_:
			return 0


func check_and_unlock_all() -> Array[Dictionary]:
	var newly_unlocked: Array[Dictionary] = []
	for ach in ACHIEVEMENTS:
		var aid: String = str(ach["id"])
		if SaveManager.has_achievement(aid):
			continue
		var prog: int = get_progress(aid)
		if prog >= int(ach["goal"]):
			SaveManager.unlock_achievement(aid, int(ach["reward"]))
			newly_unlocked.append(ach)
	return newly_unlocked


func get_by_id(ach_id: String) -> Dictionary:
	for ach in ACHIEVEMENTS:
		if str(ach["id"]) == ach_id:
			return ach
	return {}
