extends Node
## Efeitos sonoros e música gerados por código (nenhum arquivo de áudio necessário).

const RATE := 22050
const MUSIC_RATE := 16000

var sound_on := true
var _music_on := true
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _streams := {}
var _music_player: AudioStreamPlayer
var _music_stream: AudioStreamWAV


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_players.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -15.0
	add_child(_music_player)

	_streams["throw"] = _wav(_sweep(700.0, 1100.0, 0.07, 1, 0.22))
	_streams["move"] = _wav(_sweep(440.0, 560.0, 0.035, 1, 0.12))
	_streams["click"] = _wav(_sweep(900.0, 900.0, 0.03, 1, 0.18))
	var serve := _sweep(660.0, 660.0, 0.06, 1, 0.22)
	serve.append_array(_sweep(990.0, 990.0, 0.1, 1, 0.22))
	_streams["serve"] = _wav(serve)
	_streams["wrong"] = _wav(_sweep(190.0, 110.0, 0.28, 2, 0.35))
	var catch_snd := _sweep(1320.0, 1320.0, 0.05, 0, 0.4)
	catch_snd.append_array(_sweep(1760.0, 1760.0, 0.14, 0, 0.4))
	_streams["catch"] = _wav(catch_snd)
	_streams["crash"] = _wav(_sweep(0.0, 0.0, 0.3, 3, 0.45))
	_streams["waste"] = _wav(_sweep(300.0, 200.0, 0.15, 1, 0.18))
	_streams["gameover"] = _wav(_sweep(440.0, 90.0, 0.9, 2, 0.35))
	var burst := _sweep(0.0, 0.0, 0.25, 3, 0.4)
	burst.append_array(_sweep(120.0, 60.0, 0.4, 2, 0.4))
	_streams["burst"] = _wav(burst)
	_streams["tick"] = _wav(_sweep(520.0, 520.0, 0.12, 0, 0.4))
	_streams["go"] = _wav(_sweep(1040.0, 1040.0, 0.3, 0, 0.4))

	# A música é gerada em segundo plano para não travar a abertura.
	WorkerThreadPool.add_task(_build_music)


func play(sound_name: String) -> void:
	if not sound_on or not _streams.has(sound_name):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound_name]
	p.play()


func set_music(on: bool) -> void:
	_music_on = on
	if _music_player == null:
		return
	if on and _music_stream != null:
		if not _music_player.playing:
			_music_player.stream = _music_stream
			_music_player.play()
	else:
		_music_player.stop()


func _build_music() -> void:
	var stream := _gen_music()
	call_deferred("_on_music_ready", stream)


func _on_music_ready(stream: AudioStreamWAV) -> void:
	_music_stream = stream
	set_music(_music_on)


# wave: 0 = seno, 1 = quadrada, 2 = dente de serra, 3 = ruído
func _sweep(f0: float, f1: float, dur: float, wave: int, vol: float) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var k := float(i) / float(n)
		ph += lerpf(f0, f1, k) / RATE
		var s := 0.0
		match wave:
			0:
				s = sin(ph * TAU)
			1:
				s = 1.0 if fmod(ph, 1.0) < 0.5 else -1.0
			2:
				s = fmod(ph, 1.0) * 2.0 - 1.0
			_:
				s = randf() * 2.0 - 1.0
		var env := minf(1.0, float(i) / (RATE * 0.004)) * (1.0 - k)
		out[i] = s * env * vol
	return out


func _wav(samples: PackedFloat32Array, rate: int = RATE, loop: bool = false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w


## Trilha curta em lá menor (Am - F - G - E) em loop, estilo arcade assombrado.
func _gen_music() -> AudioStreamWAV:
	var step := 60.0 / 132.0 / 4.0
	var chords := [
		[110.0, 220.0, 261.63, 329.63],
		[87.31, 174.61, 261.63, 349.23],
		[98.0, 196.0, 246.94, 293.66],
		[82.41, 164.81, 246.94, 329.63],
	]
	var arp_order := [1, 2, 3, 2]
	var total_steps := chords.size() * 16
	var n := int(total_steps * step * MUSIC_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for i in n:
		var ts := float(i) / MUSIC_RATE
		var si := int(ts / step)
		var local := ts - si * step
		var chord: Array = chords[(si / 16) % chords.size()]
		var st := si % 16
		# baixo pulsando em colcheias
		var bass_f: float = chord[0] * (2.0 if (st / 2) % 4 == 3 else 1.0)
		var t8 := ts - float(si - si % 2) * step
		var bass_env := minf(1.0, t8 / 0.004) * exp(-t8 * 6.0)
		var bass := (1.0 if fmod(ts * bass_f, 1.0) < 0.5 else -1.0) * bass_env * 0.22
		# arpejo
		var arp_f: float = float(chord[arp_order[st % 4]]) * 2.0
		var arp_env := minf(1.0, local / 0.004) * exp(-local * 14.0)
		var arp := sin(ts * arp_f * TAU) * arp_env * 0.16
		# bumbo nos tempos 1 e 3
		var kick := 0.0
		if st % 8 == 0:
			var kf := lerpf(130.0, 45.0, minf(1.0, local / 0.1))
			kick = sin(local * kf * TAU) * exp(-local * 18.0) * 0.5
		# chimbal nos contratempos
		var hat := 0.0
		if st % 4 == 2:
			hat = (rng.randf() * 2.0 - 1.0) * exp(-local * 60.0) * 0.08
		out[i] = bass + arp + kick + hat
	return _wav(out, MUSIC_RATE, true)
