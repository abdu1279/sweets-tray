extends Node

signal language_changed(lang: String)

var lang: String = "ar"

const STRINGS: Dictionary = {
	"app_title": {"en": "Sweets Tray", "ar": "صينية الحلا"},
	"app_subtitle": {"en": "Warm Hospitality Block Puzzle", "ar": "لعبة ضيافة الحلا"},
	"play": {"en": "Play", "ar": "العب"},
	"continue_game": {"en": "Continue", "ar": "متابعة"},
	"guest_journey": {"en": "Guest Journey", "ar": "رحلة الضيوف"},
	"daily_tray": {"en": "Daily Tray", "ar": "صينية اليوم"},
	"majlis": {"en": "Majlis", "ar": "المجلس"},
	"settings": {"en": "Settings", "ar": "الإعدادات"},
	"best": {"en": "BEST", "ar": "الأفضل"},
	"score": {"en": "SCORE", "ar": "النقاط"},
	"coins": {"en": "Coins", "ar": "عملات"},
	"lines": {"en": "Lines Cleared", "ar": "الأسطر المكتملة"},
	"pause": {"en": "Paused", "ar": "إيقاف مؤقت"},
	"resume": {"en": "Resume", "ar": "استئناف"},
	"restart": {"en": "Restart", "ar": "إعادة"},
	"home": {"en": "Home", "ar": "الرئيسية"},
	"game_over": {"en": "Tray Full!", "ar": "امتلأت الصينية!"},
	"level_complete": {"en": "Guest Delighted!", "ar": "الضيف سعيد!"},
	"daily_complete": {"en": "Daily Stamp Earned!", "ar": "حصلت على ختم اليوم!"},
	"play_again": {"en": "Play Again", "ar": "العب مجدداً"},
	"next_level": {"en": "Next Level", "ar": "المرحلة التالية"},
	"final_score": {"en": "Final Score", "ar": "النتيجة النهائية"},
	"best_score": {"en": "Best Score", "ar": "أعلى نتيجة"},
	"coins_earned": {"en": "Coins Earned", "ar": "العملات المكتسبة"},
	"new_best": {"en": "New Best!", "ar": "رقم قياسي جديد!"},
	"music": {"en": "Oud Music", "ar": "موسيقى العود"},
	"sound": {"en": "Sound Effects", "ar": "المؤثرات الصوتية"},
	"vibration": {"en": "Vibration", "ar": "الاهتزاز"},
	"language": {"en": "Language", "ar": "اللغة"},
	"lang_value": {"en": "English", "ar": "العربية"},
	"reduced_motion": {"en": "Reduced Motion", "ar": "تقليل الحركة"},
	"colorblind": {"en": "Colorblind Patterns", "ar": "أنماط عمى الألوان"},
	"replay_tutorial": {"en": "Replay Tutorial", "ar": "إعادة الشرح"},
	"reset_progress": {"en": "Reset Progress", "ar": "مسح التقدم"},
	"reset_confirm_title": {"en": "Reset All Progress?", "ar": "هل تريد مسح كل التقدم؟"},
	"reset_confirm_body": {"en": "This clears coins, unlocks, stamps, best score, and journey levels.", "ar": "سيتم مسح العملات، الديكورات، الأختام، أعلى نتيجة ومراحل الرحلة."},
	"confirm": {"en": "Yes, Reset", "ar": "نعم، امسح"},
	"cancel": {"en": "Cancel", "ar": "إلغاء"},
	"close": {"en": "Close", "ar": "إغلاق"},
	"back": {"en": "Back", "ar": "رجوع"},
	"on": {"en": "On", "ar": "تشغيل"},
	"off": {"en": "Off", "ar": "إيقاف"},
	"dallah_ready": {"en": "Pour Ready!", "ar": "جاهزة للسكب!"},
	"dallah_rescue": {"en": "Pour coffee to rescue!", "ar": "اسكب القهوة للإنقاذ!"},
	"dallah_pick_cell": {"en": "Tap any 3x3 area on tray to pour", "ar": "اضغط على أي مكان بالصينية لسكب القهوة"},
	"dallah_label": {"en": "Dallah", "ar": "الدلّة"},
	"guest_order": {"en": "Guest Order", "ar": "طلب الضيف"},
	"guest_happy": {"en": "Delicious! +%d", "ar": "ما ألذّه! +%d"},
	"combo_1": {"en": "Ya Salam!", "ar": "يا سلام!"},
	"combo_2": {"en": "Masha'Allah!", "ar": "ما شاء الله!"},
	"combo_3": {"en": "Wonderful!", "ar": "روعة!"},
	"combo_4": {"en": "Master Host!", "ar": "تسلم الأيادي!"},
	"pure_line": {"en": "Pure Sweet x2!", "ar": "سطر صافي ×2!"},
	"perfect_clear": {"en": "Perfect Clear! +1000", "ar": "صينية نظيفة! +1000"},
	"golden_date_burst": {"en": "Golden Date!", "ar": "تمرة ذهبية!"},
	"majlis_title": {"en": "Decorate Majlis", "ar": "تزيين المجلس"},
	"cat_themes": {"en": "Themes", "ar": "الأجواء"},
	"cat_carpets": {"en": "Carpets", "ar": "السجاد"},
	"cat_lanterns": {"en": "Lanterns", "ar": "الفوانيس"},
	"cat_cups": {"en": "Cups", "ar": "الفناجين"},
	"cat_cushions": {"en": "Cushions", "ar": "الوسائد"},
	"equipped": {"en": "Equipped", "ar": "مُستخدم"},
	"equip": {"en": "Use", "ar": "تفعيل"},
	"unlock": {"en": "Unlock", "ar": "فتح"},
	"not_enough_coins": {"en": "Need more coins", "ar": "تحتاج عملات أكثر"},
	"daily_title": {"en": "Daily Tray", "ar": "صينية اليوم"},
	"daily_play": {"en": "Play Today's Tray", "ar": "العب صينية اليوم"},
	"daily_done_today": {"en": "Stamped Today!", "ar": "تم ختم اليوم!"},
	"daily_stamps_count": {"en": "Stamps: %d", "ar": "الأختام: %d"},
	"journey_title": {"en": "Guest Journey", "ar": "رحلة الضيوف"},
	"level_n": {"en": "Level %d", "ar": "المرحلة %d"},
	"classic_mode": {"en": "Classic", "ar": "كلاسيكي"},
	"skip": {"en": "Skip", "ar": "تخطي"},
	"tut_step_1": {"en": "Drag the Baklava onto the glowing gap to serve a full row!", "ar": "اسحب البقلاوة إلى الفراغ المضيء لإكمال السطر وتقديمه!"},
	"tut_step_2": {"en": "Great! Notice the Guest's order above. Complete a Kunafa line to earn coins!", "ar": "رائع! انظر لطلب الضيف بالأعلى. أكمل سطر الكنافة لتكسب عملات!"},
	"tut_step_3": {"en": "The Coffee Pot (Dallah) is full! Tap the Dallah, then tap the tray to pour & clear a 3x3 area.", "ar": "الدلّة ممتلئة! اضغط على الدلّة ثم اضغط على الصينية لسكب القهوة وإفراغ 3×3!"},
	"tut_step_4": {"en": "Ahlan wa Sahlan! You're ready to host. Enjoy Sweets Tray!", "ar": "أهلاً وسهلاً! أصبحت جاهزاً للضيافة. استمتع بصينية الحلا!"},
	"start_playing": {"en": "Start Hosting!", "ar": "ابدأ الضيافة!"},
	"tap_to_start": {"en": "Welcome to the Majlis", "ar": "أهلاً بكم في المجلس"},
}

func set_language(new_lang: String) -> void:
	if new_lang != "ar" and new_lang != "en":
		new_lang = "ar"
	lang = new_lang
	TranslationServer.set_locale(lang)
	emit_signal("language_changed", lang)

func is_rtl() -> bool:
	return lang == "ar"

func tr_key(key: String) -> String:
	if STRINGS.has(key):
		var entry: Dictionary = STRINGS[key]
		return String(entry.get(lang, entry.get("en", key)))
	return key

func apply_layout_direction(ctrl: Control) -> void:
	if ctrl == null:
		return
	ctrl.layout_direction = Control.LAYOUT_DIRECTION_RTL if is_rtl() else Control.LAYOUT_DIRECTION_LTR
