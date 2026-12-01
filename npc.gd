extends Node3D

var phase := 0.0
var origin := Vector3.ZERO
var walk_radius := 3.0
var speed := 0.65
var target := Vector3.ZERO
var rng := RandomNumberGenerator.new()

func setup(seed_value: int, tint: Color):
    rng.seed = seed_value
    phase = rng.randf_range(0.0, 6.28)
    origin = global_position
    speed = rng.randf_range(0.35, 0.85)
    walk_radius = rng.randf_range(1.5, 4.5)
    target = origin + Vector3(rng.randf_range(-walk_radius, walk_radius), 0, rng.randf_range(-walk_radius, walk_radius))
    _build_character(tint)

func _build_character(tint: Color):
    var torso = MeshInstance3D.new()
    var torso_mesh = CapsuleMesh.new()
    torso_mesh.radius = 0.34
    torso_mesh.height = 1.15
    torso.mesh = torso_mesh
    torso.position.y = 0.78
    var clothes = StandardMaterial3D.new()
    clothes.albedo_color = tint
    torso.material_override = clothes
    add_child(torso)

    var head = MeshInstance3D.new()
    var head_mesh = SphereMesh.new()
    head_mesh.radius = 0.29
    head_mesh.height = 0.58
    head.mesh = head_mesh
    head.position.y = 1.62
    var skin = StandardMaterial3D.new()
    skin.albedo_color = Color(1.0, 0.75, 0.62)
    head.material_override = skin
    add_child(head)

    var hair = MeshInstance3D.new()
    var hair_mesh = SphereMesh.new()
    hair_mesh.radius = 0.31
    hair_mesh.height = 0.45
    hair.mesh = hair_mesh
    hair.position = Vector3(0, 1.82, -0.035)
    var hair_mat = StandardMaterial3D.new()
    var hair_colors = [Color(0.08,0.06,0.12), Color(0.24,0.10,0.06), Color(0.12,0.22,0.38), Color(0.35,0.12,0.28)]
    hair_mat.albedo_color = hair_colors[rng.randi_range(0, hair_colors.size()-1)]
    hair.material_override = hair_mat
    add_child(hair)

    # Large stylized anime eyes
    for side in [-1.0, 1.0]:
        var eye = MeshInstance3D.new()
        var eye_mesh = SphereMesh.new()
        eye_mesh.radius = 0.055
        eye_mesh.height = 0.10
        eye.mesh = eye_mesh
        eye.position = Vector3(side * 0.105, 1.64, 0.255)
        var eye_mat = StandardMaterial3D.new()
        eye_mat.albedo_color = Color(0.08, 0.12, 0.2)
        eye.material_override = eye_mat
        add_child(eye)

func _process(delta):
    phase += delta * speed
    var flat = Vector3(target.x - global_position.x, 0, target.z - global_position.z)
    if flat.length() < 0.45:
        target = origin + Vector3(rng.randf_range(-walk_radius, walk_radius), 0, rng.randf_range(-walk_radius, walk_radius))
    else:
        global_position += flat.normalized() * speed * delta
        rotation.y = atan2(-flat.x, -flat.z)
    position.y = abs(sin(phase * 3.0)) * 0.035
