extends RefCounted
# Poses da superfície em pixels do mundo. Cada etapa usa o tempo do próprio ator.
const ART=preload("res://arte/gestos.png")
const Avatar=preload("res://Avatar.gd")
const DURATION=[.49,.54,.38,.48,.60,.43,.43,.54]
const CONTACT=[.53,.54,.47,.54,.51,.53,.53,.48]
# Punho (x,y), ângulo do cabo ou recipiente, deslocamento do peito (x,y).
# Repouso, preparação, contato, retorno do gesto e fim.
const KEYS=[
	[[7,-10,-52,0,0],[6,-22,-108,-2,-1],[8,-7,13,3,2],[9,-6,31,2,2],[7,-10,-45,0,0]],
	[[7,-10,-48,0,0],[9,-23,-94,-1,-2],[8,-6,16,3,3],[7,-10,-9,2,1],[7,-10,-45,0,0]],
	[[7,-9,-34,0,0],[8,-11,-40,-2,1],[9,-6,7,2,2],[4,-5,52,1,2],[7,-9,-34,0,0]],
	[[7,-10,-45,0,0],[9,-20,-78,0,-1],[9,-6,14,3,3],[5,-6,20,1,2],[7,-10,-45,0,0]],
	[[7,-14,0,0,0],[8,-15,12,1,-1],[9,-14,42,2,1],[9,-14,42,2,1],[7,-14,0,0,0]],
	[[6,-9,0,0,0],[5,-14,-24,-1,-1],[9,-10,65,2,2],[9,-9,73,2,2],[6,-9,0,0,0]],
	[[6,-9,0,0,0],[5,-14,-24,-1,-1],[9,-10,65,2,2],[9,-9,73,2,2],[6,-9,0,0,0]],
	[[7,-11,0,0,0],[8,-10,-8,1,1],[11,-8,8,3,4],[7,-15,-9,0,-1],[7,-11,0,0,0]]
]

static func facing(aim):
	if absf(aim.x)>0 and absf(aim.x)>=absf(aim.y):return 1 if aim.x<0 else 2
	return 3 if aim.y<0 else 0

static func sample(tool,aim,t):
	var sign_x=-1 if aim.x<0 else 1
	var keys=KEYS[tool]
	var hit=CONTACT[tool]
	var hold=.78 if tool==4 else .72
	var times=[0.,hit*.64,hit,hold,1.]
	var k=0
	while k<3 and t>times[k+1]:k+=1
	var u=smoothstep(times[k],times[k+1],t)
	var a=keys[k];var b=keys[k+1]
	var grip=Vector2(a[0],a[1]).lerp(Vector2(b[0],b[1]),u)
	var angle=lerpf(a[2],b[2],u)
	var chest=Vector2(a[3],a[4]).lerp(Vector2(b[3],b[4]),u)
	var drive=smoothstep(hit*.64,hit,t)*(1.-smoothstep(hold,1.,t))
	var y=aim.y*drive
	if aim.x==0:
		chest.x*=.27
		if aim.y<0:
			# Visto de costas, o punho passa pela direita e a lâmina volta ao centro.
			grip.x=lerpf(grip.x,12. if tool<4 else 8.,drive)
			grip.y=lerpf(grip.y,-9. if tool<4 else -17.,drive)
			if tool<4:
				angle=lerpf(angle,-130.,drive)
			elif tool in [4,5,6]:angle=-24.*drive
		else:
			grip.x=lerpf(grip.x,3.,drive)
			if tool<4:angle+=y*60.
			grip.y+=y*4.
	else:
		grip.x+=absf(y)*2.
		grip.y+=y*3.
		if tool<4:angle+=y*(32. if y>0 else 53.)
	grip.x*=sign_x;chest.x*=sign_x
	var n=posmod(roundi(angle/7.5),48)
	var axis=Vector2.from_angle(n*TAU/48.)
	axis.x*=sign_x
	return {"hand":grip.round(),"axis":axis,"angle":n,"chest":chest.round(),"side":sign_x,"drive":drive}

static func draw_item(v,o,hand,id,n,side):
	var z=v.z
	var xy=o+(hand-Vector2(24 if side==1 else 23,24))*z
	v.dst.draw_texture_rect_region(ART,Rect2(xy,Vector2(side*48,48)*z),Rect2(n*48,id*48,48,48))
	if v.g.capture:v.records.append(["J",xy.x,xy.y,n*48,id*48,48,48,z,side<0])

static func ground_shadow(v,o):
	for n in 3:v.rect(o.x-v.z*(9-n),o.y+(n-1)*v.z,v.z*(18-2*n),v.z,Color("2d213b59"))

static func layer(v,o,body,section,offset):
	v.layer(body[section],o,offset-Vector2(0,3),Color.WHITE)

static func arm(v,o,style,start,end,side):
	v.arm(o,start,end,Avatar.color(style,5),Avatar.color(style,1),side*1.6,false)

# O contato dos pés acompanha a distância efetivamente percorrida. O segundo
# braço fica atrás do tronco na vista lateral, sem uma manga fixa por baixo.
static func travel(v,o,style,aim,distance,moving,identity,wave=0.):
	ground_shadow(v,o)
	var dir=facing(aim)
	var side=dir in [1,2]
	var flip=-1 if dir==1 else 1
	var t=v.g.clock+identity*1.37
	var step=int(distance/4.)%8 if moving else 0
	var blink=v.g.effects and Avatar.blink(t)
	var body=v.avatar.layers(style,dir,step+8*int(blink))
	var stride=[0,1,2,1,0,-1,-2,-1][step]
	var lift=-1 if step in [1,2,5,6] else 0
	if not moving and v.g.effects:lift=-1 if sin(t*2.55)>.56 else 0
	var chest=Vector2(0 if side else roundi(stride*.48),lift)
	var head=Vector2(chest.x,-1 if step in [2,3,6,7] else 0) if moving else chest
	var far=Vector2(flip*3,-13)+chest
	var near=Vector2(-flip,-13)+chest
	if side:
		arm(v,o,style,far,far+Vector2((1+stride*2)*flip,6-abs(stride)),flip)
	v.layer(v.avatar.street_feet(style,dir,step),o,Vector2(0,-3),Color.WHITE)
	layer(v,o,body,"cloth",chest)
	if side:
		arm(v,o,style,near,near+Vector2(-stride*2*flip,6-abs(stride)),-flip)
	else:
		for s in [-1,1]:
			var pivot=chest+Vector2((5+style[0])*s,-13)
			var end=pivot+Vector2(s*(1+abs(stride)*.5),5+s*stride*(1 if dir==0 else -1))
			if s==1 and wave>0.:
				var mix=smoothstep(0.,.22,wave)*(1.-smoothstep(.71,1.,wave))
				end=end.lerp(pivot+Vector2(7+2*sin(wave*TAU*2),-5),mix)
			arm(v,o,style,pivot,end,s)
	layer(v,o,body,"head",head)

static func work(v,o,p):
	var tool=p.stroke
	var t=clampf(1.-p.dig/DURATION[tool],0.,1.)
	var pose=sample(tool,p.reach,t)
	var dir=facing(p.reach)
	var sign_x=pose.side
	var profile=dir in [1,2]
	var body=v.avatar.layers(p.look,dir,0)
	var chest=pose.chest
	var hand=pose.hand
	var head=chest+Vector2(roundi(pose.drive*p.reach.x),roundi(pose.drive))
	var shoulder=chest+Vector2(-sign_x if profile else (4+p.look[0])*sign_x,-13)
	var far=chest+Vector2(3*sign_x if profile else -(4+p.look[0])*sign_x,-13)
	var both=tool in [0,1,3]
	var second=hand+pose.axis*4 if both else far+Vector2(-sign_x*2,5-pose.drive*3)
	if tool==4:second=hand+Vector2(-sign_x*3,4)
	if tool==7:second=hand+Vector2(-sign_x*4,-pose.drive*2)
	var id=p.packet
	ground_shadow(v,o)
	v.layer(v.avatar.street_feet(p.look,dir,8),o,Vector2(0,-3),Color.WHITE)
	if profile or dir==3:arm(v,o,p.look,far,second,-sign_x)
	if v.g.effects and tool<4 and t>CONTACT[tool]*.72 and t<CONTACT[tool]+.08:
		# O rastro acompanha o caminho da lâmina, sem sorteios a cada quadro.
		var last_tip=hand+pose.axis*15.
		for j in range(1,6):
			var previous=sample(tool,p.reach,t-j*.024)
			var tip=previous.hand+previous.axis*15.
			var tint=Color("dcfaff" if tool!=2 else "dbff96")
			tint.a=(6-j)*.092
			v.line_px(o,last_tip,tip,tint,1)
			last_tip=tip
	if dir==3:
		arm(v,o,p.look,shoulder,hand,sign_x)
		draw_item(v,o,hand,id,pose.angle,sign_x)
	layer(v,o,body,"cloth",chest)
	if dir==0:arm(v,o,p.look,far,second,-sign_x)
	if profile:layer(v,o,body,"head",head)
	if dir!=3:
		arm(v,o,p.look,shoulder,hand,sign_x)
		draw_item(v,o,hand,id,pose.angle,sign_x)
		if both:v.grip_px(o,second,Avatar.color(p.look,1),false)
		v.grip_px(o,hand,Avatar.color(p.look,1),false)
	if not profile:layer(v,o,body,"head",head)
	if v.g.effects:particles(v,o,p,pose,t)

static func particles(v,o,p,pose,t):
	var z=v.z;var tool=p.stroke
	var target=(v.point(p.impact)-o)/z
	var side=pose.side
	var elapsed=t-CONTACT[tool]
	if tool==4 or tool in [5,6]:
		# Os grãos e as gotas saem do bico antes de tocarem a terra.
		var spout=Vector2(10,2) if tool==4 else Vector2(4,-6)
		spout=spout.rotated(pose.angle*TAU/48.)
		spout.x*=side
		for i in (14 if tool==4 else 5):
			var u=(elapsed+.17-i*.025)/.17
			if u<0. or u>=1.:continue
			var drop=(pose.hand+spout).lerp(target+Vector2(i%5-2,0),u)-Vector2(0,sin(PI*u)*2.)
			var xy=o+drop.round()*z
			v.rect(xy.x-z,xy.y,3*z,2*z,Color("347092b3" if tool==4 else "894d31"))
			v.rect(xy.x,xy.y,z,2*z,Color("acf3ff" if tool==4 else "ffe494"))
	if not p.landed or elapsed<0.:return
	var u=clampf(elapsed/(1.-CONTACT[tool]),0.,1.)
	if tool==7:
		var loc=target.lerp(pose.hand+Vector2(0,5),smoothstep(0.,.79,u))
		loc.y-=sin(PI*minf(1.,u/.79))*14.
		var xy=o+loc.round()*z
		if u<.82:v.detail(xy.x-6*z,xy.y-6*z,(6+p.fruit)*26+6,150,13,11,z)
	var light=["ffd483","fffbc3","c3ef62","e6ac5f","bbf3ff","edd585","edd585","fff485"][tool]
	var shade=["ac5628","9eacd3","4aa544","904323","4e9ddc","9a6138","9a6138","e0972d"][tool]
	for i in 9:
		var f=clampf(u*1.55-(i%4)*.09,0.,1.)
		if f<=0. or f>=1.:continue
		var arc=Vector2(((i*7)%19-9)*f,-sin(f*PI)*(4+i%5)+2.*f)
		if p.reach==Vector2i.UP:arc.x*=2.
		if tool==2:arc.x+=side*6*f
		var pos=o+(target+arc).round()*z
		v.rect(pos.x,pos.y,z*(1+int(f<.62)),z*(1+i%2),Color(shade))
		v.rect(pos.x,pos.y-z,z,z,Color(light))
		if i%3==0 and tool in [1,7] and f<.48:
			v.rect(pos.x-z,pos.y-z,3*z,z,Color(light))
			v.rect(pos.x,pos.y-2*z,z,3*z,Color(light))
