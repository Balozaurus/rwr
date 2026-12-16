extends XRToolsPickable

signal dzwignia_przelaczona(wcisnieta: bool)

# Ustaw w Inspektorze dokładnie na węzeł samej rączki, np. ../lever/handle lub ../lever
@export var sciezka_do_wajchy: NodePath = NodePath("../lever/handle")
@export var os_obrotu: String = "x" # "x", "y" lub "z"
@export var kat_przechylu_deg: float = 60.0
@export var szybkosc_przechylu: float = 8.0

@onready var wajcha: Node3D = get_node_or_null(sciezka_do_wajchy)
@onready var pozycja_startowa: Vector3 = global_position

var wcisnieta: bool = false
var rotacja_bazowa: Vector3
var rotacja_docelowa: Vector3

func _ready() -> void:
	super._ready()
	enabled = true
	picked_up.connect(_on_dzwignia_zlapana)

	if wajcha:
		rotacja_bazowa = wajcha.rotation_degrees
		rotacja_docelowa = rotacja_bazowa

func _physics_process(delta: float) -> void:
	if wajcha:
		wajcha.rotation_degrees = wajcha.rotation_degrees.lerp(rotacja_docelowa, szybkosc_przechylu * delta)

	# Zawsze pilnujemy, żeby RigidBody3D został na swoim miejscu w podstawie
	global_position = pozycja_startowa
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO

func _on_dzwignia_zlapana(_pickable) -> void:
	wcisnieta = not wcisnieta
	rotacja_docelowa = rotacja_bazowa

	var zmiana: float = kat_przechylu_deg if wcisnieta else 0.0
	match os_obrotu.to_lower():
		"y":
			rotacja_docelowa.y = rotacja_bazowa.y + zmiana
		"z":
			rotacja_docelowa.z = rotacja_bazowa.z + zmiana
		_:
			rotacja_docelowa.x = rotacja_bazowa.x + zmiana

	dzwignia_przelaczona.emit(wcisnieta)
	call_deferred("drop")
