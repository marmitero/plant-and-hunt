extends RefCounted
# Estado visual compartilhado entre as câmeras. Nenhum sorteio afeta o mundo salvo.
const FIELD=preload("res://Prado.gd").ROWS
const ART=preload("res://arte/brisa.png")
const POSES=preload("res://arte/rajadas.png")
const PERCH=[
	[Vector2i(24,27),Vector2i(35,30),Vector2i(18,33),Vector2i(46,24),Vector2i(69,25),Vector2i(48,43),Vector2i(20,45),Vector2i(32,14),Vector2i(43,34)],
	[Vector2i(33,26),Vector2i(46,24),Vector2i(37,31),Vector2i(17,23),Vector2i(56,28),Vector2i(63,16),Vector2i(16,45),Vector2i(51,46),Vector2i(35,52),Vector2i(30,16)]
]
var flights={}
var debris=[]
func scatter(pos,kind,time):
	if kind>2 and kind!=6:return
	if debris.size()>=8:debris.pop_front()
	debris.append([pos,kind,time])
const FLIGHT=1.75
const AWAY=6.5
const LAND=1.4

static func gust(pos,clock,wet):
	# A frente de vento avança do oeste em tempo aberto. Na chuva acompanha as gotas.
	var sign_x=-1. if wet else 1.
	var t=clock*(1.4 if wet else 1.)-sign_x*pos.x*.006-pos.y*.002
	var pulse=pow(.5+.5*sin(1.31*t+.52*sin(t*.64)),2)
	return sign_x*clampf((.45 if wet else .13)+pulse*.61+.29*sin(t*2.9)+.08*sin(pos.y*.06+t*4.7),-1.,1.)

static func bend_at(pos,clock,wet,kind):
	var gain=2.15 if kind==1 else 3.
	return clampi(roundi(gust(pos,clock,wet)*gain),-3,3)

static func swish(pos,zone,party,bend):
	for actor in party:
		if actor.zoneid!=zone:continue
		var d=pos-actor.street
		if absf(d.y)>12 or absf(d.x)>17:continue
		var contact=(1.-smoothstep(3.,17.,absf(d.x)))*(1.-smoothstep(5.,12.,absf(d.y)))
		bend=lerpf(bend,3. if d.x>=0 else -3.,contact)
	return roundi(bend)

static func daylight(s):
	return s.time>=408. and s.time<1090. and not s.rain

static func at_perch(zone,i,clock):
	var home=Vector2(PERCH[zone][i])*16+Vector2(8,9)
	var phase=clock+i*3.713+zone
	var hop=clampf(fposmod(phase,4.8)*3.,0.,1.)-clampf((fposmod(phase,4.8)-2.4)*3.,0.,1.)
	return home+Vector2(round(6*hop-3),-round(4*sin(hop*PI)))

func step(game,s):
	if not game.effects:debris.clear()
	while debris and game.clock-debris[0][2]>1.2:debris.pop_front()
	if not game.effects or not daylight(s):
		flights.clear()
		return
	for zone in 2:
		for i in PERCH[zone].size():
			var id=zone*16+i
			var cell=PERCH[zone][i]
			if zone and s.tilled.has(cell):
				flights.erase(id)
				continue
			var pos=at_perch(zone,i,game.clock)
			var near_actor=null
			for actor in game.party:
				if actor.zoneid==zone and pos.distance_squared_to(actor.street)<42*42:
					near_actor=actor
					break
			if flights.has(id):
				var dt=game.clock-flights[id][0]
				if near_actor and dt>=FLIGHT+AWAY-.1:
					if dt>FLIGHT+AWAY:
						# Ao espantar a ave na descida, ela inverte o trajeto sem saltar.
						var progress=clampf((dt-FLIGHT-AWAY)/LAND,0.,1.)
						flights[id]=[game.clock-(1.-progress)*FLIGHT,flights[id][1],pos]
					else:flights[id][0]=game.clock-FLIGHT
				elif dt>=FLIGHT+AWAY+LAND:flights.erase(id)
			elif near_actor:
				var direction=1 if pos.x>=near_actor.street.x else -1
				flights[id]=[game.clock,direction,pos]

func populate(view,objects):
	var zone=view.p.zoneid
	var s=view.g.town.s
	var season=view.g.town.season()
	var a=view.cam/view.z-Vector2(55,55)
	var b=(view.cam+view.size)/view.z+Vector2(55,55)
	var rows=FIELD[zone]
	for y in range(maxi(0,floori(a.y/16)),mini(rows.size(),ceili(b.y/16))):
		for x in rows[y]:
			if x*16<a.x-16 or x*16>b.x:continue
			var cell=Vector2i(x,y)
			if zone and s.tilled.has(cell):continue
			var h=absi(hash(cell))
			if season==3 and h%3!=0:continue
			var kind=[0,0,0,1,2,3,3][(h>>4)%7]
			var pos=Vector2(x*16+7+h%3,y*16+8+(h>>9)%5)
			objects.append([pos.y,pos.x,"tuft",kind])
			if not view.g.effects or s.rain or season==3:continue
			if daylight(s) and kind in [1,2] and h%10==0:
				objects.append([pos.y+2,pos.x,"pollinator",h%997])
			elif view.sky_light.night>.25 and h%(10 if season==1 else 15)==0:
				objects.append([pos.y+2,pos.x,"spark",h%991])
	if not view.g.effects or not daylight(s):return
	for i in PERCH[zone].size():
		if flights.has(zone*16+i) or (zone and s.tilled.has(PERCH[zone][i])):continue
		var loc=at_perch(zone,i,view.g.clock)
		if loc.x<a.x or loc.y<a.y or loc.x>b.x or loc.y>b.y:continue
		objects.append([loc.y,loc.x,"songbird",i])

static func stamp(view,at,frame,row,opacity=1.):
	var z=view.z
	var xy=at.round()-Vector2(12,12)*z
	if xy.x>view.w or xy.x< -24*z or xy.y>720 or xy.y< -24*z or opacity<.01:return
	view.dst.draw_texture_rect_region(ART,Rect2(xy,Vector2(24,24)*z),Rect2(frame*24,row*24,24,24),Color(1,1,1,opacity))
	if view.g.capture:view.records.append(["A",xy.x,xy.y,frame*24,row*24,24,24,z,0,opacity])

static func small_life(view,pt,tag,id,season):
	var z=view.z
	var clock=view.g.clock
	var t=clock+id*.731
	match tag:
		"tuft":
			var bend=0
			if view.g.effects:
				var loc=(pt+view.cam)/z
				bend=swish(loc,view.p.zoneid,view.g.party,bend_at(loc,clock,view.g.town.s.rain,6))
			stamp(view,pt,3+bend,season*4+id)
		"songbird":
			var facing=8 if sin(t*.91)<0 else 0
			view.shadow(pt.x,pt.y,6,1)
			stamp(view,pt-Vector2(0,6*z),facing+int(t*5)%8,17)
		"pollinator":
			var glide=.5+.5*sin(t*1.15)
			var pos=pt+Vector2(26*sin(t*1.83)*glide,-13-glide*(19+6*sin(t*4.1)))*z
			var bee=id%3==0
			var f=int(t*22)%4 if bee else (id%4)*4+[0,1,2,3,2,1][int(t*16)%6]
			stamp(view,pos,f,20 if bee else 16)
		"spark":
			for j in 2:
				var u=t+j*2.97
				var fire=pt+Vector2(21*sin(u*1.6),-17+10*cos(u*.93))*z
				var strength=(.54+.46*sin(u*3.05))*view.sky_light.night
				view.sky_light.halo(fire,18,16,Color(.54,.92,.15,strength*.69))
				view.sky_light.halo(fire,1.6,1.6,Color(1.,1.,.65,strength))
				view.sky_light.halo(fire,3,3,Color(.99,1.,.47,strength))

static func shed(view,pos,kind,season):
	if kind==1 and season!=3:return
	var seed=absi(hash(Vector2i(pos)))%1777
	var clock=view.g.clock
	var wet=view.g.town.s.rain
	var speed=(.26 if wet else .175) if season!=3 else .12
	var color=0 if season==0 and kind==2 else 3 if season==3 else [1,1,2,3][season]
	var count=3 if color in [0,2] else 1
	for j in count:
		var t=clock*speed+seed*.103+j*.37
		var u=fposmod(t,1.)
		if u>.83:continue
		var side=sin(floor(t)*4.13+seed)*13
		var x=side+(-62 if wet else 53)*u+sin(t*13)*7
		var y=-40+47*u+sin(t*16)*3
		var opacity=smoothstep(0.,.1,u)*(1.-smoothstep(.63,.83,u))
		stamp(view,view.point(pos+Vector2(x,y)),color*3+int(t*15)%3,19,opacity)

func sky(view,zone,season):
	if not view.g.effects:return
	var s=view.g.town.s
	var time=view.g.clock
	if zone==1:
		for event in debris:
			var t=time-event[2]
			if t<0. or t>1.2:continue
			var tree=event[1]<3
			for i in (13 if tree else 6):
				var u=t*(1.+.31*sin(i*3.7))*(1. if tree else 1.7)
				if u>=1.:continue
				var offset=Vector2(cos(i*4.63)*(9+17*u)+u*(15 if not s.rain else -15),-sin(PI*u)*(7+i%6))
				if tree:offset.y-=(1.-u*u)*(9+i%5*7)
				var hue=4 if tree and i%3==0 else 0 if event[1]==2 and not season else [1,1,2,3][season]
				stamp(view,view.point(event[0]+offset),hue*3+int(t*16+i)%3,19,1.-smoothstep(.7,1.,u))
	for id in flights:
		if id/16!=zone:continue
		var flight=flights[id]
		var age=time-flight[0]
		var back=age>FLIGHT
		if back and age<FLIGHT+AWAY:continue
		var t=1.-(age-FLIGHT-AWAY)/LAND if back else age/FLIGHT
		var start=at_perch(zone,id%16,time) if back else flight[2]
		var pos=start+Vector2(flight[1]*152*t,-6-96*t-37*sin(t*PI))
		var facing=8 if (flight[1]<0)!=back else 0
		stamp(view,view.point(pos),facing+int(time*19)%8,18,1.-smoothstep(.66,1.,t))
	if season==3 or not daylight(s):return
	var fish=view.g.town.Land.FISH[zone]
	for j in range(0,fish.size(),4):
		var shore=Vector2(fish[j][0],fish[j][1])
		var t=time+j*3.
		var v=view.point(shore+Vector2(32*sin(t*.85),-14+8*sin(t*2.5)))
		stamp(view,v,4+int(time*26)%4,20)
