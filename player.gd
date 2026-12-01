extends CharacterBody3D

@export var speed := 6.0
@export var jump_velocity := 5.0
var gravity := 18.0
var camera_pivot: Node3D
var yaw := 0.0

func _ready():
    name = "Player"
    var body = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.65
    body.mesh = capsule
    body.position.y = 1.0
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.15, 0.42, 0.95)
    body.material_override = mat
    add_child(body)

    var head = MeshInstance3D.new()
    var sphere = SphereMesh.new()
    sphere.radius = 0.34
    sphere.height = 0.68
    head.mesh = sphere
    head.position = Vector3(0, 2.05, 0)
    var skin = StandardMaterial3D.new()
    skin.albedo_color = Color(1.0, 0.76, 0.61)
    head.material_override = skin
    add_child(head)

    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 2.4, 0)
    add_child(camera_pivot)
    var camera = Camera3D.new()
    camera.position = Vector3(0, 4.0, 8.0)
    camera.rotation_degrees.x = 20
    camera.current = true
    camera_pivot.add_child(camera)

    var collider = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collider.shape = shape
    collider.position.y = 0.95
    add_child(collider)

func _physics_process(delta):
    var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction = Vector3(input_dir.x, 0, input_dir.y)
    if direction.length() > 0.05:
        direction = direction.normalized()
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 8.0)
    else:
        velocity.x = move_toward(velocity.x, 0, speed * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, speed * 5 * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    move_and_slide()
