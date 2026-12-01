extends Node3D

const NPC_SCRIPT = preload("res://scripts/npc.gd")
const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CITY_RADIUS := 95.0
var player

func _ready():
    _make_environment()
    _make_ground()
    _make_roads()
    _make_city_blocks()
    _make_landmarks()
    _spawn_player()
    _spawn_npcs(100)
    _make_mobile_ui()

func _make_environment():
    var world_env = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.78, 0.9)
    env.ambient_light_energy = 0.8
    world_env.environment = env
    add_child(world_env)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
    var m = StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, name_text := "Block"):
    var mesh_node = MeshInstance3D.new()
    mesh_node.name = name_text
    var mesh = BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    mesh_node.position = pos
    mesh_node.material_override = _mat(color)
    parent.add_child(mesh_node)
    return mesh_node

func _make_ground():
    _box(self, Vector3(0, -0.6, 0), Vector3(210, 1, 210), Color(0.27, 0.55, 0.31), "GreenCityGround")

func _make_roads():
    var road = _mat(Color(0.12, 0.14, 0.18))
    var sidewalk = _mat(Color(0.68, 0.68, 0.64))
    for z in [-75, -45, -15, 15, 45, 75]:
        var r = _box(self, Vector3(0, -0.05, z), Vector3(205, 0.16, 9), Color(0.12,0.14,0.18), "EastWestRoad")
        _box(self, Vector3(0, 0.045, z), Vector3(205, 0.025, 0.12), Color(0.95,0.82,0.25), "RoadLine")
        _box(self, Vector3(0, 0.02, z + 5.4), Vector3(205, 0.12, 1.6), Color(0.68,0.68,0.64), "Sidewalk")
        _box(self, Vector3(0, 0.02, z - 5.4), Vector3(205, 0.12, 1.6), Color(0.68,0.68,0.64), "Sidewalk")
    for x in [-75, -45, -15, 15, 45, 75]:
        _box(self, Vector3(x, -0.04, 0), Vector3(9, 0.16, 205), Color(0.12,0.14,0.18), "NorthSouthRoad")
        _box(self, Vector3(x, 0.05, 0), Vector3(0.12, 0.025, 205), Color(0.95,0.82,0.25), "RoadLine")
    # Plaza
    _box(self, Vector3(0, 0.02, 0), Vector3(27, 0.18, 27), Color(0.75,0.72,0.64), "CentralPlaza")

func _make_city_blocks():
    var rng = RandomNumberGenerator.new()
    rng.randomize()
    var palette = [Color(0.92,0.72,0.55), Color(0.72,0.82,0.91), Color(0.92,0.88,0.73), Color(0.74,0.78,0.83), Color(0.83,0.69,0.76)]
    for x in range(-90, 91, 30):
        for z in range(-90, 91, 30):
            if abs(x) < 25 and abs(z) < 25:
                continue
            var w = rng.randf_range(11, 18)
            var d = rng.randf_range(11, 18)
            var h = rng.randf_range(7, 25)
            var building = _box(self, Vector3(x, h/2, z), Vector3(w, h, d), palette[rng.randi_range(0, palette.size()-1)], "CityBuilding")
            _box(self, Vector3(x, h + 0.35, z), Vector3(w*0.85, 0.7, d*0.85), Color(0.35,0.43,0.54), "Roof")
            # Front-facing window strips
            for floor in range(1, int(h / 3.5)):
                for side in [-1, 1]:
                    _box(self, Vector3(x + side*w*0.23, floor*3.5, z + d/2 + 0.04), Vector3(1.5, 1.15, 0.08), Color(0.20,0.55,0.72), "Window")

func _make_landmarks():
    _box(self, Vector3(0, 1.0, 0), Vector3(8, 2, 8), Color(0.25,0.55,0.78), "PlazaFountainBase")
    var pillar = _box(self, Vector3(0, 5, 0), Vector3(2, 8, 2), Color(0.9,0.78,0.38), "CityMonument")
    _box(self, Vector3(-32, 3, 0), Vector3(14, 6, 12), Color(0.78,0.34,0.24), "Shop")
    _box(self, Vector3(32, 4, 0), Vector3(16, 8, 13), Color(0.32,0.48,0.72), "CommunityCenter")
    _box(self, Vector3(0, 2, -68), Vector3(22, 4, 12), Color(0.83,0.83,0.88), "BusStation")

func _spawn_player():
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1, 22)
    add_child(player)

func _spawn_npcs(count: int):
    var rng = RandomNumberGenerator.new()
    rng.randomize()
    var colors = [Color(0.25,0.55,0.92), Color(0.92,0.36,0.42), Color(0.25,0.72,0.55), Color(0.88,0.68,0.25), Color(0.65,0.42,0.82), Color(0.92,0.92,0.92)]
    for i in range(count):
        var npc = Node3D.new()
        npc.set_script(NPC_SCRIPT)
        var x = rng.randf_range(-82, 82)
        var z = rng.randf_range(-82, 82)
        # Keep NPCs off the very center of the road grid where possible
        npc.position = Vector3(x, 0, z)
        add_child(npc)
        npc.setup(i + 1000, colors[rng.randi_range(0, colors.size()-1)])

func _make_mobile_ui():
    var layer = CanvasLayer.new()
    add_child(layer)
    var title = Label.new()
    title.text = "VASUSTERN ANIME CITY 3D  |  100 NPC CITY"
    title.position = Vector2(18, 14)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(1,1,1))
    layer.add_child(title)

    var hint = Label.new()
    hint.text = "WASD / Arrow keys or touch controls to move"
    hint.position = Vector2(20, 48)
    hint.add_theme_font_size_override("font_size", 15)
    hint.add_theme_color_override("font_color", Color(0.95,0.98,1))
    layer.add_child(hint)

    _add_hold_button(layer, "▲", Vector2(92, 545), "move_forward")
    _add_hold_button(layer, "▼", Vector2(92, 645), "move_back")
    _add_hold_button(layer, "◀", Vector2(28, 595), "move_left")
    _add_hold_button(layer, "▶", Vector2(156, 595), "move_right")

func _add_hold_button(layer: CanvasLayer, caption: String, pos: Vector2, action: String):
    var button = Button.new()
    button.text = caption
    button.position = pos
    button.size = Vector2(58, 58)
    button.add_theme_font_size_override("font_size", 24)
    button.modulate = Color(1,1,1,0.82)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    layer.add_child(button)
