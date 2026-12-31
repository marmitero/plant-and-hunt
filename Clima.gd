extends RefCounted
# O boletim não depende da ordem de atualização dos jogadores ou do comércio.
const ART=preload("res://arte/clima.png")
enum { CLEAR, FOG, DRIZZLE, RAIN, STORM, SNOW }
const NAMES=["Tempo aberto","Neblina","Garoa","Chuva","Temporal","Neve"]
const CHANCE=[29,21,24,18]
const TINT=[Color.WHITE,Color.WHITE,Color(.84,.91,.98),Color(.69,.81,.94),Color(.52,.64,.83),Color(.87,.93,1.)]
const MAX_TRAILS=64
var trails=[]
var last={}
var day=-1

static func season(date):return ((date-1)/28)%4
static func wet_on(world,date):
	return date>1 and absi(hash(Vector3i(world,date,723)))%100<CHANCE[season(date)]
static func kind(world,date,wet,minutes):
	var epoch=season(date)
	var roll=absi(hash(Vector3i(world,date,927)))%100
	if not wet:
		if minutes<505. and roll<[44,14,78,42][epoch]:return FOG
		return CLEAR
	if epoch==3:return SNOW
	if roll<[8,56,17][epoch]:return STORM
	if roll<[64,67,45][epoch]:return DRIZZLE
	return RAIN
static func forecast(world,date):
	return kind(world,date,wet_on(world,date),360.)
static func report(world,date):
	var k=forecast(world,date)
	return "Neblina cedo, depois tempo aberto" if k==FOG else NAMES[k]
static func current(game):
	var s=game.town.s
	return kind(game.worldseed,s.day,s.rain,s.time)

static func liquid(k):return k>=DRIZZLE and k<=STORM
static func fog_strength(k,minutes):
	if k==FOG:return 1.-smoothstep(406.,505.,minutes)
	return [0.,0.,.38,.22,.35,.26][k]
static func flash(clock):
	# Um clarão isolado, de subida e queda suaves, antes do trovão distante.
	var t=fposmod(clock,19.)
	return smoothstep(2.1,2.46,t)*(1.-smoothstep(2.46,3.4,t))

func reset():
	trails.clear();last.clear();day=-1

func step(game):
	var s=game.town.s
	var k=current(game)
	if day!=s.day or not game.effects or (k<SNOW and not liquid(k)):
		reset();day=s.day
		if not game.effects or k<DRIZZLE:return
	while trails and game.clock-trails[0][0]>trails[0][5]:trails.pop_front()
	for actor in game.party:
		var zone=actor.zoneid
		var pos=actor.street
		var old=last.get(actor.id,[])
		if old.is_empty() or old[0]!=zone or pos.distance_squared_to(old[1])>32*32:
			last[actor.id]=[zone,pos,1]
			continue
		var delta=pos-old[1]
		if delta.length_squared()<81:continue
		last[actor.id]=[zone,pos,-old[2]]
		var cell=game.tile(pos)
		if game.town.ground(cell,zone)!="." or (zone and s.tilled.has(cell)):continue
		var side=delta.normalized().orthogonal()*2.5*old[2]
		var angle=posmod(roundi(delta.angle()*4./PI),8)
		trails.append([game.clock,zone,(pos+side).round(),angle,k==SNOW,6.4 if k==SNOW else 1.25])
		if trails.size()>MAX_TRAILS:trails.pop_front()

static func stamp(v,xy,x,y,w,h,opacity,scale_px=0):
	var z=v.z if not scale_px else scale_px
	if opacity<.008 or xy.x>v.w or xy.y>720 or xy.x+w*z<0 or xy.y+h*z<0:return
	xy=xy.round()
	v.dst.draw_texture_rect_region(ART,Rect2(xy.x,xy.y,w*z,h*z),Rect2(x,y,w,h),Color(1,1,1,opacity))
	if v.g.capture:v.records.append(["C",xy.x,xy.y,x,y,w,h,z,0,opacity])

func ground(v,zone,k):
	if liquid(k):
		var town=v.g.town
		var a=Vector2i(((v.cam/v.z-Vector2.ONE*24)/48).floor())
		var b=Vector2i((((v.cam+v.size)/v.z+Vector2.ONE*24)/48).ceil())
		var tick=v.g.clock if v.g.effects else 0.
		for y in range(a.y,b.y):
			for x in range(a.x,b.x):
				var h=absi(hash(Vector3i(x,y,zone)))
				var cell=Vector2i(x*3+h%3,y*3+(h>>7)%3)
				var material=town.ground(cell,zone)
				if material=="#" or (zone and town.s.tilled.has(cell)):continue
				var pos=v.g.pos(cell)
				var pt=v.point(pos)
				var bridge=zone==0 and cell.x>=44 and cell.x<66 and (absi(cell.y-24)<=1 or absi(cell.y-48)<=1)
				if material in [".","="] and not bridge and h%8<k-1:
					var frame=(int(tick*10.)+h)%8 if v.g.effects else 5
					stamp(v,pt-Vector2(20,20)*v.z,40*frame,40*((h>>4)%2),40,40,.64 if k==DRIZZLE else .94)
				if not v.g.effects:continue
				var t=fposmod(tick*(1.+.17*(h%5))+h%821*.07,1.36 if k==DRIZZLE else .84)
				var water=material=="~"
				if (water and t<.49) or t<.25:
					var f=mini(7,int(t*(16 if water else 32)))
					stamp(v,pt-Vector2(12,12)*v.z,24*f,104 if water else 80,24,24,.91)
		if v.lantern_amount>.05:
			for lamp in v.lit_posts:
				stamp(v,lamp-Vector2(32,11)*v.z,int(tick*7)%8*64,192,64,48,v.lantern_amount)
	if not v.g.effects:return
	for mark in trails:
		if mark[1]!=zone:continue
		var age=v.g.clock-mark[0]
		var pos=v.point(mark[2])-Vector2(12,12)*v.z
		stamp(v,pos,mark[3]*24,176 if mark[4] else 152,24,24,1.-smoothstep(mark[5]*.37,mark[5],age))
		if not mark[4] and age<.28:stamp(v,pos,192+24*int(age*28),152,24,24,.94-age*3)

static func mist(v,k,zone):
	var power=fog_strength(k,v.g.town.s.time)
	if power<=0. or not v.g.effects:return
	var t=v.g.clock
	var cold=int(k==SNOW or v.sky_light.night>.5)
	var a=Vector2i(((v.cam/v.z-Vector2(250,127))/Vector2(210,114)).floor())
	var b=Vector2i((((v.cam+v.size)/v.z+Vector2(250,127))/Vector2(210,114)).ceil())
	for j in range(a.y,b.y):
		for i in range(a.x,b.x):
			var h=absi(hash(Vector3i(i,j,zone+73)))
			var centre=Vector2(i*210+h%100,j*114+(h>>5)%61)
			centre.x+=sin(t*.14+(h%411))*53
			centre.y+=sin(t*.21+(h%21))*8
			var xy=v.point(centre-Vector2(128,64))
			stamp(v,xy,cold*256,288,256,128,power*(.32+.09*sin(t*.24+h%96)))
	var haze=Color(.69,.79,.87,.115*power*(1.-v.sky_light.night*.64))
	v.rect(0,0,v.w,720,haze)

# A posição de cada gota é definida no mundo. Duas câmeras recortam a mesma frente.
static func fall(v,k,zone):
	if k<DRIZZLE or not v.g.effects:return
	var snow=k==SNOW
	var t=v.g.clock
	var intensity=.86+.1*sin(t*.71)+.04*cos(t*1.37)
	for plane in 2:
		var stride=[0,0,48,35,28,45][k]+plane*13
		var span=Vector2(stride,stride*.82)
		var speed=[0.,0.,116.,189.,242.,21.][k]*(1.+.5*plane)
		var drift=Vector2(-speed*[0.,0.,.13,.24,.43,.43][k],speed)*t
		var margin=Vector2(32,24)
		var start=Vector2i(((v.cam/v.z-drift-margin)/span).floor())
		var end=Vector2i((((v.cam+v.size)/v.z-drift+margin)/span).ceil())
		for j in range(start.y,end.y):
			for i in range(start.x,end.x):
				var h=absi(hash(Vector3i(i,j,zone+plane*17+534)))
				if (h%100)*.01>intensity:continue
				var loc=Vector2(i+(h>>8)%271/271.,j+(h>>18)%509/509.)*span+drift
				var opacity=(.39+plane*.26)*(.63+(h%39)*.01)
				var frame=(k-DRIZZLE)*2+plane
				if snow:
					var wave=t*(.83+(h%7)*.14)+h%813
					loc+=Vector2(sin(wave)*(6+plane*4),cos(wave*1.3)*2.7)
					frame=6+plane+int(h%4==0)+int(plane==1 and h%12==0)
					opacity+=.19
				else:
					opacity*=.78-.3*v.sky_light.night
				stamp(v,v.point(loc)-Vector2(12,12)*v.z,frame*24,128,24,24,opacity)

# O som pertence ao mundo, mesmo quando há duas câmeras.
var sounds=[]
var last_thunder=-1
func setup_audio(host):
	for clip in ["chuva","vento","trovao"]:
		var channel=AudioStreamPlayer.new()
		channel.stream=load("res://arte/"+clip+".ogg")
		channel.stream.loop=clip!="trovao"
		channel.volume_db=-60.
		host.add_child(channel)
		sounds.append(channel)

static func levels(k):
	match k:
		DRIZZLE:return [-23.,-60.]
		RAIN:return [-17.,-27.]
		STORM:return [-13.,-15.]
		SNOW:return [-60.,-21.]
	return [-60.,-60.]

func mix_weather(game,dt):
	var k=current(game) if game.scene=="play" and game.town.s.up else CLEAR
	var targets=levels(k)
	for i in 2:
		var channel=sounds[i]
		if targets[i]>-60. and not channel.playing:channel.play()
		if not channel.playing:continue
		channel.volume_db=move_toward(channel.volume_db,targets[i],dt*52.)
		if channel.volume_db<=-60.:channel.stop()
	var rumble=sounds[2]
	var phase=fposmod(game.clock,19.)
	var cycle=floori(game.clock/19.)
	if k!=STORM:
		if rumble.playing:rumble.stop()
	elif phase>=3.4 and phase<3.65 and cycle!=last_thunder:
		last_thunder=cycle
		rumble.volume_db=-9.
		rumble.play()
