extends Node3D

const CarScript = preload("res://scripts/car_controller.gd")
const CameraScript = preload("res://scripts/chase_camera.gd")
const HUDScript = preload("res://scripts/race_hud.gd")

var car: CharacterBody3D
var hud
var race_time := 0.0
var checkpoint := 0
var checkpoints: Array[Vector3] = []

func _ready() -> void:
	for action in ["accelerate", "brake", "steer_left", "steer_right", "handbrake", "turbo"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	_build_environment()
	_build_city()
	_build_track()
	_build_landmarks()
	_build_car()
	_build_camera()
	_build_hud()
	_build_checkpoints()

func _process(delta: float) -> void:
	if car == null:
		return
	race_time += delta
	if checkpoints.size() > 0 and car.global_position.distance_to(checkpoints[checkpoint]) < 13.0:
		checkpoint = (checkpoint + 1) % checkpoints.size()
	if hud:
		hud.update_race(float(car.get("speed_kmh")), race_time, checkpoint + 1, checkpoints.size())

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.76, 0.82)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _mat(color: Color, roughness := 0.85, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, material: Material, collision := false) -> Node3D:
	var root: Node3D
	if collision:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
		root = body
	else:
		root = Node3D.new()
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	mesh.material_override = material
	root.add_child(mesh)
	root.position = pos
	parent.add_child(root)
	return root

func _build_city() -> void:
	_box(self, Vector3(0, -1.1, -60), Vector3(520, 1, 420), _mat(Color(0.55, 0.52, 0.44)), true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1403
	var concrete := [_mat(Color("#c5b9a5")), _mat(Color("#b8b2a7")), _mat(Color("#d1c6b3")), _mat(Color("#a9a69d"))]
	for x in range(-220, 221, 36):
		for z in range(-220, 181, 38):
			if abs(x) < 27 or abs(z + 80) < 23:
				continue
			var h := rng.randf_range(10.0, 34.0)
			var w := rng.randf_range(15.0, 26.0)
			var d := rng.randf_range(14.0, 27.0)
			_box(self, Vector3(x, h * 0.5 - 0.5, z), Vector3(w, h, d), concrete[rng.randi_range(0, concrete.size()-1)], true)
	for z in range(-190, 31, 22):
		for side in [-1, 1]:
			_box(self, Vector3(side * 17, 1.8, z), Vector3(0.65, 3.6, 0.65), _mat(Color("#66503a")))
			var crown := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 2.2
			sphere.height = 4.2
			crown.mesh = sphere
			crown.material_override = _mat(Color("#54734c"))
			crown.position = Vector3(side * 17, 4.2, z)
			add_child(crown)

func _build_track() -> void:
	var asphalt := _mat(Color("#30343a"), 0.98)
	var line := _mat(Color("#e8dfc7"), 0.8)
	var curb := _mat(Color("#b74b3c"))
	_box(self, Vector3(0, -0.48, -160), Vector3(24, 0.5, 180), asphalt, true)
	_box(self, Vector3(0, -0.48, 20), Vector3(24, 0.5, 180), asphalt, true)
	_box(self, Vector3(0, -0.48, -250), Vector3(220, 0.5, 24), asphalt, true)
	_box(self, Vector3(0, -0.48, 110), Vector3(220, 0.5, 24), asphalt, true)
	for z in range(-235, 111, 12):
		_box(self, Vector3(0, -0.205, z), Vector3(0.22, 0.04, 5.5), line)
	for x in range(-100, 101, 12):
		_box(self, Vector3(x, -0.205, -250), Vector3(5.5, 0.04, 0.22), line)
		_box(self, Vector3(x, -0.205, 110), Vector3(5.5, 0.04, 0.22), line)
	for z in range(-235, 111, 10):
		_box(self, Vector3(-12.2, -0.12, z), Vector3(0.65, 0.32, 8), curb)
		_box(self, Vector3(12.2, -0.12, z), Vector3(0.65, 0.32, 8), curb)

func _build_landmarks() -> void:
	var stone := _mat(Color("#e4d4b8"))
	_box(self, Vector3(62, 5, -92), Vector3(27, 10, 5), stone)
	_box(self, Vector3(52, 12, -92), Vector3(5, 17, 5), stone)
	_box(self, Vector3(72, 12, -92), Vector3(5, 17, 5), stone)
	_box(self, Vector3(62, 20.5, -92), Vector3(25, 3.5, 5), stone)
	_box(self, Vector3(-16, 5, -65), Vector3(0.5, 10, 0.5), _mat(Color("#555b60")))
	_box(self, Vector3(-16, 8.5, -65), Vector3(0.5, 7, 18), _mat(Color("#176a58")))
	var label := Label3D.new()
	label.text = "تهران  •  Tehran"
	label.font_size = 48
	label.pixel_size = 0.012
	label.position = Vector3(-15.65, 8.5, -65)
	label.rotation_degrees.y = 90
	add_child(label)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	car.set_script(CarScript)
	car.position = Vector3(0, 1.0, 65)
	car.rotation.y = PI
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 1.15, 4.2)
	collision.shape = shape
	collision.position.y = 0.55
	car.add_child(collision)
	var body_mesh := MeshInstance3D.new()
	var body := BoxMesh.new()
	body.size = Vector3(1.85, 0.62, 4.0)
	body_mesh.mesh = body
	body_mesh.material_override = _mat(Color("#b51f27"), 0.3, 0.55)
	body_mesh.position.y = 0.62
	car.add_child(body_mesh)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.48, 0.62, 1.8)
	cabin.mesh = cabin_mesh
	cabin.material_override = _mat(Color("#202d39"), 0.2, 0.35)
	cabin.position = Vector3(0, 1.18, -0.15)
	car.add_child(cabin)
	var hood := MeshInstance3D.new()
	var hood_mesh := BoxMesh.new()
	hood_mesh.size = Vector3(1.7, 0.16, 1.1)
	hood.mesh = hood_mesh
	hood.material_override = _mat(Color("#d13a38"), 0.28, 0.45)
	hood.position = Vector3(0, 0.94, -1.35)
	car.add_child(hood)
	for x in [-0.98, 0.98]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.42
			wheel_mesh.bottom_radius = 0.42
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.material_override = _mat(Color("#17191c"), 0.95)
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(x, 0.38, z)
			car.add_child(wheel)
	add_child(car)

func _build_camera() -> void:
	var cam := Camera3D.new()
	cam.set_script(CameraScript)
	cam.position = Vector3(0, 5, 10)
	cam.current = true
	add_child(cam)
	cam.set("target", car)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	hud.set_script(HUDScript)
	add_child(hud)
	hud.build()

func _build_checkpoints() -> void:
	checkpoints = [Vector3(0, 0, -70), Vector3(80, 0, -250), Vector3(0, 0, 70), Vector3(-80, 0, 110)]
