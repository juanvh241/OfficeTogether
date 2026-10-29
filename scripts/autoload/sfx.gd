extends Node
## Efectos de sonido sintetizados por código y música de fondo (menú y partida).
## Uso: Sfx.play("success") / Sfx.play_music("menu" o "gameplay")

const RATE: int = 22050
const VOICES: int = 8

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []

## Música de fondo: pistas en assets/audio/music y su volumen (dB). Tranquila, por debajo de los efectos.
const MUSIC: Dictionary = {
	"menu": {"path": "res://assets/audio/music/music menu.mp3", "db": -15.0},
	"gameplay": {"path": "res://assets/audio/music/music gameplay.mp3", "db": -18.0},
}
const MUSIC_FADE: float = 1.2
var _music_players: Array[AudioStreamPlayer] = []
var _music_key: String = ""


func _ready() -> void:
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_players.append(p)
	for i in 2:
		var mp := AudioStreamPlayer.new()
		mp.process_mode = Node.PROCESS_MODE_ALWAYS
		mp.volume_db = -60.0
		add_child(mp)
		_music_players.append(mp)
	play_music("menu")
	_streams["click"] = _tone(900.0, 700.0, 0.05, "sine", 0.35)
	_streams["tick"] = _tone(1300.0, 1000.0, 0.03, "sine", 0.22)
	_streams["success"] = _join([_tone(523.0, 523.0, 0.08, "sine", 0.4), _tone(784.0, 784.0, 0.16, "sine", 0.4)])
	_streams["clean"] = _tone(600.0, 1100.0, 0.18, "sine", 0.3, 0.12)
	_streams["fail"] = _tone(190.0, 120.0, 0.25, "square", 0.25)
	_streams["anger"] = _tone(420.0, 140.0, 0.38, "saw", 0.3)
	_streams["throw"] = _tone(300.0, 900.0, 0.3, "sine", 0.18, 0.5)
	_streams["land"] = _tone(170.0, 70.0, 0.14, "sine", 0.5, 0.3)
	_streams["break"] = _join([_tone(700.0, 520.0, 0.09, "square", 0.22), _tone(700.0, 520.0, 0.09, "square", 0.22)])
	_streams["alert"] = _join([_tone(440.0, 440.0, 0.1, "sine", 0.4), _tone(660.0, 660.0, 0.1, "sine", 0.4), _tone(880.0, 880.0, 0.22, "sine", 0.4)])
	_streams["over"] = _tone(320.0, 90.0, 0.8, "saw", 0.3)
	_streams["win"] = _join([_tone(523.0, 523.0, 0.1, "sine", 0.4), _tone(659.0, 659.0, 0.1, "sine", 0.4), _tone(784.0, 784.0, 0.1, "sine", 0.4), _tone(1047.0, 1047.0, 0.35, "sine", 0.4)])


func play(id: String, pitch: float = 1.0) -> void:
	if not _streams.has(id):
		return
	var chosen: AudioStreamPlayer = _players[0]
	for p in _players:
		if not p.playing:
			chosen = p
			break
	chosen.stream = _streams[id]
	chosen.pitch_scale = pitch
	chosen.play()


func _tone(f_start: float, f_end: float, duration: float, wave: String, volume: float, noise: float = 0.0) -> AudioStreamWAV:
	var count: int = int(RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	for i in count:
		var frac: float = float(i) / float(count)
		phase += lerpf(f_start, f_end, frac) / float(RATE)
		var cycle: float = fposmod(phase, 1.0)
		var s: float = 0.0
		match wave:
			"square":
				s = 1.0 if cycle < 0.5 else -1.0
			"saw":
				s = cycle * 2.0 - 1.0
			_:
				s = sin(phase * TAU)
		s = s * (1.0 - noise) + randf_range(-1.0, 1.0) * noise
		var attack: float = minf(1.0, float(i) / (RATE * 0.005))
		var env: float = attack * pow(1.0 - frac, 1.5)
		data.encode_s16(i * 2, clampi(int(s * env * volume * 32767.0), -32768, 32767))
	return _make_stream(data)


func _join(parts: Array[AudioStreamWAV]) -> AudioStreamWAV:
	var data := PackedByteArray()
	for p in parts:
		data.append_array(p.data)
	return _make_stream(data)


func _make_stream(data: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream


## Cambia la música de fondo con un fundido cruzado ("" la apaga). Si ya suena esa pista, no hace nada.
func play_music(key: String) -> void:
	if key == _music_key:
		return
	_music_key = key
	var outgoing: AudioStreamPlayer = _music_players[0] if _music_players[0].playing else null
	var incoming: AudioStreamPlayer = _music_players[1] if outgoing == _music_players[0] else _music_players[0]
	if outgoing == null and _music_players[1].playing:
		outgoing = _music_players[1]
		incoming = _music_players[0]
	if outgoing != null:
		var fade_out: Tween = create_tween()
		fade_out.tween_property(outgoing, "volume_db", -60.0, MUSIC_FADE)
		fade_out.tween_callback(outgoing.stop)
	if not MUSIC.has(key):
		return
	var info: Dictionary = MUSIC[key]
	var stream: AudioStream = load(info["path"]) as AudioStream
	if stream == null:
		return
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	incoming.stream = stream
	incoming.volume_db = -60.0
	incoming.play()
	var fade_in: Tween = create_tween()
	fade_in.tween_property(incoming, "volume_db", float(info["db"]), MUSIC_FADE)
