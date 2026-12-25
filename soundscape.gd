extends AudioStreamPlayer
const CREATION:=27 # A Name in the Book
var track:=-1
var music:=true
var effects:=true
var fade:Tween
var outgoing:AudioStreamPlayer

const PROPHECY="res://audio/prophecy.ogg"
const SCORE_DB=-19.0
const UNDER_FANFARE=-47.0
var fanfare:AudioStreamPlayer

# The player is a child of the persistent music node. A reward can close
# its dialog or change locations without cutting the phrase off.
func prophecy():
	if not music:return
	var clip=load(PROPHECY) if ResourceLoader.exists(PROPHECY) else AudioStreamOggVorbis.load_from_file(PROPHECY)
	if not clip:return
	stop_prophecy()
	end_fade()
	clip.loop=false
	fanfare=AudioStreamPlayer.new()
	fanfare.name="ProphecyFanfare"
	fanfare.stream=clip
	fanfare.volume_db=-15
	add_child(fanfare)
	fanfare.finished.connect(finish_prophecy.bind(fanfare),CONNECT_ONE_SHOT)
	fade=create_tween()
	fade.tween_property(self,"volume_db",UNDER_FANFARE,.18)
	fanfare.play()

func finish_prophecy(player):
	if player!=fanfare:return
	player.queue_free()
	fanfare=null
	end_fade()
	fade=create_tween()
	fade.tween_property(self,"volume_db",SCORE_DB,1.15)

func stop_prophecy():
	if not is_instance_valid(fanfare):return
	end_fade()
	fanfare.stop()
	fanfare.queue_free()
	fanfare=null
	volume_db=SCORE_DB

var profiles={}
func location(c):
	var m=profiles.get(c.get("module",""),{})
	change(int(m.get("music",{}).get(c.get("location",""),m.get("rules",{}).get("music",22))))

func scene(c,title:String,npc:String=""):
	if profiles.get(c.get("module",""),{}).get("driver")=="valley" and (npc=="strahd:final" or title in ["Strahd","Strahd von Zarovich","Dinner with Strahd","The lord of Ravenloft"]):
		change(20)
	elif npc in ["strahd:Arik","strahd:N2","strahd:ismark","welton:Willen"] or ["blue water inn","blood of the vine","shepherd’s crook","tavern"].any(func(t):return t in title.to_lower()):
		change(14)
	else:location(c)

func battle(units,barovia):
	if units.any(func(u):return not u.hero and u.get("kind","")=="Strahd von Zarovich"):change(20)
	else:change(23 if barovia else 19)

func result(won:bool):
	change(25 if won else 26)

func end_fade():
	if fade and fade.is_valid():fade.kill()
	if is_instance_valid(outgoing):
		outgoing.stop()
		outgoing.queue_free()
		outgoing=null

func change(id:int):
	if track==id: return
	var path="res://audio/theme%d.ogg"%id
	var next=load(path) if ResourceLoader.exists(path) else AudioStreamOggVorbis.load_from_file(path)
	if not next:return
	end_fade()
	if playing and music and not is_instance_valid(fanfare):
		outgoing=AudioStreamPlayer.new()
		outgoing.stream=stream
		outgoing.volume_db=volume_db
		add_child(outgoing)
		outgoing.play(get_playback_position())
	track=id
	stream=next
	stream.loop=true
	volume_db=UNDER_FANFARE if is_instance_valid(fanfare) else SCORE_DB
	if not music or DisplayServer.get_name()=="headless":return
	play()
	if outgoing:
		volume_db=-45
		fade=create_tween().set_parallel()
		fade.tween_property(self,"volume_db",SCORE_DB,.65)
		fade.tween_property(outgoing,"volume_db",-55.0,.8)
		fade.chain().tween_callback(outgoing.queue_free)
var xp_queued=false
var xp_cues=0
func experience():
	# Four party recipients share one reward sound, even across a UI rebuild.
	if xp_queued:return
	xp_queued=true
	call_deferred("_experience")
func _experience():
	xp_queued=false
	xp_cues+=1
	cue("xp_gain")

func cue(key:String):
	if not effects or DisplayServer.get_name()=="headless": return
	var p:=AudioStreamPlayer.new()
	add_child(p)
	p.stream=load("res://audio/"+key+".wav")
	p.volume_db=-12
	p.finished.connect(p.queue_free)
	p.play()
func toggle(b:Button,score:bool):
	if score:
		stop_prophecy()
		end_fade()
		volume_db=SCORE_DB
		music=not music
		if music and DisplayServer.get_name()!="headless": play()
		else: stop()
		b.text="Music  •  "+("On" if music else "Off")
	else:
		effects=not effects
		b.text="Effects  •  "+("On" if effects else "Off")
