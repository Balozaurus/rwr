extends Node3D

@export var sciezka_do_dzwigni: NodePath
@export var sciezka_do_krat: NodePath = NodePath("gate")
@export var sciezka_do_kolizji: NodePath = NodePath("gate/AnimatableBody3D")
@export var sciezka_do_audio: NodePath = NodePath("AudioStreamPlayer3D")

@export var dzwiek_otwierania: AudioStream
@export var dzwiek_zamykania: AudioStream
@export var zatrzymaj_dzwiek_przy_zmianie: bool = true

@export var wysokosc_podniesienia: float = 2.5 # o ile metrów w górę mają wjechać kraty
@export var szybkosc_ruchu: float = 0.4
@export var czy_moze_sie_zamknac: bool = true

@onready var kraty: Node3D = get_node_or_null(sciezka_do_krat)
@onready var kolizja_body: Node3D = get_node_or_null(sciezka_do_kolizji)
@onready var audio_player: AudioStreamPlayer3D = get_node_or_null(sciezka_do_audio)

var _kraty_zamkniete: Vector3
var _kraty_docelowe: Vector3

var _kolizja_zamknieta: Vector3
var _kolizja_docelowa: Vector3
var _ma_kolizje: bool = false

var _otwarta: bool = false

func _ready() -> void:
	if kraty:
		_kraty_zamkniete = kraty.position
		_kraty_docelowe = _kraty_zamkniete
	else:
		push_warning("Brama: nie znaleziono węzła krat pod ścieżką: " + str(sciezka_do_krat))

	if kolizja_body:
		_ma_kolizje = true
		_kolizja_zamknieta = kolizja_body.position
		_kolizja_docelowa = _kolizja_zamknieta
		if kolizja_body is AnimatableBody3D:
			(kolizja_body as AnimatableBody3D).sync_to_physics = false

	if not audio_player:
		push_warning("Brama: nie znaleziono AudioStreamPlayer3D pod ścieżką: " + str(sciezka_do_audio))

	if sciezka_do_dzwigni != NodePath():
		var dzwignia := get_node_or_null(sciezka_do_dzwigni)
		if dzwignia and dzwignia.has_signal("dzwignia_przelaczona"):
			dzwignia.dzwignia_przelaczona.connect(_on_dzwignia_przelaczona)
		else:
			push_warning("Brama: nie znaleziono dźwigni lub sygnału 'dzwignia_przelaczona'.")

func _physics_process(delta: float) -> void:
	var krok := szybkosc_ruchu * delta

	if kraty:
		kraty.position = kraty.position.lerp(_kraty_docelowe, krok)

	if _ma_kolizje and kolizja_body:
		kolizja_body.position = kolizja_body.position.lerp(_kolizja_docelowa, krok)

func _on_dzwignia_przelaczona(wcisnieta: bool) -> void:
	if not czy_moze_sie_zamknac and _otwarta:
		return

	var zmieniono_stan := (_otwarta != wcisnieta)
	_otwarta = wcisnieta

	if _otwarta:
		_kraty_docelowe = _kraty_zamkniete + Vector3(0.0, wysokosc_podniesienia, 0.0)
		if _ma_kolizje:
			_kolizja_docelowa = _kolizja_zamknieta + Vector3(0.0, wysokosc_podniesienia, 0.0)
		if zmieniono_stan:
			_odtworz_dzwiek(dzwiek_otwierania)
	else:
		_kraty_docelowe = _kraty_zamkniete
		if _ma_kolizje:
			_kolizja_docelowa = _kolizja_zamknieta
		if zmieniono_stan:
			_odtworz_dzwiek(dzwiek_zamykania)

func _odtworz_dzwiek(strumien: AudioStream) -> void:
	if not audio_player or not strumien:
		return
	if zatrzymaj_dzwiek_przy_zmianie and audio_player.playing:
		audio_player.stop()
	audio_player.stream = strumien
	audio_player.play()
