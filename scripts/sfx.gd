extends Node
## Tiny procedural sound effects. No audio assets: PCM16 blips built at startup.

const RATE := 22050
const NOTES := {
	"click": [{"f": 520.0, "to": 620.0, "dur": 0.05, "wave": "sine", "vol": 0.35}],
	"queue": [
		{"f": 440.0, "to": 440.0, "dur": 0.05, "wave": "triangle", "vol": 0.4},
		{"f": 660.0, "to": 660.0, "dur": 0.06, "wave": "triangle", "vol": 0.4, "at": 0.05},
	],
	"sale": [
		{"f": 880.0, "to": 880.0, "dur": 0.06, "wave": "sine", "vol": 0.45},
		{"f": 1318.0, "to": 1318.0, "dur": 0.11, "wave": "sine", "vol": 0.45, "at": 0.06},
	],
	"buy": [
		{"f": 523.0, "to": 523.0, "dur": 0.06, "wave": "triangle", "vol": 0.45},
		{"f": 659.0, "to": 659.0, "dur": 0.06, "wave": "triangle", "vol": 0.45, "at": 0.06},
		{"f": 784.0, "to": 784.0, "dur": 0.12, "wave": "triangle", "vol": 0.45, "at": 0.12},
	],
	"error": [
		{"f": 196.0, "to": 160.0, "dur": 0.14, "wave": "square", "vol": 0.22},
	],
	"expire": [
		{"f": 392.0, "to": 294.0, "dur": 0.1, "wave": "triangle", "vol": 0.4},
		{"f": 262.0, "to": 196.0, "dur": 0.16, "wave": "triangle", "vol": 0.4, "at": 0.1},
	],
	"shift": [
		{"f": 660.0, "to": 880.0, "dur": 0.09, "wave": "sine", "vol": 0.3},
		{"f": 880.0, "to": 1100.0, "dur": 0.12, "wave": "sine", "vol": 0.3, "at": 0.09},
	],
	"day": [
		{"f": 523.0, "to": 523.0, "dur": 0.08, "wave": "sine", "vol": 0.35},
		{"f": 784.0, "to": 784.0, "dur": 0.14, "wave": "sine", "vol": 0.35, "at": 0.08},
	],
	"win": [
		{"f": 523.0, "to": 523.0, "dur": 0.1, "wave": "triangle", "vol": 0.45},
		{"f": 659.0, "to": 659.0, "dur": 0.1, "wave": "triangle", "vol": 0.45, "at": 0.1},
		{"f": 784.0, "to": 784.0, "dur": 0.1, "wave": "triangle", "vol": 0.45, "at": 0.2},
		{"f": 1047.0, "to": 1047.0, "dur": 0.3, "wave": "triangle", "vol": 0.45, "at": 0.3},
	],
	"lose": [
		{"f": 392.0, "to": 330.0, "dur": 0.16, "wave": "triangle", "vol": 0.4},
		{"f": 294.0, "to": 220.0, "dur": 0.28, "wave": "triangle", "vol": 0.4, "at": 0.16},
	],
}

var volume := 0.7
var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	for name in NOTES.keys():
		_streams[name] = _build(NOTES[name])


func set_volume(v: float) -> void:
	volume = clampf(v, 0.0, 1.0)


func play(name: String) -> void:
	if volume <= 0.001 or not _streams.has(name) or _players.is_empty():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[name]
	p.volume_db = linear_to_db(clampf(volume, 0.0001, 1.0))
	p.play()


func _build(notes: Array) -> AudioStreamWAV:
	var total := 0.0
	for n in notes:
		var end_t: float = float(n.get("at", 0.0)) + float(n.dur)
		if end_t > total:
			total = end_t
	var count := int(ceil(total * RATE))
	var buf := PackedFloat32Array()
	buf.resize(count)
	for n in notes:
		var start_i := int(float(n.get("at", 0.0)) * RATE)
		var dur: float = float(n.dur)
		var n_count := int(ceil(dur * RATE))
		var f0: float = float(n.f)
		var f1: float = float(n.get("to", f0))
		var wave: String = n.wave
		var vol: float = float(n.vol)
		var phase := 0.0
		for i in range(n_count):
			var idx := start_i + i
			if idx >= count:
				break
			var t := float(i) / float(n_count)
			var freq := lerpf(f0, f1, t)
			phase += TAU * freq / float(RATE)
			var s := 0.0
			match wave:
				"square":
					s = 1.0 if sin(phase) >= 0.0 else -1.0
				"triangle":
					s = 2.0 / PI * asin(sin(phase))
				_:
					s = sin(phase)
			var env := minf(1.0, float(i) / (0.004 * RATE)) * (1.0 - t) * (1.0 - t * 0.4)
			buf[idx] += s * env * vol
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var v := int(clampf(buf[i], -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = bytes
	return wav
