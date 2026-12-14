extends Node3D

const MAX_SPEED: float = 24.0
var jeep: CharacterBody3D
var camera: Camera3D
var speed: float = 0.0
var distance_m: float = 0.0
var go_down: bool = false
var brake_down: bool = false
var left_down: bool = false
var right_down: bool = false
var paused: bool = false
var hud: Label
var status: Label

func _ready() -> void:
    _make_world()
    _make_jeep()
    _make_camera()
    _make_ui()

func _physics_process(delta: float) -> void:
    if paused:
        return
    var throttle: bool = go_down or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
    var braking: bool = brake_down or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
    if throttle:
        speed = move_toward(speed, MAX_SPEED, 10.0 * delta)
    elif braking:
        speed = move_toward(speed, 0.0, 18.0 * delta)
    else:
        speed = move_toward(speed, 0.0, 2.0 * delta)

    var steer: float = 0.0
    if left_down or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        steer -= 1.0
    if right_down or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        steer += 1.0
    if absf(speed) > 0.1:
        jeep.rotate_y(-steer * 1.5 * delta * clampf(speed / MAX_SPEED, 0.25, 1.0))
    var forward: Vector3 = -jeep.global_transform.basis.z
    jeep.velocity.x = forward.x * speed
    jeep.velocity.z = forward.z * speed
    jeep.velocity.y -= 22.0 * delta
    jeep.move_and_slide()
    if jeep.global_position.y < -6.0:
        jeep.global_position = Vector3(0, 1, 4)
        jeep.velocity = Vector3.ZERO
        speed = 0.0
    distance_m += absf(speed) * delta
    var target: Vector3 = jeep.global_position + jeep.global_transform.basis * Vector3(0, 5, 10)
    camera.global_position = camera.global_position.lerp(target, clampf(delta * 4.0, 0.0, 1.0))
    camera.look_at(jeep.global_position + Vector3(0, 1, -4), Vector3.UP)
    hud.text = "SPEED %d km/h    DISTANCE %d m" % [roundi(absf(speed) * 3.6), roundi(distance_m)]

func _make_world() -> void:
    var world: WorldEnvironment = WorldEnvironment.new()
    var env: Environment = Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.48, 0.70, 0.84)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color.WHITE
    env.ambient_light_energy = 0.8
    world.environment = env
    add_child(world)
    var sun: DirectionalLight3D = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.1
    add_child(sun)
    _add_ground(Vector3(150, 1, 150), Vector3(0, -1, -35), Color(0.22, 0.38, 0.16))
    _add_ground(Vector3(9, 0.18, 140), Vector3(0, -0.35, -35), Color(0.43, 0.31, 0.19))
    for i in range(18):
        var z: float = -float(i) * 7.5 - 5.0
        var side: float = -1.0 if i % 2 == 0 else 1.0
        _add_tree(Vector3(side * 9.0, 0, z))
        _add_rock(Vector3(-side * 8.0, 0, z - 3.0))

func _make_jeep() -> void:
    jeep = CharacterBody3D.new()
    jeep.position = Vector3(0, 1, 5)
    jeep.floor_snap_length = 0.4
    add_child(jeep)
    jeep.add_child(_box("Body", Vector3(2, 0.75, 3.2), Vector3(0, 0.55, 0), Color(0.12, 0.38, 0.18)))
    jeep.add_child(_box("Cabin", Vector3(1.55, 0.9, 1.55), Vector3(0, 1.25, -0.15), Color(0.08, 0.16, 0.13)))
    jeep.add_child(_box("Hood", Vector3(1.8, 0.25, 0.9), Vector3(0, 1, -1.12), Color(0.16, 0.48, 0.22)))
    for x in [-1.05, 1.05]:
        for z in [-1.05, 1.05]:
            var wheel: MeshInstance3D = MeshInstance3D.new()
            var cylinder: CylinderMesh = CylinderMesh.new()
            cylinder.top_radius = 0.43
            cylinder.bottom_radius = 0.43
            cylinder.height = 0.28
            wheel.mesh = cylinder
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(x, 0.12, z)
            var wm: StandardMaterial3D = StandardMaterial3D.new()
            wm.albedo_color = Color(0.03, 0.035, 0.03)
            wheel.material_override = wm
            jeep.add_child(wheel)
    var collision: CollisionShape3D = CollisionShape3D.new()
    var shape: BoxShape3D = BoxShape3D.new()
    shape.size = Vector3(1.9, 1.7, 3.0)
    collision.shape = shape
    collision.position = Vector3(0, 0.65, 0)
    jeep.add_child(collision)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    add_child(camera)
    camera.global_position = jeep.global_position + Vector3(0, 5, 10)
    camera.look_at(jeep.global_position + Vector3(0, 1, -4), Vector3.UP)

func _make_ui() -> void:
    var layer: CanvasLayer = CanvasLayer.new()
    add_child(layer)
    var ui: Control = Control.new()
    ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(ui)
    hud = Label.new()
    hud.position = Vector2(18, 22)
    hud.add_theme_font_size_override("font_size", 22)
    hud.add_theme_color_override("font_color", Color.WHITE)
    ui.add_child(hud)
    status = Label.new()
    status.position = Vector2(18, 58)
    status.text = "OFFROAD 4x4"
    status.add_theme_font_size_override("font_size", 18)
    status.add_theme_color_override("font_color", Color(1, 0.86, 0.3))
    ui.add_child(status)
    _hold_button(ui, "◀", Vector2(20, 1080), Vector2(120, 110), "left")
    _hold_button(ui, "▶", Vector2(150, 1080), Vector2(120, 110), "right")
    _hold_button(ui, "BRAKE", Vector2(430, 1080), Vector2(120, 110), "brake")
    _hold_button(ui, "GO", Vector2(560, 1080), Vector2(120, 110), "go")
    var pause: Button = Button.new()
    pause.text = "Ⅱ"
    pause.position = Vector2(590, 24)
    pause.size = Vector2(90, 64)
    pause.pressed.connect(_toggle_pause.bind(pause))
    ui.add_child(pause)

func _hold_button(parent: Control, label: String, pos: Vector2, size: Vector2, action: String) -> void:
    var b: Button = Button.new()
    b.text = label
    b.position = pos
    b.size = size
    b.add_theme_font_size_override("font_size", 22)
    b.button_down.connect(_set_control.bind(action, true))
    b.button_up.connect(_set_control.bind(action, false))
    parent.add_child(b)

func _set_control(action: String, pressed: bool) -> void:
    if action == "left":
        left_down = pressed
    elif action == "right":
        right_down = pressed
    elif action == "go":
        go_down = pressed
    elif action == "brake":
        brake_down = pressed

func _toggle_pause(button: Button) -> void:
    paused = not paused
    status.text = "PAUSED" if paused else "OFFROAD 4x4"
    button.text = "▶" if paused else "Ⅱ"

func _add_ground(size: Vector3, pos: Vector3, color: Color) -> void:
    var visual: MeshInstance3D = _box("GroundVisual", size, pos, color)
    add_child(visual)
    var body: StaticBody3D = StaticBody3D.new()
    var collision: CollisionShape3D = CollisionShape3D.new()
    var shape: BoxShape3D = BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.position = pos
    body.add_child(collision)
    add_child(body)

func _add_tree(pos: Vector3) -> void:
    add_child(_box("TreeTrunk", Vector3(0.45, 2, 0.45), pos + Vector3(0, 1, 0), Color(0.28, 0.16, 0.08)))
    var crown: MeshInstance3D = MeshInstance3D.new()
    var sphere: SphereMesh = SphereMesh.new()
    sphere.radius = 1.5
    sphere.height = 3
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 3, 0)
    var mat: StandardMaterial3D = StandardMaterial3D.new()
    mat.albedo_color = Color(0.08, 0.32, 0.1)
    crown.material_override = mat
    add_child(crown)

func _add_rock(pos: Vector3) -> void:
    var rock: MeshInstance3D = MeshInstance3D.new()
    var sphere: SphereMesh = SphereMesh.new()
    sphere.radius = 0.9
    sphere.height = 1.3
    rock.mesh = sphere
    rock.position = pos + Vector3(0, 0.2, 0)
    rock.scale = Vector3(1.4, 0.8, 1)
    var mat: StandardMaterial3D = StandardMaterial3D.new()
    mat.albedo_color = Color(0.35, 0.34, 0.3)
    rock.material_override = mat
    add_child(rock)

func _box(label: String, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
    var item: MeshInstance3D = MeshInstance3D.new()
    item.name = label
    var mesh: BoxMesh = BoxMesh.new()
    mesh.size = size
    item.mesh = mesh
    item.position = pos
    var mat: StandardMaterial3D = StandardMaterial3D.new()
    mat.albedo_color = color
    item.material_override = mat
    return item
