extends XRToolsPickable

@export var predkosc_ruchu: float = 1.2
@export var czas_zmiany_kierunku: float = 2.5
@export var nazwa_animacji: String = "dance"

@onready var anim_player: AnimationPlayer = $"animal-fox/AnimationPlayer"
@onready var audio_player: AudioStreamPlayer3D = get_node_or_null("AudioStreamPlayer3D")

var kierunek: Vector3 = Vector3.ZERO
var czy_zlapany: bool = false
var timer_ruchu: float = 0.0
var timer_dzwieku: float = 2.0

func _ready() -> void:
	super._ready()
	
	# Blokujemy przewracanie się lisa na bok podczas chodzenia
	axis_lock_angular_x = true
	axis_lock_angular_z = true
	
	# Podpinamy sygnały chwytu z XRToolsPickable
	picked_up.connect(_on_picked_up)
	dropped.connect(_on_dropped)
	
	if anim_player and anim_player.has_animation(nazwa_animacji):
		anim_player.play(nazwa_animacji)
	
	_losuj_kierunek()

func _physics_process(delta: float) -> void:
	# Gdy lis jest w dłoni, nie sterujemy jego ruchem
	if czy_zlapany:
		return
	
	timer_ruchu -= delta
	if timer_ruchu <= 0.0:
		_losuj_kierunek()
	
	# Obsługa losowego dźwięku co kilka sekund
	if audio_player and audio_player.stream:
		timer_dzwieku -= delta
		if timer_dzwieku <= 0.0:
			if not audio_player.playing:
				audio_player.play()
			timer_dzwieku = randf_range(3.0, 7.0)
	
	# Ruch w poziomie z zachowaniem grawitacji (linear_velocity.y)
	linear_velocity.x = kierunek.x * predkosc_ruchu
	linear_velocity.z = kierunek.z * predkosc_ruchu
	
	# Obrót lisa w stronę, w którą idzie
	if kierunek.length() > 0.1:
		var docelowy_kat = atan2(kierunek.x, kierunek.z)
		rotation.y = lerp_angle(rotation.y, docelowy_kat, 6.0 * delta)

func _losuj_kierunek() -> void:
	timer_ruchu = randf_range(1.5, czas_zmiany_kierunku)
	# 30% szans, że lis na chwilę stanie w miejscu
	if randf() < 0.3:
		kierunek = Vector3.ZERO
	else:
		var kat = randf_range(0.0, TAU)
		kierunek = Vector3(sin(kat), 0.0, cos(kat)).normalized()

func _on_picked_up(_pickable) -> void:
	czy_zlapany = true
	linear_velocity = Vector3.ZERO
	if audio_player and audio_player.stream and not audio_player.playing:
		audio_player.play()

func _on_dropped(_pickable) -> void:
	czy_zlapany = false
	_losuj_kierunek()
