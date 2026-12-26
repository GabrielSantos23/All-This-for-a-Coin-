class_name Mesher
## Transforma a grade de densidade em malha low-poly (surface nets). Roda fora da thread principal.

const ISO := 128
const NX := 33                       # pontos por lado
const LAYER := NX * NX
const CHUNK := 8                     # células por bloco
const SPAN := CHUNK + 1              # inclui a célula anterior, para fechar a emenda

static var _corner := PackedInt32Array([0, 1, NX, NX + 1, LAYER, LAYER + 1, LAYER + NX, LAYER + NX + 1])
static var _edge_a := PackedInt32Array([0, 2, 4, 6, 0, 1, 4, 5, 0, 1, 2, 3])
static var _edge_b := PackedInt32Array([1, 3, 5, 7, 2, 3, 6, 7, 4, 5, 6, 7])


## `density` e `kinds` são índices x + z*NX + y*LAYER, com y crescendo para baixo.
static func build(density: PackedByteArray, kinds: PackedByteArray, palette: PackedColorArray, block: Vector3i, depth_points: int) -> Dictionary:
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	var ids := PackedInt32Array()
	ids.resize(SPAN * SPAN * SPAN)
	ids.fill(-1)
	var x0 := block.x * CHUNK - 1
	var y0 := block.y * CHUNK - 1
	var z0 := block.z * CHUNK - 1
	var v := PackedInt32Array()
	v.resize(8)
	for ly in range(0 if y0 >= 0 else 1, SPAN):
		var y := y0 + ly
		if y >= depth_points - 1:
			break
		for lz in range(0 if z0 >= 0 else 1, SPAN):
			var row := x0 + (z0 + lz) * NX + y * LAYER
			for lx in range(0 if x0 >= 0 else 1, SPAN):
				var p := row + lx
				# Descarte rápido: os 8 cantos do mesmo lado não têm superfície.
				var solid := 0
				for c in 8:
					if density[p + _corner[c]] >= ISO:
						solid += 1
				if solid == 0 or solid == 8:
					continue
				for c in 8:
					v[c] = density[p + _corner[c]]
				var sum := Vector3.ZERO
				var hits := 0
				for e in 12:
					var a := _edge_a[e]
					var b := _edge_b[e]
					var da := v[a]
					var db := v[b]
					if (da >= ISO) == (db >= ISO):
						continue
					var t := (ISO - 0.5 - da) / float(db - da)
					var pa := Vector3(a & 1, a >> 2, (a >> 1) & 1)
					sum += pa + (Vector3(b & 1, b >> 2, (b >> 1) & 1) - pa) * t
					hits += 1
				var local := sum / hits
				ids[lx + lz * SPAN + ly * SPAN * SPAN] = verts.size()
				verts.append(Vector3((x0 + lx + local.x) * 0.5 - 8.0, 0.75 - (y + local.y) * 0.5, (z0 + lz + local.z) * 0.5 - 8.0))
				var kind := 0
				for c in 8:
					if v[c] >= ISO:
						kind = kinds[p + _corner[c]]
						break
				# Variação de tom fixa por célula, para o chão não parecer liso.
				var h := ((p * 1103515245 + 12345) >> 8) & 255
				var tint := palette[kind] * (0.88 + h / 1062.0)
				tint.a = palette[kind].a
				colors.append(tint)

	# Uma face para cada aresta que cruza a superfície e pertence a este bloco.
	for ly in range(1, SPAN):
		var y := y0 + ly
		if y >= depth_points - 1:
			break
		for lz in range(1, SPAN):
			for lx in range(1, SPAN):
				var i := lx + lz * SPAN + ly * SPAN * SPAN
				if ids[i] < 0:
					continue
				var p := (x0 + lx) + (z0 + lz) * NX + y * LAYER
				var here := density[p] >= ISO
				if here != (density[p + 1] >= ISO):
					_quad(index, ids, i, SPAN, SPAN * SPAN, here)
				if here != (density[p + NX] >= ISO):
					_quad(index, ids, i, SPAN * SPAN, 1, here)
				if here != (density[p + LAYER] >= ISO):
					_quad(index, ids, i, 1, SPAN, here)
	var faces := PackedVector3Array()
	faces.resize(index.size())
	for i in index.size():
		faces[i] = verts[index[i]]
	return {"block": block, "verts": verts, "colors": colors, "index": index, "faces": faces}


static func _quad(index: PackedInt32Array, ids: PackedInt32Array, i: int, du: int, dv: int, flip: bool) -> void:
	var a := ids[i]
	var b := ids[i - du]
	var c := ids[i - du - dv]
	var d := ids[i - dv]
	if b < 0 or c < 0 or d < 0:
		return
	if flip:
		index.append_array([a, c, b, a, d, c])
	else:
		index.append_array([a, b, c, a, c, d])
