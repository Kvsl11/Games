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
var _amb_player: AudioStreamPlayer
var _amb_stream: AudioStreamWAV


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_players.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -15.0
	add_child(_music_player)

	var hit := _noise(0.09, 0.5, 0.35)
	hit.append_array(_sweep(120.0, 60.0, 0.12, 0, 0.5))
	_streams["hit"] = _wav(hit)
	_streams["swing"] = _wav(_noise(0.13, 0.28, 0.75))
	_streams["dodge"] = _wav(_noise(0.2, 0.22, 0.85))
	_streams["hurt"] = _wav(_sweep(240.0, 90.0, 0.22, 2, 0.32))
	_streams["shot"] = _wav(_noise(0.18, 0.6, 0.25))
	_streams["magic"] = _wav(_sweep(300.0, 900.0, 0.3, 0, 0.3))
	_streams["lunge"] = _wav(_sweep(110.0, 70.0, 0.35, 2, 0.35))
	_streams["blink"] = _wav(_sweep(1200.0, 200.0, 0.18, 0, 0.25))
	var howl := _sweep(260.0, 520.0, 0.5, 2, 0.25)
	howl.append_array(_sweep(520.0, 380.0, 0.8, 2, 0.25))
	_streams["howl"] = _wav(howl)
	_streams["death"] = _wav(_noise(0.4, 0.35, 0.15))
	var bell := _sweep(110.0, 105.0, 1.6, 0, 0.5)
	_streams["player_death"] = _wav(bell)
	var chime := _sweep(660.0, 660.0, 0.15, 0, 0.3)
	chime.append_array(_sweep(990.0, 990.0, 0.4, 0, 0.3))
	_streams["lamp"] = _wav(chime)
	_streams["heal"] = _wav(_sweep(400.0, 800.0, 0.35, 0, 0.3))
	var sparkle := PackedFloat32Array()
	for f in [880.0, 1175.0, 1568.0]:
		sparkle.append_array(_sweep(f, f, 0.08, 0, 0.25))
	_streams["echoes"] = _wav(sparkle)
	var arp := PackedFloat32Array()
	for f in [293.66, 349.23, 440.0, 587.33]:
		arp.append_array(_sweep(f, f, 0.12, 1, 0.18))
	_streams["levelup"] = _wav(arp)
	_streams["victory"] = _wav(arp)
	var quest := _sweep(440.0, 440.0, 0.15, 0, 0.3)
	quest.append_array(_sweep(660.0, 660.0, 0.35, 0, 0.3))
	_streams["quest"] = _wav(quest)
	var drum := PackedFloat32Array()
	for i in 3:
		drum.append_array(_sweep(90.0, 40.0, 0.3, 0, 0.6))
	_streams["boss"] = _wav(drum)
	_streams["thunder"] = _wav(_noise(1.6, 0.4, 0.04))
	_streams["click"] = _wav(_sweep(600.0, 420.0, 0.05, 0, 0.18))
	var step := _noise(0.07, 0.35, 0.12)
	step.append_array(_sweep(70.0, 50.0, 0.05, 0, 0.2))
	_streams["step"] = _wav(step)
	_amb_player = AudioStreamPlayer.new()
	_amb_player.volume_db = -20.0
	add_child(_amb_player)

	# A música é gerada em segundo plano para não travar a abertura.
	WorkerThreadPool.add_task(_build_music)


func play(sound_name: String) -> void:
	if not sound_on or not _streams.has(sound_name):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound_name]
	p.play()


## Chuva e vento contínuos (ruído filtrado em loop).
func set_ambience(on: bool) -> void:
	if _amb_player == null:
		return
	if not on or not sound_on:
		_amb_player.stop()
		return
	if _amb_stream == null:
		var n := RATE * 4
		var out := PackedFloat32Array()
		out.resize(n)
		var y := 0.0
		var w := 0.0
		for i in n:
			var k := float(i) / n
			y += (randf() * 2.0 - 1.0 - y) * 0.5
			w += (randf() * 2.0 - 1.0 - w) * 0.01
			var gust := 0.6 + 0.4 * sin(k * TAU)
			out[i] = y * 0.18 + w * 2.2 * gust
		# cruza o fim com o começo para o loop não estalar
		var fade := RATE / 5
		for i in fade:
			var a := float(i) / fade
			out[n - fade + i] = out[n - fade + i] * (1.0 - a) + out[i] * a
		_amb_stream = _wav(out, RATE, true)
	if not _amb_player.playing:
		_amb_player.stream = _amb_stream
		_amb_player.play()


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


# ruído filtrado: smooth perto de 0 = grave (trovão), perto de 1 = agudo (golpe no ar)
func _noise(dur: float, vol: float, smooth: float) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var y := 0.0
	for i in n:
		var k := float(i) / float(n)
		y += (randf() * 2.0 - 1.0 - y) * smooth
		var env := minf(1.0, float(i) / (RATE * 0.004)) * (1.0 - k) * (1.0 - k)
		out[i] = y * env * vol * (1.0 + (1.0 - smooth) * 2.0)
	return out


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


## Trilha curta em ré menor (Dm - Bb - Gm - A) em loop, clima gótico.
func _gen_music() -> AudioStreamWAV:
	var step := 60.0 / 112.0 / 4.0
	var chords := [
		[73.42, 146.83, 174.61, 220.0],
		[58.27, 116.54, 146.83, 174.61],
		[98.0, 196.0, 233.08, 293.66],
		[110.0, 220.0, 277.18, 329.63],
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
		# órgão sustentado (acorde inteiro, ataque lento)
		var bar_t := fmod(ts, step * 16.0)
		var pad_env := minf(1.0, bar_t / 0.6) * 0.06
		var pad := 0.0
		for ci in [1, 2, 3]:
			var pf: float = float(chord[ci])
			pad += sin(ts * pf * TAU) + 0.3 * sin(ts * pf * 2.0 * TAU)
		out[i] = bass + arp + kick + hat + pad * pad_env
	return _wav(out, MUSIC_RATE, true)
