extends RefCounted
## 3D jihozlar va personaj qismlarini oddiy shakllardan yasaydigan yordamchi.

static var _mats := {}

static func mat(c: String, r := 0.7, m := 0.0, e := 0.0) -> StandardMaterial3D:
	var k := "%s|%s|%s|%s" % [c, r, m, e]
	if _mats.has(k):
		return _mats[k]
	var s := StandardMaterial3D.new()
	s.albedo_color = Color(c)
	s.roughness = r
	s.metallic = m
	if e > 0.0:
		s.emission_enabled = true
		s.emission = Color(c)
		s.emission_energy_multiplier = e
	_mats[k] = s
	return s

static func _mi(p: Node3D, mesh: Mesh, pos: Vector3, mt: Material, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mt
	m.position = pos
	m.rotation_degrees = rot
	m.scale = scl
	p.add_child(m)
	return m

static func bx(p: Node3D, size: Vector3, pos: Vector3, c: String, r := 0.7, m := 0.0, rot := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mi(p, b, pos, mat(c, r, m), rot)

static func cy(p: Node3D, rt: float, rb: float, h: float, pos: Vector3, c: String, r := 0.6, m := 0.0, rot := Vector3.ZERO) -> MeshInstance3D:
	var b := CylinderMesh.new()
	b.top_radius = rt
	b.bottom_radius = rb
	b.height = h
	b.radial_segments = 28
	return _mi(p, b, pos, mat(c, r, m), rot)

static func sp(p: Node3D, rad: float, pos: Vector3, c: String, scl := Vector3.ONE, r := 0.5, m := 0.0, rot := Vector3.ZERO) -> MeshInstance3D:
	var b := SphereMesh.new()
	b.radius = rad
	b.height = rad * 2.0
	b.radial_segments = 32
	b.rings = 16
	return _mi(p, b, pos, mat(c, r, m), rot, scl)

static func cp(p: Node3D, rad: float, h: float, pos: Vector3, c: String, rot := Vector3.ZERO, r := 0.6) -> MeshInstance3D:
	var b := CapsuleMesh.new()
	b.radius = rad
	b.height = max(h, rad * 2.0 + 0.001)
	return _mi(p, b, pos, mat(c, r), rot)

static func tor(p: Node3D, ri: float, ro: float, pos: Vector3, c: String, rot := Vector3.ZERO, r := 0.4, m := 0.0) -> MeshInstance3D:
	var b := TorusMesh.new()
	b.inner_radius = ri
	b.outer_radius = ro
	return _mi(p, b, pos, mat(c, r, m), rot)

static func _stand(n: Node3D, h := 0.7) -> void:
	bx(n, Vector3(0.38, h, 0.34), Vector3(0, h / 2.0, 0), "9a6535", 0.6)
	bx(n, Vector3(0.42, 0.04, 0.38), Vector3(0, h + 0.02, 0), "b57a45", 0.5)
	bx(n, Vector3(0.32, 0.14, 0.02), Vector3(0, h - 0.15, 0.175), "b57a45", 0.5)
	sp(n, 0.02, Vector3(0, h - 0.15, 0.19), "e6b422", Vector3.ONE, 0.3, 0.9)

## [Node3D, o'lcham] qaytaradi. Node'ning boshi polda turadi.
static func build(kind: String) -> Array:
	var n := Node3D.new()
	var d := Vector3(0.6, 1.0, 0.6)
	match kind:
		"shkaf":
			d = Vector3(0.95, 2.1, 0.6)
			bx(n, Vector3(0.95, 2.0, 0.6), Vector3(0, 1.04, 0), "8f5a2e", 0.6)
			bx(n, Vector3(1.02, 0.08, 0.66), Vector3(0, 2.07, 0), "b57a45", 0.5)
			bx(n, Vector3(0.42, 1.8, 0.02), Vector3(-0.22, 1.04, 0.305), "a86d3a", 0.45)
			bx(n, Vector3(0.42, 1.8, 0.02), Vector3(0.22, 1.04, 0.305), "a86d3a", 0.45)
			sp(n, 0.03, Vector3(-0.05, 1.05, 0.33), "e6b422", Vector3.ONE, 0.3, 0.9)
			sp(n, 0.03, Vector3(0.05, 1.05, 0.33), "e6b422", Vector3.ONE, 0.3, 0.9)
			for sx in [-0.4, 0.4]:
				bx(n, Vector3(0.08, 0.06, 0.08), Vector3(sx, 0.03, 0.22), "4a2e17")
		"krovat":
			d = Vector3(1.7, 1.05, 1.0)
			for sx in [-0.75, 0.75]:
				for sz in [-0.4, 0.4]:
					bx(n, Vector3(0.08, 0.2, 0.08), Vector3(sx, 0.1, sz), "4a2e17")
			bx(n, Vector3(1.6, 0.18, 0.95), Vector3(0, 0.27, 0), "8f5a2e", 0.6)
			bx(n, Vector3(1.5, 0.2, 0.9), Vector3(0, 0.45, 0), "f4f2ec", 0.9)
			bx(n, Vector3(1.0, 0.06, 0.93), Vector3(0.27, 0.57, 0), "3d6fc4", 0.95)
			bx(n, Vector3(0.08, 0.08, 0.93), Vector3(-0.22, 0.58, 0), "8fb4ec", 0.95)
			sp(n, 0.2, Vector3(-0.55, 0.62, 0), "ffffff", Vector3(1, 0.45, 1.8), 0.9)
			bx(n, Vector3(0.1, 1.0, 0.98), Vector3(-0.82, 0.5, 0), "8f5a2e", 0.55)
			bx(n, Vector3(0.12, 0.06, 1.02), Vector3(-0.82, 1.02, 0), "b57a45", 0.5)
			bx(n, Vector3(0.08, 0.6, 0.98), Vector3(0.82, 0.3, 0), "8f5a2e", 0.55)
		"soat":
			d = Vector3(0.45, 0.9, 0.45)
			_stand(n, 0.5)
			cy(n, 0.11, 0.11, 0.07, Vector3(0, 0.66, 0), "d63a2c", 0.3, 0.2, Vector3(90, 0, 0))
			cy(n, 0.085, 0.085, 0.074, Vector3(0, 0.66, 0.005), "ffffff", 0.4, 0.0, Vector3(90, 0, 0))
			sp(n, 0.045, Vector3(-0.08, 0.78, 0), "e6b422", Vector3.ONE, 0.25, 0.9)
			sp(n, 0.045, Vector3(0.08, 0.78, 0), "e6b422", Vector3.ONE, 0.25, 0.9)
			bx(n, Vector3(0.012, 0.065, 0.01), Vector3(0, 0.685, 0.045), "111111")
			bx(n, Vector3(0.05, 0.012, 0.01), Vector3(0.02, 0.66, 0.046), "111111")
		"sovun":
			d = Vector3(0.45, 0.8, 0.45)
			bx(n, Vector3(0.4, 0.62, 0.38), Vector3(0, 0.31, 0), "f2f4f6", 0.25)
			bx(n, Vector3(0.44, 0.04, 0.42), Vector3(0, 0.64, 0), "dfe6ec", 0.2)
			bx(n, Vector3(0.16, 0.06, 0.1), Vector3(0, 0.69, 0), "f28aa8", 0.25)
			sp(n, 0.03, Vector3(0.1, 0.74, 0.04), "e8f6ff", Vector3.ONE, 0.05)
			sp(n, 0.02, Vector3(0.14, 0.78, 0.0), "e8f6ff", Vector3.ONE, 0.05)
		"dush":
			d = Vector3(1.0, 2.3, 1.0)
			bx(n, Vector3(1.0, 0.1, 1.0), Vector3(0, 0.05, 0), "f4f6f8", 0.15)
			cy(n, 0.03, 0.03, 2.1, Vector3(0.38, 1.1, -0.38), "d8dde2", 0.15, 0.9)
			bx(n, Vector3(0.4, 0.04, 0.04), Vector3(0.18, 2.13, -0.38), "d8dde2", 0.15, 0.9)
			cy(n, 0.14, 0.05, 0.08, Vector3(0, 2.08, -0.38), "e2e6ea", 0.15, 0.9)
			sp(n, 0.05, Vector3(0.38, 1.1, -0.32), "d63a2c", Vector3(1, 1, 0.5), 0.3)
			sp(n, 0.05, Vector3(0.38, 1.25, -0.32), "2e6fd0", Vector3(1, 1, 0.5), 0.3)
			for i in 7:
				var a := float(i) / 7.0 * TAU
				cy(n, 0.006, 0.006, 1.9, Vector3(cos(a) * 0.09, 1.07, -0.38 + sin(a) * 0.09), "a8dcff", 0.1, 0.0)
		"kitob":
			d = Vector3(1.1, 2.0, 0.42)
			bx(n, Vector3(1.1, 2.0, 0.04), Vector3(0, 1.0, -0.19), "4a2e17", 0.8)
			for sx in [-0.53, 0.53]:
				bx(n, Vector3(0.05, 2.0, 0.42), Vector3(sx, 1.0, 0), "8f5a2e", 0.55)
			for y in [0.02, 0.5, 1.0, 1.5, 1.98]:
				bx(n, Vector3(1.02, 0.04, 0.4), Vector3(0, y, 0), "a86d3a", 0.5)
			var cols := ["c0392b", "2e86c1", "27ae60", "f39c12", "8e44ad", "16a085", "d35400", "2c3e50"]
			var k := 0
			for y in [0.04, 0.52, 1.02, 1.52]:
				var x := -0.48
				while x < 0.44:
					var w := 0.05 + float((k * 7) % 5) * 0.012
					var h := 0.3 + float((k * 5) % 7) * 0.02
					bx(n, Vector3(w, h, 0.28), Vector3(x + w / 2.0, y + h / 2.0, 0.02), cols[k % cols.size()], 0.7)
					x += w + 0.008
					k += 1
		"yelim":
			d = Vector3(0.42, 1.0, 0.4)
			_stand(n)
			cy(n, 0.05, 0.05, 0.18, Vector3(0, 0.81, 0), "f7f7f2", 0.3)
			cy(n, 0.052, 0.052, 0.06, Vector3(0, 0.8, 0), "f39c12", 0.4)
			cy(n, 0.0, 0.035, 0.08, Vector3(0, 0.94, 0), "f07a1a", 0.4)
		"qaychi":
			d = Vector3(0.42, 0.85, 0.4)
			_stand(n)
			bx(n, Vector3(0.24, 0.012, 0.03), Vector3(0.04, 0.73, 0), "d8dde2", 0.15, 0.9, Vector3(0, 18, 0))
			bx(n, Vector3(0.24, 0.012, 0.03), Vector3(0.04, 0.733, 0), "d8dde2", 0.15, 0.9, Vector3(0, -18, 0))
			tor(n, 0.022, 0.042, Vector3(-0.1, 0.73, 0.045), "d63a2c")
			tor(n, 0.022, 0.042, Vector3(-0.1, 0.73, -0.045), "d63a2c")
		"plant":
			d = Vector3(0.8, 1.9, 0.8)
			cy(n, 0.28, 0.2, 0.5, Vector3(0, 0.25, 0), "c8653a", 0.8)
			cy(n, 0.3, 0.3, 0.06, Vector3(0, 0.52, 0), "b5552e", 0.8)
			cy(n, 0.26, 0.26, 0.02, Vector3(0, 0.55, 0), "3b2a1a", 1.0)
			for i in 10:
				var a := float(i) * 36.0
				var h := 1.0 + float(i % 3) * 0.18
				sp(n, 0.12, Vector3(cos(deg_to_rad(a)) * 0.18, h, sin(deg_to_rad(a)) * 0.18), "3f9a3c" if i % 2 == 0 else "2f7d32", Vector3(0.55, 2.8, 0.22), 0.55, 0.0, Vector3(0, -a, 25))
		"zina":
			d = Vector3(0.7, 0.25, 0.6)
			bx(n, Vector3(0.7, 0.02, 0.5), Vector3(0, 0.01, 0), "8e2b2b", 0.95)
			for z in [-0.15, 0.15]:
				bx(n, Vector3(0.7, 0.022, 0.05), Vector3(0, 0.011, z), "e6b422", 0.95)
		"tv":
			d = Vector3(1.1, 1.3, 0.5)
			bx(n, Vector3(1.1, 0.5, 0.45), Vector3(0, 0.25, 0), "8f5a2e", 0.55)
			bx(n, Vector3(0.48, 0.36, 0.02), Vector3(-0.26, 0.25, 0.23), "a86d3a", 0.45)
			bx(n, Vector3(0.48, 0.36, 0.02), Vector3(0.26, 0.25, 0.23), "a86d3a", 0.45)
			bx(n, Vector3(0.22, 0.05, 0.16), Vector3(0, 0.53, 0), "1c1f24", 0.3)
			bx(n, Vector3(0.95, 0.58, 0.07), Vector3(0, 0.86, -0.02), "1c1f24", 0.3, 0.2)
			bx(n, Vector3(0.88, 0.51, 0.01), Vector3(0, 0.86, 0.02), "0b1218", 0.05, 0.4)
		"kreslo":
			d = Vector3(1.05, 1.15, 0.9)
			bx(n, Vector3(0.8, 0.35, 0.75), Vector3(0, 0.3, 0), "a8322a", 0.95)
			bx(n, Vector3(0.72, 0.14, 0.7), Vector3(0, 0.53, 0.02), "c9473c", 0.95)
			bx(n, Vector3(0.82, 0.8, 0.22), Vector3(0, 0.8, -0.3), "a8322a", 0.95)
			for sx in [-0.47, 0.47]:
				bx(n, Vector3(0.18, 0.58, 0.82), Vector3(sx, 0.42, 0), "b8382f", 0.95)
				sp(n, 0.09, Vector3(sx, 0.71, 0), "b8382f", Vector3(1, 0.5, 4.5), 0.95)
				bx(n, Vector3(0.06, 0.12, 0.06), Vector3(sx, 0.06, 0.3), "3a2412")
		"qalampir":
			d = Vector3(0.42, 0.9, 0.4)
			_stand(n)
			cp(n, 0.032, 0.2, Vector3(-0.04, 0.75, 0), "d42a1a", Vector3(0, 20, 80), 0.25)
			cp(n, 0.03, 0.18, Vector3(0.06, 0.75, 0.06), "e0341f", Vector3(0, -30, 85), 0.25)
			cy(n, 0.01, 0.012, 0.06, Vector3(-0.13, 0.76, 0.03), "2e7d32", 0.6, 0.0, Vector3(0, 0, 80))
		"qozon":
			d = Vector3(0.85, 1.35, 0.6)
			bx(n, Vector3(0.8, 0.85, 0.6), Vector3(0, 0.425, 0), "ece8e0", 0.35)
			bx(n, Vector3(0.6, 0.38, 0.02), Vector3(0, 0.36, 0.305), "1a1c20", 0.1, 0.3)
			for i in 4:
				sp(n, 0.025, Vector3(-0.24 + i * 0.16, 0.74, 0.31), "333333", Vector3.ONE, 0.4)
			cy(n, 0.2, 0.2, 0.02, Vector3(0, 0.86, 0), "222222", 0.5)
			cy(n, 0.36, 0.24, 0.34, Vector3(0, 1.05, 0), "2b2d31", 0.35, 0.6)
			cy(n, 0.33, 0.36, 0.03, Vector3(0, 1.235, 0), "55595f", 0.3, 0.7)
			sp(n, 0.04, Vector3(0, 1.27, 0), "1c1f24", Vector3.ONE, 0.3, 0.5)
			for sx in [-0.4, 0.4]:
				bx(n, Vector3(0.1, 0.04, 0.05), Vector3(sx, 1.17, 0), "1c1f24", 0.4, 0.5)
		"stol":
			d = Vector3(1.25, 0.9, 0.8)
			for sx in [-0.54, 0.54]:
				for sz in [-0.3, 0.3]:
					bx(n, Vector3(0.06, 0.74, 0.06), Vector3(sx, 0.37, sz), "8f5a2e", 0.55)
			bx(n, Vector3(1.2, 0.06, 0.75), Vector3(0, 0.76, 0), "a86d3a", 0.5)
			bx(n, Vector3(1.26, 0.02, 0.81), Vector3(0, 0.8, 0), "fbf7ef", 0.9)
			bx(n, Vector3(1.26, 0.22, 0.01), Vector3(0, 0.7, 0.405), "fbf7ef", 0.9)
			for i in 6:
				bx(n, Vector3(0.06, 0.221, 0.012), Vector3(-0.5 + i * 0.2, 0.7, 0.406), "c0392b", 0.9)
		"yashik":
			d = Vector3(0.6, 0.5, 0.35)
			bx(n, Vector3(0.55, 0.26, 0.3), Vector3(0, 0.13, 0), "c0392b", 0.35, 0.3)
			bx(n, Vector3(0.57, 0.07, 0.32), Vector3(0, 0.295, 0), "a93226", 0.35, 0.3)
			for sx in [-0.12, 0.12]:
				bx(n, Vector3(0.03, 0.08, 0.03), Vector3(sx, 0.37, 0), "2b2d31", 0.4, 0.6)
			bx(n, Vector3(0.27, 0.03, 0.03), Vector3(0, 0.41, 0), "2b2d31", 0.4, 0.6)
			for sx in [-0.2, 0.2]:
				bx(n, Vector3(0.06, 0.06, 0.02), Vector3(sx, 0.25, 0.155), "d8dde2", 0.2, 0.9)
		"gul":
			d = Vector3(0.9, 1.75, 0.5)
			var hs := [[-0.25, 1.25], [0.02, 1.55], [0.27, 1.15]]
			for e in hs:
				var x: float = e[0]
				var h: float = e[1]
				cy(n, 0.02, 0.025, h, Vector3(x, h / 2.0, 0), "3a8a2e", 0.7)
				sp(n, 0.08, Vector3(x + 0.07, h * 0.5, 0), "3f9a3c", Vector3(1.6, 0.4, 1.0), 0.6)
				for j in 14:
					var a := float(j) / 14.0 * TAU
					sp(n, 0.05, Vector3(x + cos(a) * 0.14, h + sin(a) * 0.14, 0.04), "f2c312", Vector3(0.6, 1.6, 0.3), 0.5, 0.0, Vector3(0, 0, rad_to_deg(a) - 90.0))
				cy(n, 0.085, 0.085, 0.06, Vector3(x, h, 0.05), "5a3412", 0.9, 0.0, Vector3(90, 0, 0))
		"buta":
			d = Vector3(1.2, 1.2, 0.9)
			var bl := [[-0.3, 0.4, 0.38], [0.32, 0.4, 0.38], [0.0, 0.65, 0.45], [0.0, 0.35, 0.4], [-0.15, 0.8, 0.3], [0.2, 0.78, 0.3]]
			for i in bl.size():
				var e = bl[i]
				sp(n, e[2], Vector3(e[0], e[1], 0), "3f9a3c" if i % 2 == 0 else "2f7d32", Vector3.ONE, 0.85)
			for e in [[-0.25, 0.6], [0.3, 0.75], [0.05, 0.95], [0.4, 0.4]]:
				sp(n, 0.035, Vector3(e[0], e[1], 0.42), "e74c3c", Vector3.ONE, 0.3)
		"bell":
			d = Vector3(0.45, 1.6, 0.45)
			bx(n, Vector3(0.4, 1.45, 0.4), Vector3(0, 0.725, 0), "cfc7b8", 0.95)
			bx(n, Vector3(0.5, 0.1, 0.5), Vector3(0, 1.5, 0), "8f3522", 0.7)
			bx(n, Vector3(0.18, 0.24, 0.02), Vector3(0, 1.1, 0.21), "d8dde2", 0.2, 0.9)
			sp(n, 0.05, Vector3(0, 1.1, 0.23), "e6b422", Vector3(1, 1, 0.6), 0.25, 0.9)
	return [n, d]
