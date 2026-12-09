extends Node3D
## Qo'shnim Qahhor aka 3D — asosiy sahna: uy, personajlar, o'yin mantig'i va interfeys.

const Props = preload("res://props.gd")
const FY := [0.0, 3.0]          # qavatlar balandligi (metr)
const WALKZ := 0.3              # personajlar yuradigan chiziq
const OBZ := -1.25              # jihozlar turadigan chuqurlik
const STX_B := 2.0              # zinaning pastki uchi (1-qavat)
const STX_T := 0.45             # zinaning yuqori uchi (2-qavat)
const STZ := 1.0                # zina joylashgan chuqurlik
const ROOMW := 3.2
const MAXX := 9.45
const SPD_P := 1.75

class Ent:
	var f := 0
	var x := 0.0
	var dir := 0
	var path: Array = []
	var cl = null

class GS:
	var T := 0.0
	var lives := 3
	var score := 0
	var on := false
	var pause := false
	var bell := 0.0
	var endT := -1.0

var LV: Array = []
var L: Dictionary = {}
var LI := 0
var OB: Dictionary = {}
var RT: Array = []
var PR: Array = []
var S: GS = null
var P := Ent.new()
var N := Ent.new()
var p_arr: Callable = Callable()
var p_busy = null
var p_hid := ""
var p_inv: Array = []
var p_safe := 0.0
var n_act = null
var n_pend = null
var n_ri := 0
var n_react = null
var n_det := 0.0
var best: Array = [0, 0, 0]
var anim_t := 0.0
var testing := false

var cam: Camera3D
var cam_yaw := 0.0
var cam_pitch := 0.14
var cam_dist := 12.9
var cam_target := Vector3(5.75, 2.6, 0.0)
var dragging := false
var pending_click = null

var obj_root: Node3D
var obj_nodes: Dictionary = {}
var pc: Dictionary = {}
var nc: Dictionary = {}

var lb_time: Label
var lb_pr: Label
var lb_score: Label
var lb_lives: Label
var lb_level: Label
var lb_n: Label
var pb_n: ProgressBar
var lb_msg: Label
var lb_inv: Label
var lb_list: RichTextLabel
var ov: Control
var ov_title: Label
var ov_text: RichTextLabel
var ov_btns: VBoxContainer
var flash: ColorRect

const ITEMS := {"sovun": "Sovun", "yelim": "Yelim", "qaychi": "Qaychi", "qalampir": "Qalampir", "kalit": "Gayka kalit"}
const KCOL := {"item": "8ef08a", "prank": "ffae6b", "hide": "9cc8ff", "look": "f3e0b5", "lure": "f3e0b5"}

func _init_levels() -> void:
	LV = [{
		"name": "Dam olish kuni",
		"desc": "Qahhor aka uxlab yotibdi. Uning dam olish kunini «unutilmas» qiling.",
		"time": 240.0, "spd": 1.0, "firstD": 18.0,
		"ob": {
			"shkaf": {"x": 0.75, "f": 1, "n": "Shkaf", "k": "hide"},
			"krovat": {"x": 2.05, "f": 1, "n": "Karavot", "k": "look", "t": "Qahhor akaning karavoti. U shu yerda xurrak otib uxlaydi."},
			"soat": {"x": 2.98, "f": 1, "n": "Budilnik", "k": "prank"},
			"sovun": {"x": 3.8, "f": 1, "n": "Sovun", "k": "item"},
			"dush": {"x": 5.5, "f": 1, "n": "Dush", "k": "prank"},
			"kitob": {"x": 7.0, "f": 1, "n": "Kitoblar", "k": "look", "t": "Qahhor aka bu yerda gazeta o'qiydi. Bu yerda pakost yo'q."},
			"yelim": {"x": 7.85, "f": 1, "n": "Yelim", "k": "item"},
			"qaychi": {"x": 8.45, "f": 1, "n": "Qaychi", "k": "item"},
			"parda": {"x": 9.15, "f": 1, "n": "Katta gul", "k": "hide", "s": "plant"},
			"zina": {"x": 2.25, "f": 0, "z": 0.95, "n": "Zina", "k": "prank"},
			"tv": {"x": 1.0, "f": 0, "n": "Televizor", "k": "prank"},
			"kreslo": {"x": 2.55, "f": 0, "n": "Kreslo", "k": "prank"},
			"qalampir": {"x": 3.75, "f": 0, "n": "Qalampir", "k": "item"},
			"qozon": {"x": 4.75, "f": 0, "n": "Qozon", "k": "prank"},
			"stol": {"x": 5.85, "f": 0, "n": "Stol tagi", "k": "hide"},
			"yashik": {"x": 6.95, "f": 0, "n": "Asbob qutisi", "k": "item", "item": "kalit"},
			"gul": {"x": 7.9, "f": 0, "n": "Gullar", "k": "look", "t": "Qahhor aka gullarini juda yaxshi ko'radi. Ularga tegmang."},
			"buta": {"x": 8.6, "f": 0, "n": "Buta", "k": "hide"},
			"qongiroq": {"x": 9.3, "f": 0, "n": "Qo'ng'iroq", "k": "lure", "s": "bell", "lx": 9.0, "lf": 0, "lt": "Kim bor?!", "lm": "Dzzzz! Qahhor aka eshikka kelyapti — tez yashiring yoki qoching!"},
		},
		"pr": [
			{"spot": "soat", "item": "", "trig": "sleep", "time": 2.0, "delay": 4.0, "h": "Shirin uyquni buzish", "set": "Budilnik 4 soniyadan keyin jiringlaydi — tez qoch!", "re": "JIRING! Kim qo'ydi buni?!"},
			{"spot": "dush", "item": "kalit", "trig": "shower", "time": 2.5, "delay": 1.0, "h": "Muzdek dush", "set": "Issiq suv jo'mragini buzdim.", "re": "Voy-dod! Muzdek suv!"},
			{"spot": "zina", "item": "sovun", "trig": "stairs", "time": 2.0, "delay": 1.0, "h": "Sirpanchiq zina", "set": "Zinaga sovun surtdim.", "re": "Voooy! Sirpanib ketdim!"},
			{"spot": "tv", "item": "qaychi", "trig": "tv", "time": 2.5, "delay": 1.0, "h": "Ishlamaydigan televizor", "set": "Televizor simini qirqdim.", "re": "Televizorga nima bo'ldi?!"},
			{"spot": "kreslo", "item": "yelim", "trig": "sit", "time": 2.5, "delay": 1.0, "h": "Yopishqoq kreslo", "set": "Kreslo o'rindig'iga yelim surtdim.", "re": "Yopishib qoldim! Shimim!"},
			{"spot": "qozon", "item": "qalampir", "trig": "eat", "time": 2.0, "delay": 1.0, "h": "Achchiq osh", "set": "Qozonga qalampir soldim.", "re": "Og'zim yonyapti! Suv!!!"},
		],
		"rt": [
			{"id": "sleep", "o": "krovat", "d": 12.0, "t": "Uxlayapti"},
			{"id": "shower", "o": "dush", "d": 8.0, "t": "Dush qabul qilyapti"},
			{"id": "read", "o": "kitob", "d": 8.0, "t": "Gazeta o'qiyapti"},
			{"id": "tv", "o": "tv", "d": 3.0, "t": "Televizorni yoqyapti"},
			{"id": "sit", "o": "kreslo", "d": 9.0, "t": "Kreslada televizor ko'ryapti"},
			{"id": "eat", "o": "qozon", "d": 8.0, "t": "Osh yeyapti"},
			{"id": "water", "o": "gul", "d": 7.0, "t": "Gullarga suv quyyapti"},
		],
	}]

# ---------------------------------------------------------------- ishga tushirish
func _ready() -> void:
	_init_levels()
	_load_save()
	_build_env()
	_build_house()
	obj_root = Node3D.new()
	add_child(obj_root)
	pc = _make_player()
	nc = _make_neigh()
	_build_ui()
	_load_level(0)
	_reset()
	_menu()
	# Ishlab chiquvchi uchun: QQ_AUTO=play — darhol boshlash, QQ_AUTO=test — avtomatik sinov.
	var auto := OS.get_environment("QQ_AUTO")
	if auto != "":
		_begin(0)
		if auto == "test":
			_selftest()

func _step(dt: float) -> void:
	S.T += dt
	if S.bell > 0.0:
		S.bell -= dt
	_up_p(dt)
	_up_n(dt)
	_detect(dt)
	if S.T >= L["time"] or (S.endT >= 0.0 and S.T >= S.endT):
		_end()

func _selftest() -> void:
	testing = true
	for safe in [true, false]:
		_begin(0)
		var idle := func():
			for i in 4000:
				if safe:
					p_safe = 999.0
				if not S.on or (P.path.is_empty() and p_busy == null):
					return
				_step(0.05)
		for p in PR:
			if not S.on:
				break
			if p["item"] != "":
				for id in OB:
					if OB[id]["k"] == "item" and OB[id].get("item", id) == p["item"]:
						_walk_to(OB[id]["f"], OB[id]["x"], _act.bind(id))
						idle.call()
			var o: Dictionary = OB[p["spot"]]
			_walk_to(o["f"], o["x"], _act.bind(p["spot"]))
			idle.call()
			if not safe:
				_walk_to(OB["buta"]["f"], OB["buta"]["x"], _act.bind("buta"))
				idle.call()
		for i in 6000:
			if not S.on:
				break
			if safe:
				p_safe = 999.0
			_step(0.05)
		print("SELFTEST safe=%s done=%d/%d score=%d lives=%d T=%d title=%s" % [safe, _done_count(), PR.size(), S.score, S.lives, int(S.T), ov_title.text])
	get_tree().quit()

func _load_save() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://save.cfg") == OK:
		for i in 3:
			best[i] = int(cf.get_value("best", "l%d" % i, 0))

func _save() -> void:
	var cf := ConfigFile.new()
	for i in 3:
		cf.set_value("best", "l%d" % i, best[i])
	cf.save("user://save.cfg")

# ---------------------------------------------------------------- muhit va kamera
func _build_env() -> void:
	var env := Environment.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("3f7fd0")
	sm.sky_horizon_color = Color("c4e6f7")
	sm.ground_horizon_color = Color("a9c98a")
	sm.ground_bottom_color = Color("4f7a35")
	var sky := Sky.new()
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.ssao_radius = 0.7
	env.glow_enabled = true
	env.glow_intensity = 0.35
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 24, 0)
	sun.light_energy = 1.3
	sun.light_color = Color("fff1d8")
	sun.shadow_enabled = true
	add_child(sun)
	cam = Camera3D.new()
	cam.fov = 46.0
	add_child(cam)
	_upd_cam()

func _upd_cam() -> void:
	var off := Vector3(sin(cam_yaw) * cos(cam_pitch), sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch)) * cam_dist
	cam.position = cam_target + off
	cam.look_at(cam_target, Vector3.UP)

# ---------------------------------------------------------------- uy
func _floor_col(f: int, size: Vector3, pos: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	sb.add_child(cs)
	sb.position = pos
	sb.set_meta("floor", f)
	add_child(sb)

func _window(h: Node3D, x: float, y: float) -> void:
	Props.bx(h, Vector3(1.05, 0.95, 0.06), Vector3(x, y, -1.97), "fbf8f2", 0.4)
	Props.bx(h, Vector3(0.9, 0.8, 0.02), Vector3(x, y, -1.93), "bfe6fb", 0.1, 0.0)
	var g: MeshInstance3D = Props.bx(h, Vector3(0.9, 0.8, 0.01), Vector3(x, y, -1.925), "d8f1ff", 0.05)
	g.material_override = Props.mat("cfeeff", 0.05, 0.0, 0.5)
	Props.bx(h, Vector3(0.04, 0.8, 0.03), Vector3(x, y, -1.91), "fbf8f2", 0.4)
	Props.bx(h, Vector3(0.9, 0.04, 0.03), Vector3(x, y, -1.91), "fbf8f2", 0.4)
	Props.bx(h, Vector3(1.2, 0.05, 0.14), Vector3(x, y - 0.5, -1.9), "f0ebe0", 0.4)
	for s in [-1, 1]:
		Props.bx(h, Vector3(0.26, 1.15, 0.04), Vector3(x + s * 0.62, y + 0.02, -1.88), "b83c3c", 0.95)
	Props.cy(h, 0.015, 0.015, 1.6, Vector3(x, y + 0.6, -1.86), "8a6a3a", 0.4, 0.5, Vector3(0, 0, 90))

func _lamp(h: Node3D, x: float, ceil_y: float) -> void:
	Props.cy(h, 0.006, 0.006, 0.4, Vector3(x, ceil_y - 0.2, 0.0), "333333")
	Props.cy(h, 0.05, 0.2, 0.14, Vector3(x, ceil_y - 0.45, 0.0), "e9d7b0", 0.5)
	var b: MeshInstance3D = Props.sp(h, 0.06, Vector3(x, ceil_y - 0.53, 0.0), "fff3c8")
	b.material_override = Props.mat("fff3c8", 0.3, 0.0, 3.0)
	var ol := OmniLight3D.new()
	ol.position = Vector3(x, ceil_y - 0.7, 0.4)
	ol.omni_range = 4.5
	ol.light_energy = 0.9
	ol.light_color = Color("ffe0b0")
	h.add_child(ol)

func _build_house() -> void:
	var h := Node3D.new()
	add_child(h)
	# yer, yo'lak, tepaliklar, daraxtlar
	Props.bx(h, Vector3(60, 0.2, 40), Vector3(4.8, -0.12, -6), "5f9a3c", 1.0)
	Props.bx(h, Vector3(14, 0.03, 1.3), Vector3(4.8, -0.005, 2.9), "cfc7b8", 0.95)
	for e in [[-8.0, -22.0, 9.0], [6.0, -26.0, 12.0], [20.0, -22.0, 9.0]]:
		Props.sp(h, e[2], Vector3(e[0], -4.0, e[1]), "6fae4a", Vector3(1.6, 0.8, 1.0), 1.0)
	for tx in [-2.6, 12.4]:
		Props.cy(h, 0.15, 0.2, 2.2, Vector3(tx, 1.1, -2.5), "6b4a2a", 0.9)
		Props.sp(h, 1.2, Vector3(tx, 2.9, -2.5), "3f8f3a", Vector3(1, 1.1, 1), 0.9)
		Props.sp(h, 0.8, Vector3(tx + 0.6, 2.4, -2.0), "4ea345", Vector3.ONE, 0.9)
	# pollar
	Props.bx(h, Vector3(6.4, 0.1, 4.0), Vector3(3.2, -0.05, 0), "a8743f", 0.55)
	for i in 16:
		Props.bx(h, Vector3(0.02, 0.101, 4.0), Vector3(0.4 * i, -0.049, 0), "8a5a30", 0.7)
	for i in 8:
		for j in 5:
			if (i + j) % 2 == 0:
				Props.bx(h, Vector3(0.4, 0.004, 0.8), Vector3(3.4 + i * 0.4, 0.002, -1.6 + j * 0.8), "f6f2ea", 0.3)
	Props.bx(h, Vector3(3.2, 0.1, 4.0), Vector3(8.0, -0.05, 0), "6fb84b", 1.0)
	for e in [[7.0, 0.5], [7.8, 0.2], [8.6, 0.6], [9.3, 0.3]]:
		Props.cy(h, 0.22, 0.24, 0.03, Vector3(e[0], 0.01, e[1]), "cfc7b8", 0.95)
	_floor_col(0, Vector3(9.6, 0.1, 4.0), Vector3(4.8, -0.05, 0))
	# 2-qavat poli (zina uchun teshik bilan)
	for pz in [[0.0, 9.6, -2.0, 0.55], [0.0, 0.45, 0.55, 2.0], [2.1, 9.6, 0.55, 2.0], [0.45, 2.1, 1.45, 2.0]]:
		var size := Vector3(pz[1] - pz[0], 0.2, pz[3] - pz[2])
		var pos := Vector3((pz[0] + pz[1]) / 2.0, 2.9, (pz[2] + pz[3]) / 2.0)
		Props.bx(h, size, pos, "a8743f", 0.55)
		_floor_col(1, size, pos)
	Props.bx(h, Vector3(3.2, 0.005, 4.0), Vector3(4.8, 3.003, 0), "b9c8cf", 0.45)
	Props.bx(h, Vector3(9.7, 0.06, 0.06), Vector3(4.8, 2.82, 2.0), "6b4527", 0.6)
	# devorlar
	var cols := [["f1d98c", "f4c3a5", ""], ["ebc9a6", "c9e6ec", "d6c5e6"]]
	for f in 2:
		var hh := 2.8 if f == 0 else 2.9
		var y0: float = FY[f] if f == 0 else 3.0
		for c in 3:
			var col: String = cols[f][c]
			if col == "":
				continue
			Props.bx(h, Vector3(3.2, hh, 0.1), Vector3(c * ROOMW + 1.6, y0 + hh / 2.0, -2.05), col, 0.9)
			Props.bx(h, Vector3(3.2, 0.12, 0.03), Vector3(c * ROOMW + 1.6, y0 + 0.06, -1.99), "6b4527", 0.6)
			_lamp(h, c * ROOMW + 1.6, y0 + hh)
		Props.bx(h, Vector3(0.12, hh, 4.0), Vector3(-0.06, y0 + hh / 2.0, 0), cols[f][0], 0.9)
	Props.bx(h, Vector3(0.12, 2.9, 4.0), Vector3(9.66, 4.45, 0), "d6c5e6", 0.9)
	for f in 2:
		var hh2 := 2.8 if f == 0 else 2.9
		var y02 := 0.0 if f == 0 else 3.0
		for c in [1, 2]:
			var outer: bool = f == 0 and c == 2
			var wc := "c98a5a" if outer else "e8dcc6"
			Props.bx(h, Vector3(0.12, hh2, 1.55), Vector3(c * ROOMW, y02 + hh2 / 2.0, -1.225), wc, 0.9)
			Props.bx(h, Vector3(0.12, 0.5, 0.9), Vector3(c * ROOMW, y02 + hh2 - 0.25, 0.0), wc, 0.9)
			Props.bx(h, Vector3(0.16, hh2 - 0.5, 0.08), Vector3(c * ROOMW, y02 + (hh2 - 0.5) / 2.0, -0.45), "8f5a2e", 0.55)
	_window(h, 2.2, 4.7)
	_window(h, 8.2, 4.7)
	_window(h, 1.6, 1.75)
	_window(h, 4.0, 1.75)
	# shift va tom
	Props.bx(h, Vector3(9.8, 0.1, 4.2), Vector3(4.8, 5.95, 0), "efe6d6", 0.8)
	for s in [-1, 1]:
		var r: MeshInstance3D = Props.bx(h, Vector3(10.4, 0.16, 2.95), Vector3(4.8, 6.6, s * 1.2), "a8402a", 0.75)
		r.rotation_degrees = Vector3(s * 34, 0, 0)
	Props.bx(h, Vector3(0.5, 1.2, 0.5), Vector3(7.6, 7.3, -0.7), "9c4a32", 0.9)
	# hovli: panjara va qo'ng'iroq yonidagi darvoza ustuni
	for i in 11:
		Props.bx(h, Vector3(0.12, 1.0, 0.04), Vector3(6.55 + i * 0.3, 0.5, -1.9), "f4efe2", 0.7)
		Props.bx(h, Vector3(0.12, 0.08, 0.042), Vector3(6.55 + i * 0.3, 1.02, -1.9), "f4efe2", 0.7, 0.0, Vector3(0, 0, 45))
	for y in [0.3, 0.75]:
		Props.bx(h, Vector3(3.2, 0.07, 0.03), Vector3(8.0, y, -1.93), "e2dccb", 0.7)
	# zina
	var run := (STX_B - STX_T) / 12.0
	for i in 12:
		var sx := STX_B - (float(i) + 0.5) * run
		var yt := float(i + 1) * 0.25
		Props.bx(h, Vector3(run + 0.02, 0.06, 0.8), Vector3(sx, yt - 0.03, STZ), "c08a55", 0.5)
		Props.bx(h, Vector3(0.03, 0.25, 0.8), Vector3(sx + run / 2.0, yt - 0.125, STZ), "8f5a2e", 0.6)
	var ln := sqrt(pow(STX_B - STX_T, 2) + 9.0)
	var ang := rad_to_deg(atan2(3.0, STX_B - STX_T))
	for s in [-1, 1]:
		Props.bx(h, Vector3(ln, 0.12, 0.05), Vector3((STX_B + STX_T) / 2.0, 1.45, STZ + s * 0.42), "6b4527", 0.6, 0.0, Vector3(0, 0, -ang))
	Props.bx(h, Vector3(ln, 0.05, 0.05), Vector3((STX_B + STX_T) / 2.0, 2.35, STZ + 0.42), "6b4527", 0.5, 0.0, Vector3(0, 0, -ang))
	for i in 5:
		var t := float(i) / 4.0
		var px := lerpf(STX_B - 0.05, STX_T + 0.05, t)
		Props.cy(h, 0.02, 0.02, 0.9, Vector3(px, t * 3.0 + 0.45, STZ + 0.42), "6b4527", 0.5)
	# xona nomlari
	var names := [["Mehmonxona", "Oshxona", "Hovli"], ["Yotoqxona", "Hammom", "Kutubxona"]]
	for f in 2:
		for c in 3:
			var lb := Label3D.new()
			lb.text = names[f][c]
			lb.font_size = 56
			lb.pixel_size = 0.004
			lb.outline_size = 0
			lb.modulate = Color(0.2, 0.13, 0.06, 0.55)
			lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			lb.position = Vector3(c * ROOMW + 0.25 + (1.8 if f == 0 and c == 0 else 0.0), FY[f] + 2.55 if f == 0 else 5.6, -1.95)
			h.add_child(lb)

# ---------------------------------------------------------------- jihozlar
func _spawn_objects() -> void:
	for ch in obj_root.get_children():
		ch.queue_free()
	obj_nodes.clear()
	for id in OB:
		var o: Dictionary = OB[id]
		var res: Array = Props.build(o.get("s", id))
		var node: Node3D = res[0]
		var dims: Vector3 = res[1]
		node.position = Vector3(o["x"], FY[o["f"]], o.get("z", OBZ))
		obj_root.add_child(node)
		var sb := StaticBody3D.new()
		sb.collision_layer = 2
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = dims + Vector3(0.1, 0.15, 0.5)
		cs.shape = bs
		cs.position = Vector3(0, dims.y / 2.0, 0.2)
		sb.add_child(cs)
		sb.set_meta("id", id)
		node.add_child(sb)
		var lb := Label3D.new()
		lb.text = o["n"]
		lb.font_size = 40
		lb.pixel_size = 0.0045
		lb.outline_size = 12
		lb.modulate = Color(KCOL[o["k"]])
		lb.outline_modulate = Color(0.12, 0.08, 0.04)
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.no_depth_test = true
		lb.position = Vector3(0, dims.y + 0.2, 0.15)
		node.add_child(lb)
		obj_nodes[id] = {"node": node, "label": lb, "body": sb, "dims": dims}

# ---------------------------------------------------------------- personajlar
func _pivot(parent: Node3D, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	return n

func _bubble(parent: Node3D, y: float) -> Label3D:
	var b := Label3D.new()
	b.font_size = 44
	b.pixel_size = 0.0045
	b.outline_size = 14
	b.modulate = Color(0.12, 0.08, 0.04)
	b.outline_modulate = Color(1, 1, 1)
	b.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	b.no_depth_test = true
	b.position = Vector3(0, y, 0)
	parent.add_child(b)
	return b

func _make_player() -> Dictionary:
	var r := Node3D.new()
	add_child(r)
	var body := _pivot(r, Vector3.ZERO)
	var legs := []
	for s in [-1, 1]:
		var lp := _pivot(body, Vector3(s * 0.1, 0.9, 0))
		Props.cp(lp, 0.075, 0.9, Vector3(0, -0.44, 0), "34558a", Vector3.ZERO, 0.85)
		Props.bx(lp, Vector3(0.13, 0.09, 0.27), Vector3(0, -0.86, 0.05), "f4f4f4", 0.5)
		Props.bx(lp, Vector3(0.135, 0.03, 0.275), Vector3(0, -0.895, 0.05), "c0392b", 0.6)
		legs.append(lp)
	var torso: MeshInstance3D = Props.cp(body, 0.2, 0.72, Vector3(0, 1.22, 0), "2f7bd8", Vector3.ZERO, 0.9)
	torso.scale = Vector3(1.1, 1, 0.8)
	Props.bx(body, Vector3(0.42, 0.08, 0.3), Vector3(0, 0.93, 0), "1d4f99", 0.9)
	Props.tor(body, 0.06, 0.13, Vector3(0, 1.52, -0.02), "1d4f99", Vector3.ZERO, 0.9)
	Props.cy(body, 0.008, 0.008, 0.16, Vector3(-0.04, 1.4, 0.17), "eeeeee", 0.5)
	Props.cy(body, 0.008, 0.008, 0.16, Vector3(0.04, 1.4, 0.17), "eeeeee", 0.5)
	var arms := []
	for s in [-1, 1]:
		var ap := _pivot(body, Vector3(s * 0.27, 1.44, 0))
		Props.cp(ap, 0.062, 0.62, Vector3(0, -0.29, 0), "2f7bd8", Vector3.ZERO, 0.9)
		Props.sp(ap, 0.066, Vector3(0, -0.62, 0), "f0b48a", Vector3.ONE, 0.6)
		arms.append(ap)
	Props.cy(body, 0.06, 0.07, 0.12, Vector3(0, 1.6, 0), "e8a77c", 0.7)
	var head := _pivot(body, Vector3(0, 1.75, 0))
	Props.sp(head, 0.16, Vector3.ZERO, "f0b48a", Vector3(1, 1.05, 1), 0.65)
	Props.sp(head, 0.163, Vector3(0, 0.0, -0.035), "4a2c14", Vector3(1.0, 0.95, 1.0), 0.9)
	Props.sp(head, 0.17, Vector3(0, 0.06, 0), "d63a2c", Vector3(1, 0.62, 1), 0.6)
	Props.bx(head, Vector3(0.22, 0.02, 0.17), Vector3(0, 0.075, 0.2), "a8231a", 0.6)
	for s in [-1, 1]:
		Props.sp(head, 0.028, Vector3(s * 0.06, 0.0, 0.14), "ffffff", Vector3.ONE, 0.2)
		Props.sp(head, 0.016, Vector3(s * 0.06, 0.0, 0.166), "2a1a0e", Vector3.ONE, 0.2)
		Props.bx(head, Vector3(0.06, 0.012, 0.02), Vector3(s * 0.06, 0.05, 0.15), "4a2c14")
		Props.sp(head, 0.035, Vector3(s * 0.16, 0.0, 0.0), "e39a6e", Vector3(0.6, 1, 1), 0.6)
	Props.sp(head, 0.028, Vector3(0, -0.035, 0.165), "e9a47a", Vector3.ONE, 0.5)
	Props.bx(head, Vector3(0.07, 0.012, 0.012), Vector3(0.01, -0.09, 0.148), "8a3b22", 0.6, 0.0, Vector3(0, 0, 8))
	var bar := _bubble(r, 2.15)
	var bub := _bubble(r, 2.35)
	return {"root": r, "body": body, "legs": legs, "arms": arms, "head": head, "bar": bar, "bub": bub}

func _make_neigh() -> Dictionary:
	var skin := "d9916a"
	var r := Node3D.new()
	add_child(r)
	var body := _pivot(r, Vector3.ZERO)
	var legs := []
	for s in [-1, 1]:
		var lp := _pivot(body, Vector3(s * 0.14, 0.86, 0))
		Props.cp(lp, 0.085, 0.84, Vector3(0, -0.42, 0), skin, Vector3.ZERO, 0.7)
		Props.cy(lp, 0.14, 0.13, 0.32, Vector3(0, -0.1, 0), "6b7a3e", 0.95)
		Props.bx(lp, Vector3(0.16, 0.05, 0.3), Vector3(0, -0.84, 0.05), "2f5d9e", 0.6)
		legs.append(lp)
	Props.bx(body, Vector3(0.58, 0.26, 0.38), Vector3(0, 0.92, 0), "6b7a3e", 0.95)
	var tr: MeshInstance3D = Props.cp(body, 0.28, 0.82, Vector3(0, 1.38, 0), skin, Vector3.ZERO, 0.7)
	tr.scale = Vector3(1.15, 1, 0.85)
	var tank: MeshInstance3D = Props.cy(body, 0.28, 0.34, 0.62, Vector3(0, 1.24, 0), "f5f2ea", 0.95)
	tank.scale = Vector3(1.1, 1, 0.9)
	Props.sp(body, 0.32, Vector3(0, 1.1, 0.1), "f8f6f0", Vector3(1, 0.9, 0.95), 0.95)
	for s in [-1, 1]:
		Props.bx(body, Vector3(0.07, 0.24, 0.05), Vector3(s * 0.15, 1.62, 0.18), "f5f2ea", 0.95)
	Props.sp(body, 0.04, Vector3(-0.08, 1.2, 0.39), "c9a26a", Vector3(1, 1, 0.3), 0.9)
	Props.sp(body, 0.03, Vector3(0.1, 1.02, 0.4), "c9a26a", Vector3(1, 1, 0.3), 0.9)
	var arms := []
	for s in [-1, 1]:
		var ap := _pivot(body, Vector3(s * 0.39, 1.58, 0))
		Props.cp(ap, 0.09, 0.7, Vector3(0, -0.33, 0), skin, Vector3.ZERO, 0.7)
		Props.sp(ap, 0.097, Vector3(0, -0.69, 0), skin, Vector3.ONE, 0.7)
		arms.append(ap)
	Props.cy(body, 0.12, 0.15, 0.16, Vector3(0, 1.77, 0), skin, 0.7)
	var head := _pivot(body, Vector3(0, 2.02, 0))
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color(skin)
	hm.roughness = 0.55
	var hmesh: MeshInstance3D = Props.sp(head, 0.22, Vector3.ZERO, skin, Vector3(1, 1.02, 0.98))
	hmesh.material_override = hm
	for s in [-1, 1]:
		Props.sp(head, 0.075, Vector3(s * 0.19, -0.03, -0.05), "3b3330", Vector3(0.6, 1.2, 1.1), 0.95)
		Props.sp(head, 0.047, Vector3(s * 0.215, 0.0, 0.0), "c97f57", Vector3(0.5, 1, 1), 0.6)
	var eyes := _pivot(head, Vector3(0, 0.03, 0.185))
	for s in [-1, 1]:
		Props.sp(eyes, 0.033, Vector3(s * 0.075, 0, 0), "ffffff", Vector3.ONE, 0.2)
		Props.sp(eyes, 0.019, Vector3(s * 0.075, 0, 0.026), "1b120c", Vector3.ONE, 0.2)
	var brow: MeshInstance3D = Props.bx(head, Vector3(0.27, 0.045, 0.05), Vector3(0, 0.1, 0.19), "231a16", 0.9)
	Props.sp(head, 0.062, Vector3(0, -0.04, 0.225), "d58a62", Vector3.ONE, 0.5)
	Props.cp(head, 0.036, 0.26, Vector3(0, -0.115, 0.2), "231a16", Vector3(0, 0, 90), 0.95)
	var mouth: MeshInstance3D = Props.sp(head, 0.045, Vector3(0, -0.175, 0.185), "4a0e08", Vector3(1.3, 1, 0.6), 0.6)
	mouth.visible = false
	var bub := _bubble(r, 2.6)
	return {"root": r, "body": body, "legs": legs, "arms": arms, "head": head, "eyes": eyes, "brow": brow, "mouth": mouth, "hm": hm, "bub": bub}

func _anim(d: Dictionary, moving: bool, working: bool, facing: int, dt: float) -> void:
	var sw := sin(anim_t * 9.0) * 0.55 if moving else 0.0
	d["legs"][0].rotation.x = sw
	d["legs"][1].rotation.x = -sw
	d["arms"][0].rotation.x = -sw
	d["arms"][1].rotation.x = sw
	if working:
		d["arms"][1].rotation.x = -1.3 + sin(anim_t * 14.0) * 0.35
		d["arms"][0].rotation.x = -0.9 + sin(anim_t * 14.0 + 1.5) * 0.3
	var body: Node3D = d["body"]
	body.position.y = absf(sin(anim_t * 9.0)) * 0.04 if moving else 0.0
	var target := 0.0
	if facing != 0:
		target = PI / 2.0 * facing
	body.rotation.y = lerp_angle(body.rotation.y, target, minf(1.0, dt * 10.0))

# ---------------------------------------------------------------- interfeys
func _mk_label(parent: Node, txt: String, size := 18, col := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _mk_button(parent: Node, txt: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_size_override("font_size", 18)
	b.custom_minimum_size = Vector2(0, 40)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _panel_style(alpha := 0.82) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.11, 0.06, alpha)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(12)
	sb.border_color = Color(0.55, 0.38, 0.2)
	sb.set_border_width_all(2)
	return sb

func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	var gold := Color("ffb35c")
	# yuqori panel
	var top := PanelContainer.new()
	top.add_theme_stylebox_override("panel", _panel_style())
	top.position = Vector2(12, 12)
	root.add_child(top)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	top.add_child(hb)
	var tv := VBoxContainer.new()
	hb.add_child(tv)
	_mk_label(tv, "Qo'shnim Qahhor aka", 22, Color("fff1d8"))
	lb_level = _mk_label(tv, "", 14, Color("d8c4a0"))
	lb_time = _mk_label(hb, "Vaqt 4:00", 20, gold)
	lb_pr = _mk_label(hb, "Pakost 0/6", 20, gold)
	lb_score = _mk_label(hb, "Baho 0%", 20, gold)
	lb_lives = _mk_label(hb, "Jon: 3", 20, Color("ff7a6a"))
	_mk_button(hb, "Pauza", _toggle_pause)
	_mk_button(hb, "Seriyalar", _menu)
	# pastki panel
	var bot := PanelContainer.new()
	bot.add_theme_stylebox_override("panel", _panel_style())
	bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot.offset_left = 12
	bot.offset_right = -340
	bot.offset_top = -118
	bot.offset_bottom = -12
	root.add_child(bot)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 24)
	bot.add_child(bh)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(left)
	lb_n = _mk_label(left, "Qahhor aka: Uxlayapti", 19, Color("fff1d8"))
	pb_n = ProgressBar.new()
	pb_n.show_percentage = false
	pb_n.custom_minimum_size = Vector2(0, 10)
	pb_n.max_value = 1.0
	left.add_child(pb_n)
	lb_msg = _mk_label(left, "", 18, Color("ffe6b8"))
	lb_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mk_label(left, "Sichqoncha: chap tugma — borish · o'ng tugma bilan sudrash yoki ← → — aylantirish · g'ildirak — yaqinlashtirish", 13, Color("bba98a"))
	var side := PanelContainer.new()
	side.add_theme_stylebox_override("panel", _panel_style())
	side.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	side.offset_left = -316
	side.offset_right = -12
	side.offset_top = 104
	side.offset_bottom = 104
	root.add_child(side)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 10)
	side.add_child(right)
	lb_inv = _mk_label(right, "Cho'ntak: bo'sh", 18, Color("8ef08a"))
	lb_inv.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lb_list = RichTextLabel.new()
	lb_list.bbcode_enabled = true
	lb_list.fit_content = true
	lb_list.scroll_active = false
	lb_list.add_theme_font_size_override("normal_font_size", 15)
	lb_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(lb_list)
	# qizil chaqnash
	flash = ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(0.9, 0.3, 0.1, 0.0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(flash)
	# menyu oynasi
	ov = ColorRect.new()
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	(ov as ColorRect).color = Color(0.06, 0.04, 0.02, 0.6)
	root.add_child(ov)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(cc)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel_style(0.96))
	card.custom_minimum_size = Vector2(600, 0)
	cc.add_child(card)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	card.add_child(cv)
	ov_title = _mk_label(cv, "", 32, Color("fff1d8"))
	ov_text = RichTextLabel.new()
	ov_text.bbcode_enabled = true
	ov_text.fit_content = true
	ov_text.scroll_active = false
	ov_text.custom_minimum_size = Vector2(576, 0)
	ov_text.add_theme_font_size_override("normal_font_size", 17)
	ov_text.add_theme_font_size_override("bold_font_size", 17)
	cv.add_child(ov_text)
	ov_btns = VBoxContainer.new()
	ov_btns.add_theme_constant_override("separation", 8)
	cv.add_child(ov_btns)

func _show(title: String, text: String, btns: Array) -> void:
	ov_title.text = title
	ov_text.text = text
	for c in ov_btns.get_children():
		c.queue_free()
	for b in btns:
		var bt := _mk_button(ov_btns, b[0], b[1])
		if b.size() > 2 and b[2]:
			bt.disabled = true
	ov.visible = true

func _msg(t: String) -> void:
	lb_msg.text = t

# ---------------------------------------------------------------- seriya va holat
func _load_level(i: int) -> void:
	LI = i
	L = LV[i]
	OB = L["ob"].duplicate(true)
	RT = L["rt"]
	lb_level.text = "%d-seriya: «%s»" % [i + 1, L["name"]]
	_spawn_objects()

func _reset() -> void:
	PR = []
	for p in L["pr"]:
		var q: Dictionary = p.duplicate()
		q["armed"] = false
		q["done"] = false
		q["at"] = 0.0
		PR.append(q)
	S = GS.new()
	P = Ent.new()
	P.f = 0
	P.x = MAXX
	P.dir = -1
	p_arr = Callable()
	p_busy = null
	p_hid = ""
	p_inv = []
	p_safe = 0.0
	var r0: Dictionary = RT[0]
	var o0: Dictionary = OB[r0["o"]]
	N = Ent.new()
	N.f = o0["f"]
	N.x = o0["x"]
	n_act = {"id": r0["id"], "d": L["firstD"], "t": r0["t"], "el": 0.0}
	n_pend = null
	n_ri = 0
	n_react = null
	n_det = 0.0
	for id in OB:
		OB[id]["taken"] = false
		obj_nodes[id]["node"].visible = true
		obj_nodes[id]["body"].collision_layer = 2
	_msg(L["desc"] + " Tez ishga kirishing!")

func _live() -> bool:
	return S != null and S.on and not S.pause

func _route(e: Ent, f: int, x: float) -> Array:
	var p := []
	var cf := e.f
	if e.cl != null:
		p.append(e.cl)
		cf = e.cl["f"]
	if cf != f:
		p.append({"t": "w", "x": STX_B if cf == 0 else STX_T})
		p.append({"t": "c", "f": f})
	p.append({"t": "w", "x": x})
	return p

func _move(e: Ent, dt: float, spd: float, ct: float, is_n: bool) -> void:
	if e.path.is_empty():
		return
	var s: Dictionary = e.path[0]
	if s["t"] == "w":
		var d: float = s["x"] - e.x
		var m := spd * dt
		if absf(d) <= m:
			e.x = s["x"]
			e.path.pop_front()
		else:
			e.x += signf(d) * m
			e.dir = int(signf(d))
	else:
		if not s.has("p"):
			s["p"] = 0.0
			s["from"] = e.f
			if is_n and _stairs_hit():
				return
		e.cl = s
		s["p"] += dt / ct
		e.dir = -1 if s["f"] == 1 else 1
		if s["p"] >= 1.0:
			e.f = s["f"]
			e.cl = null
			e.x = STX_B if e.f == 0 else STX_T
			e.path.pop_front()

func _pos_of(e: Ent) -> Vector3:
	if e.cl != null:
		var s: Dictionary = e.cl
		var t := minf(1.0, s["p"])
		var x0: float = STX_B if s["from"] == 0 else STX_T
		var x1: float = STX_B if s["f"] == 0 else STX_T
		return Vector3(lerpf(x0, x1, t), lerpf(FY[s["from"]], FY[s["f"]], t), WALKZ + (STZ - WALKZ) * sin(PI * t))
	return Vector3(e.x, FY[e.f], WALKZ)

func _room(e: Ent) -> int:
	if e.cl != null:
		return -1
	return e.f * 3 + mini(2, int(floor(e.x / ROOMW)))

func _go(i: int) -> void:
	n_ri = posmod(i, RT.size())
	var r: Dictionary = RT[n_ri]
	var o: Dictionary = OB[r["o"]]
	N.path = _route(N, o["f"], o["x"])
	n_pend = {"id": r["id"], "d": r["d"], "t": r["t"]}
	n_act = null

func _lure_obj() -> Dictionary:
	for id in OB:
		if OB[id]["k"] == "lure":
			return OB[id]
	return {}

func _lure() -> void:
	var o := _lure_obj()
	n_act = null
	N.path = _route(N, o["lf"], o["lx"])
	n_pend = {"id": "lure", "d": 5.0, "t": "Kim bezovta qilyapti, deb qidiryapti"}

func _stairs_hit() -> bool:
	for p in PR:
		if p["trig"] == "stairs" and p["armed"] and not p["done"] and S.T - p["at"] >= p["delay"]:
			_fire(p)
			return true
	return false

func _done_count() -> int:
	var n := 0
	for q in PR:
		if q["done"]:
			n += 1
	return n

func _fire(p: Dictionary) -> void:
	p["done"] = true
	p["armed"] = false
	n_act = null
	n_react = {"el": 0.0, "d": 3.2, "t": p["re"], "c": false}
	var n := _done_count()
	S.score = int(round(float(n) / PR.size() * 100.0))
	_pop("+%d%%" % int(round(100.0 / PR.size())), _pos_of(N) + Vector3(0, 2.8, 0))
	_msg("Pakost ishladi: " + p["h"] + "!")
	if n == PR.size():
		S.endT = S.T + 3.5

func _caught() -> void:
	n_det = 0.0
	S.lives -= 1
	n_react = {"el": 0.0, "d": 2.2, "t": "Qo'lga tushding, bezori!", "c": true}
	flash.color.a = 0.45
	create_tween().tween_property(flash, "color:a", 0.0, 0.6)
	P.path = []
	P.cl = null
	P.f = 0
	P.x = MAXX
	p_busy = null
	p_arr = Callable()
	p_hid = ""
	p_safe = 4.0
	if S.lives > 0:
		_msg("Qahhor aka sizni ushlab, hovliga uloqtirdi! %d ta jon qoldi." % S.lives)
	else:
		_msg("Jonlar tugadi…")
		S.endT = S.T + 0.9

func _pop(t: String, pos: Vector3) -> void:
	var l := Label3D.new()
	l.text = t
	l.font_size = 72
	l.pixel_size = 0.005
	l.outline_size = 16
	l.modulate = Color("ffd23a")
	l.outline_modulate = Color("7a2a10")
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.position = pos
	add_child(l)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", pos.y + 1.0, 1.4)
	tw.tween_property(l, "modulate:a", 0.0, 1.4)
	tw.chain().tween_callback(l.queue_free)

# ---------------------------------------------------------------- harakatlar
func _act(id: String) -> void:
	var o: Dictionary = OB[id]
	match o["k"]:
		"item":
			var it: String = o.get("item", id)
			var fn_take := func():
				o["taken"] = true
				obj_nodes[id]["node"].visible = false
				obj_nodes[id]["body"].collision_layer = 0
				p_inv.append(it)
				_msg(ITEMS[it] + " cho'ntakka solindi.")
			p_busy = {"el": 0.0, "d": 0.7, "fn": fn_take}
			return
		"hide":
			p_hid = id
			_msg(o["n"] + " ortiga yashirindingiz. Chiqish uchun boshqa joyni bosing.")
			return
		"look":
			_msg(o["t"])
			return
		"lure":
			if S.bell > 0.0:
				_msg("%s ni yana %d soniyadan keyin ishlatish mumkin." % [o["n"], int(ceil(S.bell))])
				return
			if n_react != null:
				_msg("Hozir u band, keyinroq urinib ko'ring.")
				return
			var fn_ring := func():
				S.bell = 25.0
				_lure()
				_msg(o["lm"])
			p_busy = {"el": 0.0, "d": 0.5, "fn": fn_ring}
			return
	var p: Dictionary = {}
	for q in PR:
		if q["spot"] == id:
			p = q
	if p.is_empty():
		return
	if p["done"]:
		_msg("Bu pakost allaqachon ishlagan.")
		return
	if p["armed"]:
		_msg("Tuzoq tayyor. Endi qo'shnini kuting.")
		return
	if p["item"] != "" and not p_inv.has(p["item"]):
		_msg("Buning uchun avval «%s» topish kerak." % ITEMS[p["item"]])
		return
	var fn_arm := func():
		p["armed"] = true
		p["at"] = S.T
		if p["item"] != "":
			p_inv.erase(p["item"])
		_msg(p["set"])
	p_busy = {"el": 0.0, "d": p["time"], "fn": fn_arm}

func _walk_to(f: int, x: float, cb: Callable) -> void:
	p_hid = ""
	p_busy = null
	P.path = _route(P, f, clampf(x, 0.2, MAXX))
	p_arr = cb

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			pending_click = mb.position
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			dragging = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			cam_dist = maxf(5.5, cam_dist - 0.5)
			_upd_cam()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			cam_dist = minf(16.0, cam_dist + 0.5)
			_upd_cam()
	elif ev is InputEventMouseMotion and dragging:
		var mm := ev as InputEventMouseMotion
		cam_yaw = clampf(cam_yaw - mm.relative.x * 0.005, -0.75, 0.75)
		cam_pitch = clampf(cam_pitch + mm.relative.y * 0.004, -0.05, 0.65)
		_upd_cam()
	elif ev is InputEventPanGesture:
		var pg := ev as InputEventPanGesture
		cam_yaw = clampf(cam_yaw - pg.delta.x * 0.02, -0.75, 0.75)
		cam_pitch = clampf(cam_pitch + pg.delta.y * 0.015, -0.05, 0.65)
		_upd_cam()
	elif ev is InputEventMagnifyGesture:
		cam_dist = clampf(cam_dist / (ev as InputEventMagnifyGesture).factor, 5.5, 16.0)
		_upd_cam()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_P or k == KEY_ESCAPE:
			_toggle_pause()
		elif k == KEY_LEFT:
			cam_yaw = clampf(cam_yaw + 0.1, -0.75, 0.75)
			_upd_cam()
		elif k == KEY_RIGHT:
			cam_yaw = clampf(cam_yaw - 0.1, -0.75, 0.75)
			_upd_cam()

func _physics_process(_dt: float) -> void:
	if pending_click == null:
		return
	var pos: Vector2 = pending_click
	pending_click = null
	if not _live():
		return
	var from := cam.project_ray_origin(pos)
	var to := from + cam.project_ray_normal(pos) * 100.0
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, to, 2)
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		var id: String = hit["collider"].get_meta("id")
		var o: Dictionary = OB[id]
		if o.get("taken", false):
			return
		_walk_to(o["f"], o["x"], _act.bind(id))
		return
	q.collision_mask = 1
	hit = space.intersect_ray(q)
	if not hit.is_empty():
		_walk_to(int(hit["collider"].get_meta("floor")), hit["position"].x, Callable())

# ---------------------------------------------------------------- har kadr
func _up_p(dt: float) -> void:
	if p_safe > 0.0:
		p_safe -= dt
	if p_busy != null:
		p_busy["el"] += dt
		if p_busy["el"] >= p_busy["d"]:
			var fn: Callable = p_busy["fn"]
			p_busy = null
			fn.call()
		return
	if not P.path.is_empty():
		_move(P, dt, SPD_P, 1.1, false)
		if P.path.is_empty() and p_arr.is_valid():
			var a := p_arr
			p_arr = Callable()
			a.call()

func _up_n(dt: float) -> void:
	if n_react != null:
		n_react["el"] += dt
		if n_react["el"] >= n_react["d"]:
			n_react = null
			if n_act == null and N.path.is_empty() and n_pend == null:
				_go(n_ri + 1)
		return
	if not N.path.is_empty():
		_move(N, dt, L["spd"], 1.8, true)
		return
	if n_pend != null:
		n_act = n_pend.duplicate()
		n_act["el"] = 0.0
		n_pend = null
		return
	if n_act == null:
		_go(n_ri + 1)
		return
	n_act["el"] += dt
	if n_act["el"] > 0.6:
		for p in PR:
			if p["armed"] and not p["done"] and p["trig"] == n_act["id"] and S.T - p["at"] >= p["delay"]:
				_fire(p)
				return
	if n_act["el"] >= n_act["d"]:
		var was_lure: bool = n_act["id"] == "lure"
		n_act = null
		_go(n_ri if was_lure else n_ri + 1)

func _asleep() -> bool:
	return n_act != null and n_act["id"] == "sleep" and n_react == null

func _detect(dt: float) -> void:
	var can := N.cl == null and P.cl == null and p_hid == "" and p_safe <= 0.0 and not _asleep()
	can = can and not (n_react != null and n_react["c"]) and _room(N) == _room(P)
	if can:
		n_det += dt
		if n_det >= 0.6:
			_caught()
	else:
		n_det = maxf(0.0, n_det - dt * 2.0)

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	anim_t += dt
	if _live():
		S.T += dt
		if S.bell > 0.0:
			S.bell -= dt
		_up_p(dt)
		_up_n(dt)
		_detect(dt)
		if S.T >= L["time"] or (S.endT >= 0.0 and S.T >= S.endT):
			_end()
	_render(dt)

func _render(dt: float) -> void:
	if S == null:
		return
	# o'yinchi
	var pr: Node3D = pc["root"]
	pr.position = _pos_of(P)
	pr.visible = p_hid == "" and not (p_safe > 0.0 and int(anim_t * 8.0) % 2 == 0)
	var pmove := not P.path.is_empty() and p_busy == null
	_anim(pc, pmove, p_busy != null, P.dir if pmove else 0, dt)
	if p_busy != null:
		var k := int(clampf(p_busy["el"] / p_busy["d"], 0.0, 1.0) * 10.0)
		pc["bar"].text = "[" + "#".repeat(k) + "-".repeat(10 - k) + "]"
	else:
		pc["bar"].text = ""
	pc["bub"].text = ""
	if p_hid != "":
		pc["bub"].text = "Shhh… yashirin"
		pr.visible = true
		pc["body"].visible = false
	else:
		pc["body"].visible = true
	# qo'shni
	var nr: Node3D = nc["root"]
	var asleep := _asleep()
	var nmove := not N.path.is_empty() and n_react == null
	if asleep:
		var bo: Dictionary = OB[RT[n_ri]["o"]]
		nr.position = Vector3(bo["x"] + 0.92, FY[bo["f"]] + 0.62, OBZ + 0.05)
		nr.rotation.z = lerp_angle(nr.rotation.z, PI / 2.0, minf(1.0, dt * 6.0))
	else:
		nr.position = _pos_of(N)
		nr.rotation.z = lerp_angle(nr.rotation.z, 0.0, minf(1.0, dt * 8.0))
	var working: bool = n_act != null and not asleep and n_react == null and n_act["id"] != "lure"
	_anim(nc, nmove, working, N.dir if nmove else 0, dt)
	nc["eyes"].scale.y = 0.12 if asleep else 1.0
	nc["mouth"].visible = n_react != null
	nc["brow"].position.y = 0.085 if (n_det > 0.0 or n_react != null) else 0.1
	var mad := 1.0 if n_react != null else 0.0
	var hm: StandardMaterial3D = nc["hm"]
	hm.albedo_color = Color("d9916a").lerp(Color("e8452e"), mad * 0.55)
	var bt := ""
	if n_react != null:
		bt = n_react["t"]
	elif n_det > 0.0:
		bt = "Hm?! Kim bor?"
	elif asleep:
		bt = "Xrrr… xrrr…"
	elif n_act != null and n_act["id"] == "lure":
		bt = _lure_obj()["lt"]
	nc["bub"].text = bt
	nc["bub"].modulate = Color("b3200f") if (n_react != null or n_det > 0.0) else Color(0.12, 0.08, 0.04)
	# jihozlar holati
	for id in OB:
		if OB[id]["k"] != "prank":
			continue
		for p in PR:
			if p["spot"] == id:
				var lb: Label3D = obj_nodes[id]["label"]
				lb.text = OB[id]["n"] + ("  ✔ bajarildi" if p["done"] else ("  • tayyor" if p["armed"] else ""))
	# panel
	var left := maxf(0.0, L["time"] - S.T)
	lb_time.text = "Vaqt %d:%02d" % [int(left) / 60, int(left) % 60]
	lb_pr.text = "Pakost %d/%d" % [_done_count(), PR.size()]
	lb_score.text = "Baho %d%%" % S.score
	lb_lives.text = "Jon: " + "♥".repeat(maxi(0, S.lives)) + "♡".repeat(3 - maxi(0, S.lives))
	var st := "Yurib boryapti"
	var prog := 0.0
	if n_react != null:
		st = "Jahli chiqqan!"
		prog = 1.0
	elif n_act != null:
		st = n_act["t"]
		prog = n_act["el"] / n_act["d"]
	elif n_pend != null:
		st = "Yo'lda → " + String(n_pend["t"]).to_lower()
	lb_n.text = "Qahhor aka: " + st
	pb_n.value = clampf(prog, 0.0, 1.0)
	var inv := []
	for i in p_inv:
		inv.append(ITEMS[i])
	lb_inv.text = "Cho'ntak: " + (", ".join(inv) if not inv.is_empty() else "bo'sh")
	var lines := ["[b]Pakostlar[/b]"]
	for p in PR:
		var c := "ffffff"
		var tag := ""
		if p["done"]:
			c = "8ef08a"
			tag = "  ✔"
		elif p["armed"]:
			c = "ffae6b"
			tag = "  (tayyor)"
		lines.append("[color=#%s]• %s%s[/color]" % [c, p["h"], tag])
	lb_list.text = "\n".join(lines)

# ---------------------------------------------------------------- menyu va tugash
func _menu() -> void:
	if S != null and S.on:
		S.on = false
	var btns := []
	for i in 3:
		if i < LV.size():
			var b: int = best[i]
			btns.append(["%d-seriya: %s%s" % [i + 1, LV[i]["name"], ("   (rekord %d%%)" % b) if b > 0 else ""], _begin.bind(i)])
		else:
			btns.append(["%d-seriya — tez orada" % (i + 1), _menu, true])
	_show("Qo'shnim Qahhor aka 3D",
		"Qahhor aka — butun mahallani bezor qilgan qo'shni. Har bir seriyada unga yangi pakostlar tayyorlaysiz.\n\n" +
		"• Joyni yoki narsani [b]chap tugma[/b] bilan bosing — qahramon o'zi boradi.\n" +
		"• [color=#8ef08a]Yashil[/color] narsalarni oling, [color=#ffae6b]to'q sariq[/color] joylarga tuzoq qo'ying.\n" +
		"• Qo'shni sizni o'zi turgan xonada ko'rsa — jon ketadi. [color=#9cc8ff]Ko'k[/color] joylarga yashiring.\n" +
		"• Qo'ng'iroq qo'shnini eshikka chaqiradi — chalg'itish uchun.\n" +
		"• Kamerani o'ng tugma bilan sudrab yoki ← → bilan aylantiring.\n" +
		"• O'tish uchun kamida [b]60%[/b] kerak.", btns)

func _begin(i: int) -> void:
	_load_level(i)
	_reset()
	S.on = true
	ov.visible = false

func _end() -> void:
	if not S.on:
		return
	S.on = false
	var pc2 := S.score
	var win := pc2 >= 60 and S.lives > 0
	var stars := 3 if pc2 >= 100 else (2 if pc2 >= 80 else (1 if pc2 >= 60 else 0))
	var rec := pc2 if win else mini(pc2, 59)
	var nb := rec > int(best[LI]) and not testing
	if nb:
		best[LI] = rec
		_save()
	var title := "Seriya muvaffaqiyatli!" if win else ("Qo'lga tushdingiz!" if S.lives <= 0 else "Seriya muvaffaqiyatsiz")
	var txt := "[font_size=34][color=#ffd23a]%s[/color][color=#6b5a40]%s[/color][/font_size]\n\n" % ["★".repeat(stars), "★".repeat(3 - stars)]
	txt += "Pakostlar: [b]%d/%d[/b] · Baho: [b]%d%%[/b]%s\n\n" % [_done_count(), PR.size(), pc2, "  · yangi rekord!" if nb and pc2 > 0 else ""]
	if win:
		txt += "Mukammal! Qahhor aka bu kunni hech qachon unutmaydi." if pc2 == 100 else "Yaxshi! Hammasini topsangiz 100% bo'ladi."
	else:
		txt += "Kamida 60% kerak edi. Qo'shnining kun tartibini kuzating va qo'ng'iroqdan foydalaning."
	_show(title, txt, [["Qayta o'ynash", _begin.bind(LI)], ["Seriyalar", _menu]])

func _toggle_pause() -> void:
	if S == null or not S.on:
		return
	S.pause = not S.pause
	if S.pause:
		_show("Pauza", "O'yin to'xtatildi.", [["Davom etish", _toggle_pause], ["Seriyalar", _menu]])
	else:
		ov.visible = false
