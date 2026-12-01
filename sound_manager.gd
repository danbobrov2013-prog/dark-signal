extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — звуки
#  Все звуки синтезируются через AudioStreamGenerator:
#  сканер, касса, ошибка, события. Без внешних файлов.
# ============================================================

const SAMPLE_RATE := 22050.0
const VOICES := 4

var players: Array = []
var playbacks: Array = []
var voices: Array = []


func setup(parent: Node) -> void:
	players.clear()
	playbacks.clear()
	voices.clear()
	for _i in range(VOICES):
		var player := AudioStreamPlayer.new()
		player.name = "SynthVoice%d" % players.size()
		player.volume_db = -4.0
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = SAMPLE_RATE
		gen.buffer_length = 0.18
		player.stream = gen
		parent.add_child(player)
		player.play()
		players.append(player)
		playbacks.append(player.get_stream_playback())
		voices.append({})


func play(kind: String) -> void:
	if playbacks.is_empty():
		return
	var preset := _preset(kind)
	var index := _free_voice()
	voices[index] = {
		"freq0": float(preset["freq0"]),
		"freq1": float(preset["freq1"]),
		"dur": maxf(0.03, float(preset["dur"])),
		"t": 0.0,
		"phase": 0.0,
		"amp": float(preset["amp"]),
		"square": bool(preset.get("square", false)),
	}


func update(_delta: float) -> void:
	for i in range(playbacks.size()):
		var playback: Variant = playbacks[i]
		if playback == null:
			continue
		var frames: int = playback.get_frames_available()
		if frames <= 0:
			continue
		var voice: Dictionary = voices[i]
		var buf := PackedVector2Array()
		buf.resize(frames)
		var t := float(voice.get("t", 0.0))
		var dur := float(voice.get("dur", 0.0))
		var phase := float(voice.get("phase", 0.0))
		var freq0 := float(voice.get("freq0", 0.0))
		var freq1 := float(voice.get("freq1", 0.0))
		var amp := float(voice.get("amp", 0.0))
		var square := bool(voice.get("square", false))
		for f in range(frames):
			var sample := 0.0
			if t < dur:
				var k := t / dur if dur > 0.0 else 1.0
				var freq := lerpf(freq0, freq1, k)
				phase += TAU * freq / SAMPLE_RATE
				if phase > TAU:
					phase -= TAU
				var wave := sin(phase)
				if square:
					wave = 1.0 if wave >= 0.0 else -1.0
				var env := 1.0
				if t < 0.012:
					env = t / 0.012
				elif t > dur - 0.05:
					env = maxf(0.0, (dur - t) / 0.05)
				sample = wave * amp * env
				t += 1.0 / SAMPLE_RATE
			buf[f] = Vector2(sample, sample)
		playback.push_buffer(buf)
		if t >= dur:
			voices[i] = {}
		else:
			voice["t"] = t
			voice["phase"] = phase


func _free_voice() -> int:
	for i in range(voices.size()):
		if (voices[i] as Dictionary).is_empty():
			return i
	return 0


func _preset(kind: String) -> Dictionary:
	match kind:
		"scan":
			return {"freq0": 940.0, "freq1": 1180.0, "dur": 0.07, "amp": 0.22}
		"cash":
			return {"freq0": 660.0, "freq1": 990.0, "dur": 0.18, "amp": 0.24}
		"ok":
			return {"freq0": 520.0, "freq1": 780.0, "dur": 0.13, "amp": 0.20}
		"error":
			return {"freq0": 190.0, "freq1": 140.0, "dur": 0.18, "amp": 0.22, "square": true}
		"hire":
			return {"freq0": 440.0, "freq1": 700.0, "dur": 0.22, "amp": 0.20}
		"delivery":
			return {"freq0": 300.0, "freq1": 520.0, "dur": 0.26, "amp": 0.22}
		"event":
			return {"freq0": 500.0, "freq1": 900.0, "dur": 0.30, "amp": 0.24}
		"door":
			return {"freq0": 260.0, "freq1": 220.0, "dur": 0.10, "amp": 0.16}
		_:
			return {"freq0": 600.0, "freq1": 600.0, "dur": 0.08, "amp": 0.18}
