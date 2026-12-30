extends Control
var ocean=preload("res://Ocean.gd").new()
const atlas=preload("res://arte/mare.png")
const font=preload("res://arte/fonte.ttf")
const reg=preload("res://Atlas.gd").regions
const white=Color("fff3d9")
const gold=Color("ffcf72")
const mint=Color("66f2d9")
const muted=Color("a5bfd0")
const dark=Color("11162bf5")
const edge=Color("475172")
const pink=Color("ff887f")
var g
var idx
var ui
var dst
var overlay
const Daylight=preload("res://Atmosphere.gd")
var sky_light=Daylight.new()
var street_signs=[]
var img
var tex
var cam
var z
var lights=[]
var p
var w
var records=[]
var halos=[]
var light_rect
func zoom():return g.scale_px if g.alive==2 else g.scale_px+1
func setup():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	w=int(size.x)
	overlay=TextureRect.new()
	overlay.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	overlay.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	var mat=CanvasItemMaterial.new()
	mat.blend_mode=CanvasItemMaterial.BLEND_MODE_MUL
	overlay.material=mat;add_child(overlay)
	sky_light.setup(self)
	ui=Control.new();add_child(ui);ui.draw.connect(hud)
	ui.size=size
func refresh():
	queue_redraw();ui.queue_redraw()
func rect(x,y,a,b,c):
	dst.draw_rect(Rect2(x,y,a,b),c)
	if g.capture:records.append(["r",x,y,a,b,c.to_html()])
func border(x,y,a,b,c):
	rect(x,y,a,1,c);rect(x,y,1,b,c);rect(x+a-1,y,1,b,c);rect(x,y+b-1,a,1,c)
func panel(x,y,a,b):
	rect(x+3,y+5,a,b,Color(0,0,.04,.42));rect(x,y,a,b,dark);border(x,y,a,b,edge)
	rect(x+1,y+1,a-2,2,Color("677292"))
func txt(x,y,s,n=16,c=white,align=0,maxw=0):
	s=str(s)
	if maxw>0:
		while n>10 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>maxw:n-=1
	var a=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
	x=int(x-align*.5*a)
	dst.draw_string(font,Vector2(x+1,y+2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,Color("091026"))
	dst.draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)
	if g.capture:records.append(["t",x,y,s,n,c.to_html()])
func sprite(key,x,y,k=1,c=Color.WHITE):
	var a=reg[key]
	var b=Rect2(round(x-a.size.x*k*.5),round(y-a.size.y*k),a.size.x*k,a.size.y*k)
	dst.draw_texture_rect_region(atlas,b,a,c)
	if g.capture:records.append(["s",a.position.x,a.position.y,a.size.x,a.size.y,b.position.x,b.position.y,k,c.to_html()])
func seg(a,b,c,d=2):
	dst.draw_line(a,b,c,d)
	if g.capture:records.append(["l",a.x,a.y,b.x,b.y,c.to_html(),d])
func point(v):return (v*z-cam).round()
func hashq(q):return absi((q.x*83292791)^(q.y*37123521)^g.worldseed)
func shadow(x,y,r,h):
	for i in range(-h,h+1):
		var a=round(sqrt(maxf(0,1-pow(i/float(h+1),2)))*r)
		rect(x-a*z,y+i*z,2*a*z,z,Color(.09,.025,.14,.38))
func glow(v,r,c):
	lights.append([point(v),r*z,Color(c)])
func lighting():
	var step=z*8
	var a=int(w/step)+3
	var b=int(720/step)+3
	if not img or img.get_width()!=a or img.get_height()!=b:
		img=Image.create(a,b,false,Image.FORMAT_RGBA8)
		tex=ImageTexture.create_from_image(img)
		overlay.texture=tex;overlay.position=-Vector2.ONE*step*.5;overlay.size=Vector2(a,b)*step
	var base=Color(.027,.027,.069)*g.bright
	img.fill(Color(base.r,base.g,base.b,1))
	for l in lights:
		var v=l[0]/step
		var radius=l[1]/float(step)
		var c=l[2]*g.bright
		for x in range(maxi(0,int(v.x-radius)),mini(a,ceili(v.x+radius))):
			for y in range(maxi(0,int(v.y-radius)),mini(b,ceili(v.y+radius))):
				var t=1-(Vector2(x,y)-v).length_squared()/(radius*radius)
				if t>0:
					var col=img.get_pixel(x,y)+c*t*t
					col.a=1;img.set_pixel(x,y,col)
	# Feather the edge of the explored area, keeping the map beyond it black.
	for x in a:
		for y in b:
			var q=g.tile((cam+Vector2(x,y)*step)/z)
			if not g.seen.has(q) and g.near(q,g.tile(p.x))>2.4:img.set_pixel(x,y,Color.BLACK)
			elif q in ocean.water and q in ocean.active:
				var c=img.get_pixel(x,y)
				var fade=1.0
				# Fade towards unexplored shores without changing line of sight.
				if g.near(q,g.tile(p.x))>2.7:
					for d in g.D:
						if not g.seen.has(q+d):fade=.39;break
						if not g.seen.has(q+d*2):fade=.79
				img.set_pixel(x,y,Color((c.r+.08)*fade,(c.g+.17)*fade,(c.b+.32)*fade,1))
			elif not g.mist.get(idx,{}).has(q):
				var c=img.get_pixel(x,y)
				if c.r<.18 and c.b<.18:img.set_pixel(x,y,Color(.05,.05,.10))
	tex.update(img)
	overlay.visible=true
	if g.capture:
		records.append(["mul",img.get_width(),img.get_height(),step,Marshalls.raw_to_base64(img.get_data())])
# All geometry below uses native sprite pixels, snapped before scaling.
const OUT=Color("21172e")
func line_px(origin,a,b,c,width=1):
	var n=maxi(1,ceili(maxf(absf(b.x-a.x),absf(b.y-a.y))))
	for i in n+1:
		var u=origin+(a.lerp(b,i/float(n)).round()-Vector2.ONE*floor(width*.5))*z
		rect(u.x,u.y,width*z,width*z,c)
func shaft(o,a,b,c,w=2):
	line_px(o,a,b,OUT,w+2);line_px(o,a,b,c,w)
func layer(runs,o,shift,tint):
	var u=o+(shift.round()-Vector2(Avatar.CX,Avatar.ANCHOR))*z
	for r in runs:
		rect(u.x+r[0]*z,u.y+r[1]*z,r[2]*z,z,r[3]*tint)
func grip_px(o,hand,skin,glove):
	var c=Color("ce7a41") if glove else skin
	line_px(o,hand,hand,OUT.lerp(c,.22),5)
	line_px(o,hand,hand,c.lerp(Color("712838"),.45),3)
	line_px(o,hand-Vector2.ONE,hand+Vector2(1,-1),c)
	line_px(o,hand-Vector2(1,0),hand,c)
	line_px(o,hand-Vector2.ONE,hand-Vector2.ONE,c.lerp(white,.66))
func arm(o,shoulder,hand,coat,skin,bend,armor):
	# Anchor the sleeve on the chest. Shorten the elbow bend as the arm extends.
	var delta=hand-shoulder
	var d=delta.length()
	var axis=delta/maxf(.01,d)
	var curve=Vector2(bend,1.7 if absf(axis.x)>.45 else .35)
	curve-=axis*curve.dot(axis)
	var elbow=(shoulder.lerp(hand,.49)+curve*clampf((10.-d)/4.,.24,1.)).round()
	var wrist=hand.lerp(elbow,.44).round()
	var under=coat.lerp(Color("321a41"),.51)
	var cloth=Color("829fbe") if armor else coat
	var trim=Color("fcba49") if armor else Color("d2e9df")
	# Outline starts inside the seam. The highlight covers the join with the collar.
	var seam=OUT.lerp(cloth,.26)
	line_px(o,shoulder.lerp(elbow,.42),elbow,seam,6)
	line_px(o,elbow,hand,seam,5)
	line_px(o,shoulder,elbow,Color("364661") if armor else under,5)
	line_px(o,shoulder+Vector2.UP,elbow+Vector2.UP,cloth,3)
	line_px(o,shoulder+Vector2(0,-2),elbow+Vector2(0,-2),cloth.lerp(white,.49))
	line_px(o,elbow,wrist,Color("495676") if armor else under,3)
	line_px(o,wrist,wrist,trim,3)
	grip_px(o,hand,skin,armor)
func held(o,hand,axis,key,skin,force,a):
	var tip=hand+axis*14
	var cross=Vector2(-axis.y,axis.x)
	var wood=Color("d28849")
	var metal=Color("87adc7")
	if key in ["pick","sword","hoe","staff","scepter","torch","rod"]:
		shaft(o,hand-axis*4,tip,wood)
		if key in ["pick","hoe"]:
			for side in [-1,1]:
				var end=tip+cross*side*7-axis*2
				if key=="pick" or side==1:
					shaft(o,tip,end,metal,3 if key=="pick" else 5)
					line_px(o,tip+axis*1.7,end+axis,white)
					if key=="pick":line_px(o,end,end-axis*2+cross*side*2,metal,2)
		elif key=="sword":
			shaft(o,hand+axis*4,hand+axis*18,metal,4)
			line_px(o,hand+axis*5-cross,hand+axis*20,white,2)
			shaft(o,hand+axis*4-cross*4,hand+axis*4+cross*4,gold)
			line_px(o,hand+axis*5-cross,hand+axis*12-cross,mint)
		elif key=="torch":
			tip=hand+axis*11
			sprite("flame"+str(int(g.clock*8)%3),o.x+tip.x*z,o.y+(tip.y+5)*z,z*.73)
			halos.append([o.x+tip.x*z,o.y+tip.y*z,"torch"])
		elif key=="rod":
			line_px(o,tip,tip+axis*6,white)
			if a.line!=null:
				var start=o+(tip+axis*6)*z
				var end=point(ocean.bobber(a))
				var prev=start
				for j in range(1,9):
					var r=j*.125
					var dest=start.lerp(end,r)+Vector2(0,12*z*r*(1.-r))
					seg(prev,dest,Color("e6f7f0"),maxf(1,z*.54));prev=dest
		else:
			var c=mint if key=="staff" else Color("df92ff")
			for i in range(-4,5):line_px(o,tip+Vector2(i,-4+abs(i)),tip+Vector2(i,4-abs(i)),c.darkened(.10*abs(i)))
			line_px(o,tip-Vector2(1,2),tip+Vector2(0,1),white,2)
			glow(a.x+tip,28+force*30,c)
	elif key=="bow":
		var tail=hand-axis*(4+force*8)
		for side in [-1,1]:
			var u=hand+cross*side*7-axis*2
			var v=hand+cross*side*11-axis*6
			shaft(o,hand,u,wood);shaft(o,u,v,gold)
			line_px(o,v,tail,white)
		line_px(o,tail,tail+axis*20,wood,2)
		line_px(o,tail+axis*20,tail+axis*20,white,3)
	elif key!="":
		sprite(g.ico(key),o.x+hand.x*z,o.y+(hand.y+4)*z,z*.65)
	grip_px(o,hand,skin,g.active(a,"armor"))
func actor(a,v,tm):
	var ac=a.act
	var key="rod" if a.line!=null else "shield" if a.guard else ac.key if ac else a.bar[a.slot]
	var aim=ac.aim if ac else a.aim
	if a.line!=null:key="rod";aim=a.x.direction_to(g.pos(a.line))
	if aim.length()<.5:aim=a.face
	var side=-1 if aim.x<-.1 else 1
	var facing=aim if ac or a.guard or key!="" else a.face
	var dir=0 if facing.y>.58 else 3 if facing.y<-.58 else 1 if facing.x<0 else 2
	var step=int(a.walk*15)%8 if a.moving and not g.active(a,"cow") and g.cell(g.tile(a.x))!="sea" else 0
	var f=step+(8 if not ac and Avatar.blink(tm+a.id*1.56) else 0)
	var bob=-1 if step in [2,6] else 0
	var breathe=-1 if not a.moving and not ac and sin(tm*2.9+a.id)>.48 else 0
	if g.cell(g.tile(a.x))=="sea":
		var swell=round(sin(tm*3+a.id)*.9)
		v.y+=swell*z
		sprite("boat",v.x,v.y+9*z,z*1.45)
	elif g.active(a,"cow"):sprite("cow",v.x,v.y+8*z,z*1.26);v.y-=7*z
	var t=1-a.swing/ac.total if ac else 0.0
	var load=smoothstep(0,.31,t)*(1-smoothstep(.32,.54,t))
	var drive=smoothstep(.32,.54,t)*(1-smoothstep(.62,1,t))
	if key=="bow":load=smoothstep(0,.49,t)*(1-smoothstep(.535,.605,t))
	var recoil=sin(smoothstep(.55,.84,t)*PI)*1.2
	var move=aim*(drive*2.5-load*1.6)
	var hip=Vector2(move.x*.42,0).round()
	var chest=Vector2(move.x,bob+round(move.y*.53+drive*1.65-load*.6-recoil)+breathe).round()
	var swing=[0.,.68,1.,.68,0.,-.68,-1.,-.68][step]
	var pivot=chest+Avatar.shoulder(a.look,dir,side)
	var off=chest+Avatar.shoulder(a.look,dir,-side)
	var grip=pivot+Vector2(side*2,4+swing)+aim*(2+drive*4)-Vector2(side,7)*load
	var axis=Vector2(side*.38,-1).normalized()
	var profile=dir in [1,2]
	if key in ["bow","staff","scepter","rod","shield"]:
		grip=pivot+Vector2(side*2,2+swing)+aim*(4+drive*3)-Vector2(0,load*2)
		axis=aim if key in ["bow","shield"] else Vector2.from_angle(lerp_angle(side*.52-PI*.5,aim.angle(),.38+.62*drive))

	if dir==3 and key!="":
		grip.x+=side*(2+drive)

	var left=off+Vector2(-side*2,5-swing-drive)
	var both=key=="bow" or (key in ["pick","hoe"] and ac)
	if key in ["pick","hoe"]:
		var raised=Vector2(side*10.,-16.)
		var parked=Vector2(side*(9. if profile else 10.),-6.+swing)
		var impact=Vector2(side*(1. if profile else 3.),-8.)+aim*9
		if dir==3:impact.x+=side*6
		grip=chest+parked.lerp(raised,load).lerp(impact,drive)
		var initial=Vector2(side*.9,-1).angle()
		axis=Vector2.from_angle(lerp_angle(initial-side*load*.59,aim.angle()+side*.15,drive))
	elif key=="sword":
		var initial=Vector2(side*.61,-1).angle()
		var ready=Vector2(side*.31,-1).angle() if profile else aim.angle()-side*1.5
		var angle=lerp_angle(initial,ready,load)
		if t>.32 and t<.65:angle=lerp_angle(ready,aim.angle()+side*.30,smoothstep(.32,.61,t))
		elif t>=.65:angle=lerp_angle(aim.angle()+side*.30,initial,smoothstep(.65,1.,t))
		axis=Vector2.from_angle(angle)
		grip=chest+Vector2(side*8,-6+swing).lerp(Vector2(side*9,-9),load).lerp(Vector2(side*2,-8)+axis*8,drive)
	elif key=="bow":
		grip=chest+Vector2(side*(10 if profile else 1),-7+swing)+aim*(4 if not profile else 0)
	elif key=="torch":
		grip=chest+Vector2(10*side,-6+swing)
	elif profile and key!="":
		grip.x+=side*(3 if key in ["staff","scepter","rod","shield"] else 4)
	elif not key and ac:grip=pivot+Vector2(side,4)+aim*(drive*6)

	if key=="bow":left=grip-axis*(4+load*7)
	elif both:left=grip+axis*3
	var skin=Avatar.color(a.look,1)
	var coat=Avatar.color(a.look,5)
	var armor=g.active(a,"armor")
	var tint=Color(1,.55,.5) if a.ifr>0 and int(tm*10)%2 else Color.WHITE
	var body=avatar.layers(a.look,dir,f,armor)
	var rest=key=="" and not ac
	layer(body.feet,v,hip,tint)
	if profile and not both:layer(body.rear,v,chest,tint)
	if profile and both:arm(v,off,left,coat,skin,-side,armor)
	if dir==3 and not rest:
		arm(v,pivot,grip,coat,skin,side*1.35,armor)
		arm(v,off,left,coat,skin,-side,armor)
		held(v,grip,axis,key,skin,load,a)
	layer(body.cloth,v,chest,tint)
	if rest:layer(body.cuffs,v,chest,tint)
	elif dir!=3:
		if not profile:arm(v,off,left,coat,skin,-side,armor)
		arm(v,pivot,grip,coat,skin,side*1.5,armor)
	if not rest and dir!=3:
		held(v,grip,axis,key,skin,load,a)
		if both:grip_px(v,left,skin,armor)
	layer(body.head,v,chest+Vector2(round(move.x*.22),0),tint)
	if ac and key in ["pick","sword","hoe"] and t>.37 and t<.77:
		var end=grip+axis*15
		var arc=1.45 if key=="sword" else .72
		for i in 20:
			var u=i/20.0
			var d=(end-pivot).rotated(-side*u*arc)
			var color=Color(1,.96,.77,(1-u)*(1-smoothstep(.55,.77,t)))
			line_px(v,pivot+d,pivot+d*(.81+.19*u),color,2)
		glow(a.x+end,48,"a49263")
	if g.active(a,"pet") or a.summon>0:sprite("pet",v.x-17*z,v.y+(-10+sin(tm*3)*4)*z,z*.83)
	if a.line!=null:
		var end=point(ocean.bobber(a))
		rect(end.x-2*z,end.y-z,5*z,2*z,Color("112846"))
		rect(end.x-z,end.y-3*z,3*z,3*z,Color("ff614d"))
		rect(end.x-z,end.y-4*z,3*z,z,white)
		rect(end.x,end.y-5*z,z,z,gold)
		if a.fish<=0:txt(end.x,end.y-7*z,"FISGUE!",18,gold,1)
	glow(a.x,83 if g.vision(a)==3 else 139 if g.vision(a)==6 else 181,"ffdbc4" if g.lit(a) else "d8ced5")
# The colour pass works in native pixels. The soft light pass is accumulated
# separately and composited over the same world-space positions.
func arc_px(o,r,c,from,span,thick=1):
	var n=maxi(6,ceili(abs(span)*r*.94))
	for j in n:
		var u=o+(Vector2.from_angle(from+span*j/n)*r).round()*z
		rect(u.x,u.y,z*thick,z*thick,c)
func core_px(o,r,color):
	for i in range(-r,r+1):
		var width=round(sqrt(r*r-i*i))
		var u=o+Vector2(-width,i)*z
		rect(u.x,u.y,(1+width*2)*z,z,color)
func flare(o,c,amount):
	var d=maxi(2,roundi(amount))
	seg(o-Vector2.RIGHT*d*z,o+Vector2.RIGHT*d*z,c,z)
	seg(o-Vector2.UP*d*z,o+Vector2.UP*d*z,c,z)
	core_px(o,1,white)
func charge(e,v):
	var c=Color(g.COLORS[e.k])
	var t=1-e.warn/(.62 if e.boss else .44)
	var axis=Vector2.from_angle(e.ang)
	var length=116 if e.boss else 53
	var sid=g.species(e)
	if sid>=73:c=Color(g.GEM[sid-73])
	var dash=(sid in [0,1,5,7,8,9,10,11,13,19,23,30,35,37,43,47] or (sid==51 and e.step%2==0 and e.step%3!=1) or (sid==52 and e.step%2==0) or (sid==53 and e.hp<e.max*.5) or (sid in [59,62] and e.step%3==0) or sid==71 or (sid in [74,78] and e.step%3==0))
	if sid in [2,3,6,17,21,27,33,39,41,60,63,64,66,67,68,70] or sid==51 and e.step%3==1:
		arc_px(point(e.aimpoint),30 if e.boss else 18,c,0,TAU,2)
	var r=(48 if e.boss else 20)*(1-t*.67)
	for j in 6:
		var a=TAU*j/6+g.clock*3
		arc_px(v,r,c,a,.55,1)
		flare(v+(Vector2.from_angle(a)*r).round()*z,white,2)
	if dash:
		for j in [-1,1]:
			var u=axis.orthogonal()*j*9
			line_px(v,u,u+axis*length,c,1)
		for j in 5:
			var u=axis*(length*j/5+fmod(t*length,length/5.))
			for i in [-1,1]:line_px(v,u,u-axis*5+axis.orthogonal()*4*i,white)
	glow(e.x,58+43*t,c)
func floor_effects():
	tide_fx()
	for a in g.dangers:
		if a[0].distance_to(p.x)>386:continue
		var u=point(a[0]);var c=Color(g.COLORS[a[4]])
		var r=a[2];var t=1.-a[1]/a[5]
		core_px(u,r,Color(c,.15+t*.2))
		arc_px(u,r+1,c.darkened(.38),0,TAU,2)
		arc_px(u,r,c,0,TAU)
		arc_px(u,r,white,-PI*.5,TAU*t)
		for j in 4:
			var angle=j*PI*.5+tm_fx()
			arc_px(u,(r-4)*(1-t)+2,white,angle,.78)
			var d=Vector2.from_angle(angle)
			line_px(u,d*(r+1),d*(r+5),c,2)
		flare(u,c,3+t*4);glow(a[0],r*2+8,c*(.36+t*.64))
func special():
	for a in g.shimmer:
		if a[0].distance_to(p.x)>380:continue
		var u=point(a[0]);var c=Color(g.COLORS[a[1]])
		var t=a[3]/.57;var r=a[2]*(1.-pow(1.-t,4))
		var alpha=1.-smoothstep(.12,1,t)
		glow(a[0],a[2]*2.3+10,c*alpha)
		if a[2]>11:
			for j in 5:
				var angle=j*TAU/5+t*.42
				arc_px(u,r,Color(c,alpha),angle,.92*(1-t),2)
				arc_px(u,r*.88,Color(white,alpha),angle,.67*(1-t))
				var d=Vector2.from_angle(angle)*r
				line_px(u,d*.85,d*1.14,Color(c,alpha))
		if t<.38:
			core_px(u,roundi(a[2]*.34*(1-t/.38)),Color(c,.8))
			flare(u,white,a[2]*.74*(1-t/.38))
	for s in g.shots:
		if s.delay>0 or s.x.distance_to(p.x)>388:continue
		var v=point(s.x)
		var c=Color(g.COLORS[s.k]) if s.id<0 else (gold if s.sk in [5,11] else mint)
		var path=s.path
		for j in path.size():
			var ratio=(j+1.)/path.size()
			var a=point(path[j]);var b=point(path[j+1]) if j+1<path.size() else v
			var tail=c.darkened((1-ratio)*.46)
			seg(a,b,Color(tail,ratio*.8),z*(1+floor(5*ratio)))
			seg(a,b,Color(c.lerp(white,ratio*.82),ratio),z*(1+floor(2*ratio)))
			if (j+s.k)%3==0:
				var side=Vector2.from_angle(j*7.7+floor(s.age*11))
				var u=a+side*(10-7*ratio)*z
				rect(u.x,u.y,z,z,Color(c,ratio))
		if s.get("style","")=="bubble":
			core_px(v,7,Color(mint,.26));arc_px(v,7,mint,0,TAU)
			arc_px(v,6,white,3.4,1.1,2);flare(v-Vector2(3,3)*z,white,2)
		elif s.get("style","")=="spear":
			var dir=s.v.normalized()
			shaft(v,-dir*13,dir*4,gold,2)
			for j in [-1,1]:line_px(v,dir*6,dir+dir.orthogonal()*j*3,white,2)
		elif s.sk==11:
			sprite("bomb",v.x,v.y+9*z,z);flare(v+Vector2(3,-7)*z,gold,3)
		else:
			core_px(v,5,Color(c.darkened(.23),.87));core_px(v,4,c)
			core_px(v,3,c.lerp(white,.53));core_px(v,2,white)
			if s.sk!=5:flare(v,Color(white,.79),6+2*sin(s.age*24))
		glow(s.x,51,c)
		halos.append([v.x,v.y,"shot",c])
	for f in g.fx:
		if f[0].distance_to(p.x)>375:continue
		var u=point(f[0])
		var c=f[2].lerp(white,clampf(f[3]*2,0,.83))
		var n=f[1]*.052
		line_px(u,-n,Vector2.ZERO,Color(c,clampf(f[3]*6,0,1)),2 if f[3]>.26 else 1)
		if f[3]>.29:rect(u.x,u.y,z,z,white)
func tm_fx():return g.clock*2
func _draw():
	dst=self
	if g.capture:records=[]
	if g.scene=="title" or not g.town.s.up:sky_light.hide_layers()
	if g.scene=="title":
		overlay.visible=false;title_bg();return
	if idx>=g.party.size():return
	p=g.party[idx]
	if g.town.s.up:
		overlay.visible=false;z=g.scale_px;outside();return
	z=zoom()
	cam=(p.x*z-size*.5).round()
	if p.shake>0 and g.effects:cam+=Vector2(sin(g.clock*85),cos(g.clock*109)).round()*ceil(p.shake*19)
	rect(0,0,w,720,Color("01020a"))
	lights=[];halos=[]
	var q=g.tile(p.x)
	var rx=ceili(w/(32.0*z))+2
	var ry=ceili(720.0/(32*z))+3
	var objects=[]
	var tm=g.clock
	ocean.begin(self)
	for y in range(q.y-ry,q.y+ry+1):
		for x in range(q.x-rx,q.x+rx+1):
			var a=Vector2i(x,y)
			if not g.seen.has(a):continue
			var v=point(g.pos(a))
			var k=g.zone(a)
			var t=g.cell(a)
			var h=hashq(a)
			if t=="edge" or not g.open(k):
				sprite("w8_"+str(h%5),v.x,v.y+8*z,z,Color("494379"))
				if t!="edge" and h%5==1:sprite("ore8",v.x,v.y+6*z,z)
				continue
			ocean.tag(a,k,h,t)
			if t=="sea":continue
			sprite("g"+str(k)+"_"+str(h%16),v.x,v.y+8*z,z)
			if t=="" and h%6==1:sprite("pebbles",v.x,v.y+8*z,z,Color(1,1,1,.72))
			if t=="" and h%3==0 and g.cell(a+Vector2i.DOWN)=="sea":sprite("reed",v.x,v.y+8*z,z)
			if g.cell(a+Vector2i.UP) in ["stone","ore","wall"]:rect(v.x-8*z,v.y-8*z,16*z,4*z,Color(.21,.08,.14,.22))
			if t in ["floor","bridge","wire","soil","tilled","grave"]:
				sprite(g.ico(t),v.x,v.y+10*z,z,Color("8497ae") if t=="soil" and g.plants.get(a,-1)>=0 else Color.WHITE)
			elif t!="":
				objects.append([g.pos(a).y+5,g.pos(a),t,a,k,h])
	ocean.paint()
	for e in g.enemies:
		if g.open(e.k) and e.hp>0 and p.x.distance_to(e.x)<390 and (g.seen.has(g.tile(e.x)) or e.awake or e.warn>0):objects.append([e.x.y-(115 if g.species(e)>=73 else 0),e.x,"enemy",e])
	for i in g.alive:
		var a=g.party[i]
		if p.x.distance_to(a.x)<380:objects.append([a.x.y,a.x,"hero",a])
	floor_effects()
	objects.sort_custom(func(a,b):return a[0]<b[0])
	for obj in objects:
		var o=obj[1]
		var v=point(o)
		var x=v.x;var y=v.y
		var t=obj[2]
		var a=obj[3]
		if t=="hero":
			shadow(x,y+4*z,9,3)
			actor(a,v,tm)
		elif t=="enemy":
			creature(a,v)
		else:
			var k=obj[4];var h=obj[5]
			if t=="ore" or t=="stone":
				sprite("w"+str(k)+"_"+str(h%5),x,y+8*z,z)
				if t=="ore":
					sprite("ore"+str(k),x,y+3*z,z)
					if int(tm*5+h)%13==0:rect(x,y-8*z,z*2,z*2,white)
				if g.wear.has(a):seg(v-Vector2(4*z,8*z),v+Vector2(3*z,2*z),dark,2*z)
				continue
			var key=t
			if t in ["tree","bush"]:key+=str(k)
			if t=="torch":key="flame"+str(int(tm*8+h)%3);glow(o,158+sin(10*tm+h)*5,"ffb35f")
			if t in ["beacon","gate"]:
				var scale_portal=.5 if t=="beacon" else .375
				var delta=p.x-o
				var obscured=absf(delta.x)<64*scale_portal and delta.y<5 and delta.y> -134*scale_portal
				portal_arch(v+Vector2(0,7*z),z*scale_portal,.31 if obscured else 1.)
				glow(o,168 if t=="beacon" else 88,"87c4ef")
				glow(o-Vector2(0,78*scale_portal),56,"54ffff")
				continue
			if t in ["light","rune"]:glow(o,84,"996aa1")
			if t=="oven":glow(o,64,"ae4620")
			var tint=Color.WHITE
			if t=="tree":
				for partner in g.party.slice(0,g.alive):
					if absf(partner.x.x-o.x)<23 and partner.x.y<o.y+22 and partner.x.y>o.y-58:tint.a=.29
			if t in ["torch","oven","light","rune"]:halos.append([x,y-8*z,t])
			shadow(x,y+6*z,14 if t=="tree" else 8,3)
			if t=="tree":x+=round(sin(tm+h)*.75)*z
			sprite(key,x,y+8*z,z,tint)
			if g.power.has(a):rect(x-z,y-6*z,z*2,z*2,mint)
			if t=="rune" and g.solved.get(k,0)>posmod(g.D.find((a-g.ruins[k])/2)+1,4):rect(x-2*z,y-14*z,4*z,3*z,mint)
	special()
	for i in 36:
		var v=Vector2(fposmod(i*83+9*sin(tm*.6+i)-cam.x,w),fposmod(i*111-tm*12-cam.y,720))
		rect(v.x,v.y,z,z,Color(.94,1,.65,.48+sin(tm+i)*.4))
	lighting()
const Avatar=preload("res://Avatar.gd")
var avatar=Avatar.new()
var hits=[]
func hit(x,y,a,b,i,action):
	hits.append([Rect2(x,y,a,b),i,action])
func portrait(style,x,y,k,facing=0,armor=false,live=false):
	var f=8 if live and Avatar.blink(g.clock) else 0
	var parts=avatar.layers(style,facing,f,armor)
	var breath=-1 if live and sin(g.clock*2.9)>.48 else 0
	for group in ["feet","rear","cloth","cuffs","head"]:
		for run in parts[group]:
			var a=round(x+(run[0]-Avatar.CX-.5)*k)
			var b=round(y+(run[1]-Avatar.SOLE+(0 if group=="feet" else breath))*k)
			rect(a,b,round(x+(run[0]-Avatar.CX-.5+run[2])*k)-a,round(y+(run[1]-Avatar.SOLE+1+(0 if group=="feet" else breath))*k)-b,run[3])
func dressing_room():
	# Small stepped tide pool, framed in the same slate as the rest of the editor.
	rect(560,164,227,300,Color("0b182b"));border(560,164,227,300,Color("54788b"))
	for j in 47:
		var length=roundi(17*sqrt(maxf(0,1-pow((j-23)/23.1,2))))
		var y=175+j*6
		rect(674-length*6,y,12*length,6,Color("194558").lerp(Color("0e2438"),abs(j-23)/25.))
		for i in [-1,1]:
			if j%4==0:rect(672+i*length*6,y,4,4,Color("36767b"))
	for i in 24:
		var x=575+(i*43)%196
		var y=181+((i*127)%239)
		var c=Color(.46,.98,.89,.44+sin(g.clock*2+i)*.26)
		rect(x,y,3,3,c)
		if i%6==1:rect(x-3,y,9,3,c);rect(x,y-3,3,9,c)
	for j in 12:
		var r=[7,12,16,18,20,20,20,19,18,15,12,7][j]*4
		rect(674-r,406+j*4,r*2,4,Color("091a2e"))
		rect(674-r,399+j*4,r*2,4,Color("296079") if j<9 else Color("267889"))
		rect(678-r,399+j*4,r*2-8,4,Color("183749"))
		for side in [-1,1]:
			if j in [3,6,8]:rect(672+side*r,399+j*4,5,4,mint)
	for i in 4:rect(614+i*7,424+i*4,120-i*14,4,Color("09192b"))
	portrait(g.look,674,423,7,g.facing,false,true)
func framebox(x,y,a,b,wood=false):
	var top=Color("f5bb69") if wood else Color("7cb6cf")
	var mid=Color("a86434") if wood else Color("365874")
	var fill=Color("774324") if wood else Color("1c334b")
	var shade=Color("45261e") if wood else Color("102032")
	rect(x+4,y+6,a,b,Color(0,0,.05,.47))
	rect(x-2,y-2,a+4,b+4,Color("100f1b"))
	rect(x,y,a,b,mid);rect(x+4,y+5,a-8,b-10,fill)
	rect(x,y,a,2,top);rect(x,y,2,b,top);rect(x,y+b-3,a,3,shade);rect(x+a-3,y,3,b,shade)
	border(x+4,y+4,a-8,b-8,shade)
	if wood:
		for i in range(10,b-8,13):
			rect(x+6,y+i,a-12,1,Color("894b28"))
			rect(x+10+i%5*8,y+i+1,mini(a-54,24),1,Color("69391e"))
	for u in [x+1,x+a-7]:
		for v in [y+1,y+b-7]:
			rect(u,v,6,6,shade);rect(u+1,v+1,4,3,top)
func title_bg():
	sprite("title",640,720,4)
	var y=257+round(sin(g.clock*1.8)*10)
	sprite("glow",908,y+136,2.83,Color(.15,.83,1,.48))
	for i in range(-18,19):
		var a=round((18-abs(i))*.66)
		for j in range(-int(a),int(a)+1):
			var c=Color("0b3984") if j>0 else Color("1672bf")
			if i<0:c=Color("1ce2f1") if j<0 else Color("2598ee")
			if i==-18 or abs(j)==a:c=Color("adffff")
			elif j==0 or i==0:c=Color("6ffaff")
			elif abs(j)*2+abs(i)<8:c=white
			rect(908+4*j,y+i*4,4,4,c)
	for i in 70:
		var px=32+(i*183)%1212
		var py=660-posmod(i*79+int(g.clock*(6+i%7)),620)
		var c=Color(.36,.98,1,.42+.4*sin(g.clock*2+i))
		rect(px,py,3,3,c)
		if i%6==0:rect(px-3,py,9,3,c);rect(px,py-3,3,9,c)
	for i in 14:rect(780+(37*i)%255+round(sin(g.clock*1.2+i)*13),514+i*7,16+i,3,Color(.55,.96,1,.45))
	if g.screen!="home":rect(0,0,1280,720,Color(.01,.025,.07,.75))
func logo():
	for dy in [6,0]:
		txt(120,176+dy,"PLANT",80,Color("12334a") if dy else gold)
		txt(120,252+dy,"& HUNT",74,Color("19384d") if dy else mint)
	txt(124,302,"O PREÇO DA ENCHENTE",22,white)
func legacy_logo():
	var glyphs=[[16,16,16,16,16,16,31],[17,17,17,17,17,17,14],[17,27,21,21,17,17,17],[31,16,16,30,16,16,31]]
	for offset in [8,0]:
		for i in 4:
			for j in 7:
				for k in 5:
					if glyphs[i][j]&(16>>k):
						var x=126+102*i+17*k
						var y=117+17*j+offset
						rect(x,y,17,17,Color("183c76") if offset else Color("aeffef").lerp(Color("1cb8f8"),j/6.))
						if not offset and (j==0 or not glyphs[i][j-1]&(16>>k)):rect(x,y,17,3,white)
	txt(322,288,"D A S   M A R É S",33,mint,1)
	for x in [126,476]:
		rect(x,276,42,3,mint);rect(x+18,273,8,9,mint)
func row_box(x,y,a,b,i,label,value="",swap=false):
	var on=g.selected==i
	rect(x,y,a,b,Color("325e70") if on else Color("13283d"))
	if on:border(x,y,a,b,mint);rect(x,y,4,b,mint)
	txt(x+18,y+b*.5+7,label,19,white if on else muted,0,a*.44 if value else a-35)
	if value!="":
		txt(x+a-20,y+b*.5+7,("‹  "+str(value)+"  ›") if swap else value,18,mint if on else white,2,a*.53)
	if swap:hit(x,y,a*.78,b,i,"left");hit(x+a*.78,y,a*.22,b,i,"right")
	else:hit(x,y,a,b,i,"use")
func show_value(v,i):
	if g.editing and g.selected==i:return g.typing+("|" if int(g.clock*3)%2 else "")
	return str(v)
func title_menu():
	if g.screen=="home":
		logo()
		for i in 3:
			var y=387+i*62
			if i==g.selected:
				for j in range(-3,4):rect(140-abs(j)*3,y-12+j*4,14-abs(j)*3,4,mint)
			txt(178,y,["Jogar","Opções","Sair"][i],32,mint if i==g.selected else muted)
			hit(112,y-42,370,58,i,"use")
		txt(1232,682,"Plant & Hunt  •  0.5.3",16,muted,2)
	else:
		var page=g.screen
		var header={"worlds":"Escolher mundo","people":"Personagem de J"+str(g.travelers.size()+1),"editor":"Criar personagem","new_world":"Criar mundo","controls":"Como jogar?","settings":"Opções"}[page]
		txt(640,85,header,35,white,1)
		rect(480,103,320,2,Color("3e7996"))
		rect(636,100,8,8,mint)
		txt(56,63,"‹  Voltar",19,muted);hit(32,24,148,64,-1,"back")
		if page=="editor":editor_page()
		elif page in ["people","worlds"]:
			var people=page=="people"
			var data=g.catalog.people if people else g.catalog.worlds
			var first=clampi(g.selected-2,0,maxi(0,data.size()-5))
			var line="Escolha um destino para a expedição"
			if people:
				line=g.catalog.worlds[g.slot].label
				if g.travelers:line+="     •     J1   "+g.catalog.people[g.travelers[0]].label
			txt(640,143,line,18,mint,1)
			framebox(290,166,700,450)
			for i in range(first,mini(data.size()+1,first+6)):
				var y=182+70*(i-first)
				if i==data.size():
					row_box(307,y,666,64,i,"+   Novo personagem" if people else "+   Novo mundo")
					continue
				var e=data[i]
				var sub=g.CLASSES[e.job] if people else g.MODE[e.difficulty]
				var suffix=("J1  •  Em uso" if i in g.travelers else "Nível total  "+str(total_level(e))) if people else str(e.seals)+" / 9 selos"
				row_box(307,y,666,64,i,"",suffix)
				if people:portrait(e.look,347,y+60,1.65,0,g.active(e,"armor"))
				else:sprite("gate",347,y+54,1)
				txt(393,y+26,e.label,19,white);txt(393,y+49,sub if people else sub+"   •   "+str(e.seed),15,muted)
			txt(640,641,str(g.selected+1)+" / "+str(data.size()+1),15,muted,1)
		else:
			var n=g.page_count()
			var top=360-35*n
			framebox(331,top-18,618,n*70+28)
			for i in n:
				var y=top+70*i
				if page=="controls":row_box(348,y,584,60,i,g.LAYOUT[i])
				if page=="settings":
					var values=[str(roundi(100*g.bright))+"%","Desligado" if g.muted else "Ligado",str(g.scale_px+1)+"×","Sim" if g.effects else "Não",""]
					row_box(348,y,584,60,i,["Brilho","Som","Zoom solo","Efeitos de tela","Voltar"][i],values[i],i!=4)
				if page=="new_world":
					row_box(348,y,584,60,i,["Nome","Dificuldade","Semente","Criar mundo"][i],[show_value(g.new_label,0),g.MODE[g.difficulty],show_value(g.game_rng,2),""][i],i==1)
		var hint="Setas ou direcional para navegar     •     Enter / A para escolher     •     Esc / B para voltar"
		if g.editing:hint="Digite no teclado     •     Enter / A confirma     •     Esc / B cancela"
		elif page=="editor":hint="Q / R ou LB / RB para girar     •     X para sortear aparência     •     Enter / A para escolher"
		txt(640,687,hint,16,muted,1)
	if g.info:rect(165,644,950,32,dark);txt(640,667,g.info,17,gold,1)
func total_level(e):
	var n=0
	for i in 12:n+=g.level(e,i)
	return n
func editor_page():
	framebox(132,146,675,476);framebox(820,146,328,476)
	for i in [7,8]:
		row_box(832,510+(i-7)*46,304,42,i+3,Avatar.LABELS[i],Avatar.OPTIONS[i][g.look[i] if g.look.size()>i else 0],true)
	for i in 8:
		var value=Avatar.OPTIONS[i][g.look[i]] if i<7 else g.CLASSES[g.job]
		row_box(150,164+45*i,393,41,i,Avatar.LABELS[i] if i<7 else "Origem",value,true)
		if i in [1,3,4,5,6]:rect(309,177+45*i,14,14,Avatar.color(g.look,i))
	row_box(150,545,393,56,8,"Nome",show_value(g.new_label,8))
	row_box(561,545,225,56,9,"Concluir")
	dressing_room()
	for i in 3:
		var x=560+i*77
		rect(x,473,72,46,Color("13283d"));txt(x+36,504,["‹","Sorte","›"][i],18,mint,1);hit(x,473,72,46,-1,["prev","hit","next"][i])
	var j=g.job
	txt(984,207,g.CLASSES[j],26,mint,1)
	var icons=["lamp","pick","sword","pot","hoe","rod","bow","staff","staff","bomb","hand"]
	sprite(icons[j],984,306,4)
	txt(984,355,"Ofício inicial",16,muted,1)
	txt(984,389,"Sem bônus" if j==10 else "+3  "+g.SKILLS[[1,0,2,8,6,7,5,9,10,11][j]],20,gold,1)
	txt(984,438,"Na mochila",16,muted,1)
	txt(984,474,g.GIFT[j],18,white,1,294)
func slot_box(x,y,s,on=false,equipped=false):
	var c=Color("ffdd78") if on else Color("55e6ac") if equipped else Color("bd824c")
	rect(x,y,s-1,s-1,Color("32192a"))
	rect(x+2,y+2,s-5,s-5,c)
	rect(x+4,y+4,s-9,s-9,Color("70432b") if on else Color("37202a"))
	rect(x+5,y+8,s-11,s-13,Color("70402a") if on else Color("482b25"))
	if on:
		border(x,y,s-1,s-1,white);rect(x+4,y+3,s-9,2,white)
	if equipped:rect(x+5,y+s-6,s-11,3,mint)
func icon_cell(key,x,y,s,on,qty="",opacity=1.,equipped=false):
	slot_box(x,y,s,on,equipped)
	if key!=null:
		var icon=g.ico(key)
		var scale=minf((s-10.)/reg[icon].size.x,(s-10.)/reg[icon].size.y)
		sprite(icon,x+s*.5,y+s*.5+reg[icon].size.y*scale*.5,scale,Color(1,1,1,opacity))
	if qty!="":txt(x+s-5,y+s-5,qty,14,white,2)
func amount(key):
	if key in p.gear:return "+"+str(p.gear[key]) if p.gear[key]>0 else ""
	return str(g.quantity(p,key)) if g.quantity(p,key)>1 else ""
func meters(q):
	var accent=gold if not idx else mint
	var r=p.recent;var lv=g.level(p,r)
	var meters_data=[["heart","Vida",p.hp,g.hpmax(p),"c46660"],["drop","Mana",p.mp,80,"588bae"],["food","Comida",p.food,100,"c78d45"],["star",g.SKILLS[r]+" "+str(lv),p.xp[r]-lv*lv,2*lv+1,"538f77"]]
	txt(17,24,("J"+str(idx+1)+"   " if g.alive==2 else "")+p.label,16,accent,0,206)
	for i in 4:
		var m=meters_data[i];var y=32+21*i
		var n=clampf(m[2]/m[3],0,1)
		if i==3 and lv==100:n=1
		var fill=roundi(168*n)
		detail(25,y-2,280,94,101,12);detail(10,y-6,386,94,15,15)
		rect(39,y+3,fill,13,Color(m[4]).darkened(.22));rect(39,y+4,fill,7,Color(m[4]))
		rect(39,y+3,fill,2,Color(m[4]).lightened(.39))
		txt(44,y+14,m[1],13,white,0,102)
		txt(204,y+14,"XP" if i==3 else str(ceili(m[2]))+"/"+str(m[3]),13,white,2)
		sprite(m[0],25,y+20,1.2 if i!=2 else 1)
	var bx=14
	for effect in [["meat",p.buff,mint],["wire",p.slow,pink],["seed",p.get("root",0.),pink],["pet",p.summon,mint],["food",1 if p.food<20 else 0,pink]]:
		if effect[1]>0:
			rect(bx,119,33,30,dark);border(bx,119,33,30,effect[2]);sprite(effect[0],bx+16,141,1)
			if effect[0]!="food":txt(bx+30,147,str(ceili(effect[1])),12,effect[2],2)
			bx+=37
	framebox(w-113,13,100,100,true)
	drawmap(w-105,21,4,true)
	var k=g.zone(q);var x=w-127
	txt(x,32,g.LAND[k],18,white,2,240)
	txt(x,55,"Selos  "+str(g.progress)+" / 9",15,accent,2)
	txt(x,77,g.compass(p),14,white,2,253)
	var req=g.task({"row":k})
	var done=(p.quests&(1<<k))!=0
	txt(x,100,"Pedido entregue" if done else "Pedido   "+g.title(req[0])+"   "+str(g.quantity(p,req[0]))+" / "+str(req[1]),14,mint,2,250)
func hotbar(y,pad,opened):
	var x=w*.5-240
	if opened:framebox(x-8,y-8,496,64,true)
	else:detail(w*.5-264,y-15,0,94,264,44)
	for i in 10:
		var key=p.bar[i];var a=x+i*48
		if opened:
			icon_cell(key if key!="" else null,a,y,48,p.slot==i,amount(key))
			if not pad:txt(a+5,y+14,str((i+1)%10),12,white)
		else:
			a=w*.5-260+i*52
			var dy=y-3-int(i==p.slot)*5
			detail(a,dy,277+30*int(i==p.slot),56,26,28)
			if key!="":
				var icon=g.ico(key);var ratio=38./maxf(reg[icon].size.x,reg[icon].size.y)
				sprite(icon,a+26,dy+28+reg[icon].size.y*ratio*.5,ratio)
				txt(a+47,dy+50,amount(key),14,white,2)
			if not pad:
				detail(a-1,dy-2,370,55,8,9)
				ink(a+7,dy+11,str((i+1)%10),12,white,1)
		if opened:hit(a,y,48,48,-2,i)
	if opened:return
	var sel=p.bar[p.slot];var item=g.title(sel)
	if sel=="can":item+="   "+str(p.water)+"/10"
	if sel=="pick":item+="   /   "+str(p.dur)
	if item!="":ribbon(item,y-46)
func affordable(r):
	if g.mode==3:return true
	for key in r[2]:
		if g.count(p,key)<r[2][key]:return false
	return true
func costs(r):
	if g.mode==3:return "Livre no Criativo"
	var a=[]
	for k in r[2]:a.append(g.title(k)+"  "+str(g.count(p,k))+"/"+str(r[2][k]))
	return "    ".join(a)
func close_btn(x,y):
	rect(x,y,27,26,Color("53232a"));border(x,y,27,26,Color("ca8155"));txt(x+13,y+20,"×",21,white,1);hit(x,y,27,26,-1,0)
func backpack_ui(pad):
	var mid=w*.5
	var left=maxf(14,mid-422);var right=w-left-222
	var ar=g.menu_list(p)
	p.row=clampi(p.row,0,maxi(0,ar.size()-1))
	var bag=g.backpack(p);var basic=g.recipes(p,7)
	framebox(left,188,188,164 if basic.size()>3 else 112,true)
	txt(left+94,217,"Fabricação",18,mint if p.tab==7 else gold,1)
	for i in basic.size():
		var x=left+16+i%3*52;var y=228+i/3*52;var re=basic[i]
		icon_cell(re[0],x,y,52,p.tab==7 and p.row==i,str(re[1]) if re[1]>1 else "",1 if affordable(re) else .56)
		hit(x,y,52,52,7,i)
	framebox(right,155,222,245,true)
	txt(right+97,182,"Equipamento",16,mint if p.tab==8 else gold,1)
	close_btn(right+183,165)
	rect(right+62,196,98,190,Color("3f2824"));border(right+62,196,98,190,Color("bb8349"))
	portrait(p.look,right+111,329,3,0,g.active(p,"armor"),true)
	txt(right+111,356,g.CLASSES[p.job],14,gold,1,90)
	for i in 8:
		var x=right+12+(i%2)*150;var y=195+48*(i/2);var key=g.EQUIP[i]
		icon_cell(key,x,y,48,p.tab==8 and p.row==i,"",1 if g.has_piece(p,key) else .22,g.active(p,key))
		hit(x,y,48,48,8,i)
	var x=mid-240
	var start=mini(p.get("first_item",0),10*maxi(0,(bag.size()-21)/10))
	if p.tab==5:
		if p.row<start:start=10*(p.row/10)
		if p.row>=start+30:start=10*(p.row/10-2)
	p.first_item=start
	framebox(x-8,515,496,160,true)
	for i in 30:
		var j=start+i;var key=bag[j] if j<bag.size() else null
		var a=x+48*(i%10);var b=523+48*(i/10)
		icon_cell(key,a,b,48,p.tab==5 and p.row==j,amount(key) if key!=null else "")
		if key!=null:hit(a,b,48,48,5,j)
	if bag.size()>30:
		for i in 2:
			var y=534+i*76
			framebox(mid+254,y,36,45,true);txt(mid+272,y+30,"▲" if i==0 else "▼",15,white,1)
			hit(mid+254,y,36,45,-3,"pageup" if i==0 else "pagedown")
	hotbar(457,pad,true)
	var key=ar[p.row]
	var desc="";var c=white
	if p.tab==7:
		desc=costs(key);c=mint if affordable(key) else pink;key=key[0]
	elif p.tab==8:
		desc=("Ativo" if g.active(p,key) else "Guardado" if g.has_piece(p,key) else "Vazio")+"  •  "+g.DESC[p.row]
	else:
		if key=="":desc="Liberar atalho"
		elif key=="ration":desc="Comer"
		elif key in g.BUILD or key in g.HANDHELD:desc="Selecionar na barra"
		elif key in g.EQUIP:desc="Equipar ou guardar"
		elif key in ["food","meat","milk","salad","shroom"]:desc="Comer"
		else:desc="Material de fabricação"
	rect(mid-247,408,494,34,Color("211620ed"))
	txt(mid,431,g.title(key)+"    "+desc,15,c,1,477)
	txt(mid,702,"LB / RB   Painel      A   Usar      B   Fechar" if pad else "Q / R   Painel      E   Usar      C   Talentos      Tab   Fechar",14,white,1)
func furnace(pad,list,x):
	var r=list[p.row];var ore=r[2].keys()[0];var n=g.count(p,ore)
	var mid=x+282
	rect(x+19,208,526,277,Color("251925"))
	for i in list.size():
		var a=mid-list.size()*27+i*54
		var k=list[i][2].keys()[0]
		icon_cell(k,a,220,54,i==p.row,str(g.count(p,k)))
		hit(a,220,54,54,9,i)
	for i in 2:
		var a=mid-116+166*i
		rect(a,352,62,4,Color("be6840"))
		for j in range(-3,4):rect(a+62-abs(j)*4,352+j*4,4,4,gold)
	sprite("glow",mid,445,1.9,Color(1,.31,.12,.45))
	sprite("oven",mid,385,5)
	for i in 8:
		var t=fposmod(g.clock*1.7+i*.263,1.)
		rect(mid+int(sin(i+t*4)*23),356-int(58*t),4,5,Color(1,.65,.15,1.-t))
	icon_cell(ore,mid-205,313,80,false)
	icon_cell("ingot",mid+125,313,80,true)
	txt(mid-165,415,g.title(ore)+"  "+str(n)+"/2",15,mint if n>=2 else pink,1,164)
	txt(mid+165,415,g.title(r[0])+"  ×1",15,gold,1,165)
	rect(mid-104,432,208,40,Color("99442e") if affordable(r) else Color("51313a"))
	txt(mid,458,"A    Fundir" if pad else "E    Fundir",18,gold,1)
	hit(mid-104,432,208,40,9,p.row)
	txt(mid,521,"Escolha o minério    •    Duas unidades rendem uma barra",15,white,1)
func kitchen(pad,list,x):
	var top=clampi(p.row-2,0,maxi(0,list.size()-6))
	var r=list[p.row];var key=r[0]
	rect(x+20,211,246,282,Color("362123"))
	for i in range(top,mini(list.size(),top+6)):
		var item=list[i];var y=215+(i-top)*46
		if i==p.row:rect(x+24,y,238,44,Color("646031"));border(x+24,y,238,44,gold)
		sprite(g.ico(item[0]),x+48,y+39,1.6)
		txt(x+74,y+18,g.title(item[0])+"  ×"+str(item[1]),15,white)
		txt(x+74,y+37,g.title(item[2].keys()[0]),13,mint if affordable(item) else pink)
		hit(x+24,y,238,44,2,i)
	rect(x+279,211,266,282,Color("41261f"))
	sprite("pot",x+412,337,4)
	for i in 3:
		for j in 8:
			rect(x+394+i*15+int(5*sin(i+g.clock*3+j*.6)),269-j*5,5,5,Color(1,.93,.8,.7-j*.08))
	txt(x+412,362,"Ração para a vaca" if key=="feed" else "Dano +25%   •   90 s",16,gold,1)
	var i=0
	for k in r[2]:
		sprite(g.ico(k),x+307,398+i*31,1.25)
		txt(x+330,391+i*31,g.title(k),15,white,0,128)
		txt(x+523,391+i*31,str(g.count(p,k))+" / "+str(r[2][k]),15,mint if g.count(p,k)>=r[2][k] else pink,2)
		i+=1
	rect(x+295,440,234,39,Color("52672e") if affordable(r) else Color("633337"))
	txt(x+412,466,"A    Preparar" if pad else "E    Preparar",17,white,1)
	hit(x+295,440,234,39,2,p.row)
	txt(x+282,523,str(p.row+1)+" / "+str(list.size())+"     •     "+("Direcional" if pad else "Setas ou roda do mouse")+" para navegar",15,white,1)
func workshop(pad):
	var mid=w*.5;var x=mid-282;var t=p.tab;var list=g.menu_list(p)
	var color={0:gold,1:Color("a1d0ff"),2:Color("c6ed75"),3:mint,4:gold,9:Color("ff9762")}[t]
	p.row=clampi(p.row,0,maxi(0,list.size()-1))
	framebox(x,134,564,416,true)
	rect(x+8,142,548,54,Color("381f22"))
	sprite(g.STATIONS[t],x+42,191,2)
	if t in [0,3]:
		for i in [0,3]:
			var a=x+81+int(i==3)*192
			rect(a,151,185,36,Color("88512c") if i==t else Color("261724"))
			txt(a+92,176,g.TABS[i],19,color if t==i else muted,1)
			if i==t:rect(a,185,185,3,color)
			hit(a,151,185,39,i,-1)
	else:txt(x+78,176,g.TABS[t],23,color)
	close_btn(x+520,155)
	if t in [2,9]:
		if t==2:kitchen(pad,list,x)
		else:furnace(pad,list,x)
		hotbar(628,pad,false)
		return
	for i in list.size():
		var r=list[i];var a=x+20+(i%4)*56;var b=210+(i/4)*56
		icon_cell(r[0],a,b,56,p.row==i,str(r[1]) if r[1]>1 else "",1 if affordable(r) else .58)
		hit(a,b,56,56,t,i)
	rect(x+261,210,284,279,Color("301d23"));border(x+261,210,284,279,color)
	if list:
		var r=list[p.row];var key=r[0];var label="Moedas" if key=="sell" else g.title(key)
		if key in p.gear:label+="  +"+str(p.gear[key]+1)
		elif r[1]>1:label+="  ×"+str(r[1])
		sprite(g.ico(key),x+403,290,3.3);txt(x+403,321,label,20,color,1,264)
		var y=355
		for k in r[2]:
			var n=g.count(p,k)
			sprite(g.ico(k),x+290,y+7,1.2);txt(x+313,y,g.title(k),15,white,0,146)
			txt(x+525,y,str(n)+" / "+str(r[2][k]),15,mint if n>=r[2][k] else pink,2);y+=33
		rect(x+282,428,242,43,Color("326450") if affordable(r) else Color("643334"))
		var action={1:"Forjar",2:"Preparar",4:"Trocar",9:"Fundir"}.get(t,"Fabricar")
		txt(x+403,456,("A    " if pad else "E    ")+action,17,white,1);hit(x+282,428,242,43,t,p.row)
	var hint="Mochila e baús próximos"
	if t==1:
		sprite("anvil",x+132,458,3)
		hint="Forja   •   Melhore equipamentos ou crie acessórios"
	if t==4:hint="Na mochila    "+str(g.quantity(p,"coin"))+" moedas"
	if t in [0,3]:hint=("LB / RB" if pad else "Q / R")+"   Trocar aba      •      "+hint
	txt(mid,525,hint,15,white,1)
	hotbar(628,pad,false)
func talent_ui(pad):
	var x=w*.5-282
	framebox(x,100,564,512)
	txt(x+24,142,"Talentos",24,mint);close_btn(x+520,117)
	for j in 12:
		var a=x+18+(j%2)*267;var y=161+(j/2)*61;var lv=g.level(p,j);var pts=lv/5-p.tal[j]
		rect(a,y,259,56,Color("364d63") if p.row==j else Color("132538"))
		if p.row==j:border(a,y,259,56,mint)
		txt(a+11,y+22,g.SKILLS[j],16,white);txt(a+245,y+22,"Nv. "+str(lv),15,gold,2)
		txt(a+11,y+43,str(p.tal[j])+" investidos",13,muted)
		txt(a+245,y+43,"+"+str(pts)+" livre" if pts>0 else "XP  "+str(int(p.xp[j])),13,mint if pts>0 else muted,2)
		hit(a,y,259,56,6,j)
	txt(w*.5,554,"A cada 5 níveis, invista 1 ponto para ganhar +3 na habilidade.",15,mint,1,530)
	txt(w*.5,586,"A   Investir     L3   Fechar" if pad else "E   Investir     C   Fechar",16,white,1)
func bar(x,y,a,b,ratio,c):
	rect(x,y,a,b,Color("080e1f"));rect(x+2,y+2,(a-4)*clampf(ratio,0,1),b-4,c)
	rect(x+2,y+2,(a-4)*clampf(ratio,0,1),1,Color(1,1,1,.4))
func drawmap(x,y,s,mini):
	var level=0 if mini else p.zoom
	var step=[1,8,32][level]
	var n=21 if mini else 132
	var base=(g.tile(p.x)+(Vector2i.ZERO if mini else p.offset))/step-Vector2i.ONE*(n/2)
	if level==2:base=Vector2i(-6,-6)
	rect(x-3,y-3,n*s+6,n*s+6,Color("060913"))
	var colors=[Color("c58e72"),Color("ac6041"),Color("7d8fb4"),Color("599f62"),Color("65a5b1"),Color("ca9a48"),Color("9d76b2"),Color("ac5854"),Color("68538a")]
	var data=g.seen if level==0 else g.coarse[level-1]
	for j in n:
		for i in n:
			var q=base+Vector2i(i,j)
			if not data.has(q):continue
			var c=colors[g.zone(q) if level==0 else data[q]]
			if level==0:
				var t=g.cell(q)
				if t=="sea":c=Color("327bc0")
				elif t in ["stone","edge","wall"]:c=c.darkened(.6)
				elif t in ["ore","torch"]:c=gold
				elif t=="grave":c=pink
				elif t=="tree":c=Color("338450")
				if not g.mist.get(idx,{}).has(q):c=c.darkened(.3)
			rect(x+i*s,y+j*s,s,s,c)
	var icons={}
	for k in 9:
		if k in g.linked:icons[g.center(k)]="gate"
		if g.seen.has(g.ruins[k]):icons[g.ruins[k]]="rune"
		if k in g.known and k>=g.progress:icons[g.bosses[k]]="light"
	for q in g.boxes:
		if g.cell(q)=="grave":icons[q]="grave"
	if p.mark!=null:icons[p.mark]="coin"
	for q in icons:
		var a=q/step-base
		if a.x<0 or a.y<0 or a.x>=n or a.y>=n:continue
		sprite(icons[q],x+a.x*s,y+a.y*s+7,.84)
	for j in g.alive:
		var a=g.tile(g.party[j].x)/step-base
		if a.x>=0 and a.y>=0 and a.x<n and a.y<n:
			rect(x+a.x*s-3,y+a.y*s-3,10,10,dark);rect(x+a.x*s-2,y+a.y*s-2,8,8,gold if j==0 else mint)
	if not mini:
		txt(x+8,y+22,["Local","Região","Mundo"][level]+"   /   "+str(g.tile(p.x)-g.HOME),14,muted)
		txt(x+516,y+22,g.compass(p),14,gold,2)
func hud():
	dst=ui;hits.clear()
	if g.scene=="title":title_menu();return
	if idx>=g.party.size():return
	p=g.party[idx]
	var pad=g.devices[idx]>=0
	if g.town.s.up:
		outdoor_labels();village_hud(pad);return
	if g.effects and p.flash>0:
		for i in 8:
			var tint=Color(1,.13,.11,p.flash*(1-i/8.))
			rect(i*8,0,8,720,tint);rect(w-8-i*8,0,8,720,tint)
			rect(0,i*8,w,8,tint);rect(0,712-i*8,w,8,tint)
	for a in halos:
		if a[2]=="shot":
			if g.effects:sprite("glow",a[0],a[1]+18*z,z*.375,Color(a[3],.76))
			continue
		var r=.61+sin(g.clock*6+a[0])*.04
		sprite("glow",a[0],a[1]+48*z*r,z*r,Color(1.3,.68,.32,.56))
	var accent=gold if idx==0 else mint
	var q=g.tile(p.x)
	if not p.menu:
		if g.town.s.own:
			var tip="LB + RB • Subir" if pad else "V • Subir"
			if g.portal_near(p)!=null:tip=("A" if pad else "E")+" • Portal da fazenda"
			if g.town.passage:tip="Confirmar volta • "+("LB + RB" if pad else "V")
			txt(w*.5,24,tip,14,mint,1)
		var v=point(g.pos(p.target))
		if pad:
			for corner in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
				var pt=v+corner*7*z
				var u=pt-Vector2(corner.x*3*z,0)
				var l=pt-Vector2(0,corner.y*3*z)
				seg(pt,u,dark,z+2);seg(pt,l,dark,z+2)
				seg(pt,u,mint,z);seg(pt,l,mint,z)
		elif p.bar[p.slot] in ["sword","bow","staff","bomb","scepter","grenade"]:
			var u=size*.5+p.aim*34*z
			rect(u.x-6,u.y-1,12,2,white);rect(u.x-1,u.y-6,2,12,white)
		elif p.bar[p.slot] in ["pick","hoe","can",""] or p.bar[p.slot] in g.BUILD:
			border(v.x-8*z,v.y-8*z,16*z,16*z,white)
			border(v.x-8*z-1,v.y-8*z-1,16*z+2,16*z+2,Color(0,0,0,.46))
		for a in g.pops:
			var u=point(a[0]);txt(u.x,u.y-32,a[1],16,a[2],1)
		if g.progress<9 and (g.active(p,"finder") or g.progress in g.known):
			var d=p.x.direction_to(g.pos(g.bosses[g.progress]))
			var u=size*.5+d*209
			if g.near(q,g.bosses[g.progress])>9:sprite("light",u.x,u.y+11,1.2)
		for e in g.enemies:
			if e.boss and e.awake and e.x.distance_to(p.x)<260 and e.hp>0:
				var by=501 if point(e.x).y<388 else 157
				rect(w*.5-144,by,288,32,dark);txt(w*.5,by+20,g.foe_name(e),16,white,1,280);bar(w*.5-140,by+23,280,7,e.hp/e.max,pink);break
		hotbar(643,pad,false)
	if not p.menu or (p.menu==1 and p.tab!=6):meters(q)
	if not p.menu and p.nt<=0 and not p.line:
		var what=g.cell(p.target)
		if what in ["anvil","merchant","closed","scroll","chest","beacon","bed","oven","pot","gate","soil","crop","rune","bench","cow","grave"]:
			var action="Pedido e ecos" if what=="scroll" else "Regar" if what=="soil" else g.title(what)
			if what in ["gate","beacon"]:action="Abrir portal"
			var prompt=("A   " if pad else "E   ")+action
			rect(w*.5-105,554,210,28,dark);txt(w*.5,574,prompt,15,mint,1)
	if p.menu==1:
		if p.tab in [7,5,8]:backpack_ui(pad)
		elif p.tab==6:talent_ui(pad)
		else:workshop(pad)
	elif p.menu:menu(pad)
	if p.nt>0:
		var y=552 if not p.menu else 119 if p.menu==1 and p.tab in [5,7,8] else 559 if p.menu==1 and p.tab!=6 else 660
		rect(w*.5-235,y,470,31,dark);txt(w*.5,y+21,p.note,15,gold,1,450)
	if g.scene=="pause" or g.scene=="end":pause_menu()
	if g.alive==2:rect(0,0,2,720,dark);rect(w-2,0,2,720,dark)
func menu(pad):
	var x=w*.5-286
	panel(x,37,572,612)
	var head=["","","Cartografia","Guia de campo","Rede de faróis","Baú compartilhado","Correio das marés"][p.menu]
	txt(x+21,81,head,25,gold)
	txt(x+550,80,"B  Voltar" if pad else "Esc  Voltar",15,muted,2)
	if p.menu==6:
		if challenge_panel(x,pad):return
		var r=g.task(p)
		sprite("scroll",w*.5,213,3)
		txt(w*.5,249,g.LAND[p.row],24,mint,1)
		txt(w*.5,301,g.LORE[p.row],16,white,1,526)
		txt(w*.5,378,"Pedido de provisões",18,gold,1)
		txt(w*.5,425,g.title(r[0])+"    "+str(g.quantity(p,r[0]))+" / "+str(r[1]),22,white,1)
		txt(w*.5,484,"Recompensa de "+str(r[2])+" moedas e 2 ensopados",16,muted,1)
		txt(w*.5,578,"Entregue!" if p.quests&(1<<p.row) else "A / E   Entregar",21,mint,1)
		return
	if p.menu==2:
		drawmap(x+22,94,4,false)
		txt(w*.5,642,"Setas  Mover    •    Q/R ou LB/RB  Zoom    •    A/E  Marcar",14,white,1)
		return
	if p.menu==3:
		if p.get("page",0)>0:
			field_guide(x,pad);return
		txt(w*.5,627,"‹    "+("LB / RB" if pad else "Q / R")+"    •    Bestiário das nove regiões    ›",17,gold,1)
		var lines=["Nove guardiões roubaram a luz das marés.","Siga o eco da bússola e procure os portais a pé.","Mãos livres em árvores. 4 madeiras fazem a bancada.","","Mover     WASD  /  analógico esquerdo","Mira     mouse  /  uma casa à frente no controle","Usar item     clique esquerdo  /  RT ou X","Interagir e pescar     E ou clique direito  /  A","Esquiva    espaço / B     •     Escudo    Shift / LT","Atalho     números ou roda  /  LB e RB","Comer     Q  /  direcional cima","Retornar ao farol     R  /  direcional baixo","Mochila   Tab ou I / Y     •     Talentos   C / L3","Mapa     M  /  View     •     Pausa   Esc  /  Start","","Minere veios brilhantes. Funda 4 minérios e faça","a próxima picareta na bigorna. Use pontes na água.","Are com a enxada, plante e use o regador.","Na dupla, o mundo segue enquanto você cria itens."]
		for j in lines.size():txt(x+23,119+26*j,lines[j],16,mint if j==0 or j==15 else white,0,520)
		return
	var tabs=["Depositar","Retirar"] if p.menu==5 else ["Destino"]
	var a=530.0/tabs.size()
	for i in tabs.size():
		if i==p.tab or tabs.size()==1:rect(x+21+a*i,96,a-2,33,Color("295269"))
		txt(x+21+a*(i+.5),118,tabs[i],14,mint if i==p.tab else white,1,a-5)
	var ar=g.menu_list(p)
	p.row=clampi(p.row,0,maxi(0,ar.size()-1))
	var top=clampi(p.row-5,0,maxi(0,ar.size()-10))
	if not ar:txt(w*.5,250,"Sem itens",20,muted,1)
	for j in range(top,mini(top+10,ar.size())):
		var y=138+(j-top)*40
		if p.row==j:rect(x+21,y,530,39,Color("343b58"));rect(x+21,y,3,39,gold)
		var item=ar[j]
		var icon="gate";var text="";var info="";var c=muted
		if p.menu==4:
			text=item
			if g.town.s.own and j==0:
				info="Mundo externo" if not g.town.passage else "Aguardando a dupla" if g.town.passage.has(p.id) else "Confirmar volta"
				c=mint
		else:
			icon=g.ico(item);text=g.title(item)
			info="× "+str(g.boxes.get(p.stash,{}).get(item,0) if p.menu==5 and p.tab==1 else g.quantity(p,item))
			if item in p.gear:info="Nível "+str(p.gear[item])
			elif item=="":info="Liberar atalho"
			elif item in g.AUTO and item not in g.HANDHELD:info="Passivo  "+info
		if p.menu==4:stamp_facade(Vector2(x+29,y+2),9,.235)
		else:sprite(icon,x+46,y+35,1.55)
		txt(x+73,y+25,text,16,white,0,201);txt(x+541,y+25,info,14,c,2,262)
	var hint="Selecione para viajar"
	if p.menu==5:hint="Transfira uma unidade por vez"
	txt(w*.5,571,hint,16,mint,1)
	txt(w*.5,600,"Direcional  Navegar    •    A  Confirmar" if pad else "Setas  Navegar    •    Enter ou E  Confirmar",15,white,1)
	txt(w*.5,630,str(p.row+1 if ar else 0)+" / "+str(ar.size())+"    •    "+str(g.quantity(p,"coin"))+" moedas",14,muted,1)
func pause_menu():
	rect(0,0,w,720,Color(.02,.03,.08,.7))
	var x=w*.5
	panel(x-225,132,450,458)
	if g.scene=="end":
		sprite("beacon",x,315,2)
		txt(x,375,"A maré voltou!",32,gold,1)
		txt(x,423,"Nove selos. O farol brilha outra vez.",18,white,1)
		txt(x,460,"A jornada termina. As ilhas continuam suas.",16,mint,1)
		txt(x,539,"Pressione um botão para continuar",15,muted,1);return
	txt(x,189,"Pausa",30,gold,1)
	var a=["Continuar","Brilho   "+str(int(g.bright*100))+"%","Áudio   "+("Não" if g.muted else "Sim"),"Zoom   "+str(zoom())+"×","Tremor e brilho extra   "+("Sim" if g.effects else "Não"),"Salvar e continuar","Salvar e voltar ao menu"]
	for j in a.size():
		if j==g.pause_idx:rect(x-195,207+46*j,390,44,Color("28435b"))
		txt(x,234+46*j,a[j],18,mint if j==g.pause_idx else white,1)
	txt(x,552,"Reconecte o controle para continuar" if g.disconnected else "Enter / A  Confirmar     Esc / B  Voltar",15,pink if g.disconnected else muted,1)

const FaunaArt=preload("res://arte/fauna.png")
const GiantArt=preload("res://arte/gigantes.png")
func giant(row,idx,center,s,tint,flip=false):
	var dims=Vector2(160,128)
	var src=Vector2(idx,row)*dims
	var corner=(center-dims*s*.5).round()
	var size=dims*s
	if flip:size.x=-size.x
	dst.draw_texture_rect_region(GiantArt,Rect2(corner,size),Rect2(src,dims),tint)
	if g.capture:records.append(["g",src.x,src.y,dims.x,dims.y,corner.x,corner.y,s,tint.to_html(),flip])

func colossus(a,v,shift,tint):
	var row=g.species(a)-73
	var c=Color(g.GEM[row])
	var t=g.clock
	var f=int(t*10.)%12
	var center=v+Vector2(0,shift-21)*z
	if row==1:
		center.y+=10*z
		if a.has("chain"):
			for j in range(a.chain.size()-1,-1,-1):
				var pt=point(a.chain[j])
				var size=(1.-.056*j)*z
				giant(6,1 if j==4 else 3 if j in [1,6] else 0,pt,size,tint)
				if j==4:
					glow(a.chain[j],32,gold)
	if a.awake:
		glow(a.x-Vector2(0,39),90,c*.69)
		for j in 12:
			var alpha=fposmod(t*.7+j*.473,1.)
			var tip=center+Vector2(59*sin(t*1.33+j*4.56),40.-alpha*92.).round()*z
			if j%4==0:flare(tip,c,2+sin(alpha*PI))
			else:rect(tip.x,tip.y,z,2*z,Color(c,sin(alpha*PI)))
		if a.warn>0:
			var r=51+a.warn*29
			for j in 3:arc_px(center,r,c,t*4.+j*TAU/3,1.35,1)
	giant(row,f,center,z,tint,a.get("rightward",false))
	if row==1 and g.pearl(a):
		var weak=point(a.chain[4])
		arc_px(weak,11,gold,-t*3,4.5)
		flare(weak,gold,4+sin(t*8))
	if a.awake and a.warn>0:
		for j in [-1,1]:
			var pt=center+Vector2(44*j,-11+sin(t*5)*9)*z
			flare(pt,c,6+sin(t*8)*2)
			flare(pt,white,3)

func specimen(id,frame_id,center,scale_factor,tint=Color.WHITE):
	if id>=73:
		giant(id-73,int(g.clock*10.)%12 if scale_factor>1 else 0,center,scale_factor*.56,tint)
		return
	var n=id if id<51 else id-51
	var dims=Vector2(40,40) if id<51 else Vector2(96,88)
	var cols=48 if id<51 else 20
	var cell_id=n*4+frame_id
	var src=Vector2(cell_id%cols,cell_id/cols)*dims
	if id<51:src.y+=448
	var corner=(center-dims*scale_factor*.5).round()
	dst.draw_texture_rect_region(FaunaArt,Rect2(corner,dims*scale_factor),Rect2(src,dims),tint)
	if g.capture:records.append(["f",src.x,src.y,dims.x,dims.y,corner.x,corner.y,scale_factor,tint.to_html()])
func creature(a,v):
	var id=g.species(a)
	var c=Color(g.COLORS[a.k])
	var tm=g.clock
	var role=a.get("role","")
	var r=29 if a.boss else 11
	var alt=a.get("height",0.)
	shadow(v.x,v.y+4*z,r,7 if a.boss else 3)
	if a.warn>0:charge(a,v)
	if a.has("flight"):
		var dest=point(a.flight.to)
		var amount=a.flight.time/a.flight.len
		var radius=30 if a.boss else 18
		core_px(dest,radius,Color(c,.18))
		arc_px(dest,radius,c,0,TAU,2);arc_px(dest,radius,white,-PI*.5,TAU*(1-amount))
		if alt< -3:
			arc_px(v,r*.8,c,tm*4,4.,2);arc_px(v,r*.56,white,-tm*4,3.2)
			for j in 6:
				var u=v+Vector2.from_angle(j*1.047+tm*3)*r*z
				flare(u,c,2)
			glow(a.x,40,c);return
	if id in [18,35] and not a.awake and a.hp>=a.max and role=="":
		sprite("bush3" if id==18 else "ore6",v.x,v.y+9*z,z)
		if sin(tm*3)>.72:flare(v-Vector2.UP*z*2,c,2)
		return
	var shift=-alt+sin(tm*5+id)*(2. if a.boss or id in [16,22,34,42,45] else .7)
	var center=v+Vector2(0,(shift-(13 if a.boss else 7))*z)
	if a.rush.length()>20:
		var axis=a.rush.normalized()
		for j in [-1,1]:
			var u=axis.orthogonal()*j*(22 if a.boss else 8)
			line_px(v,u,u-axis*32,c,2)
			line_px(v,u,u-axis*14,white,1)
	if id in [59,71,76] and a.awake:
		for other in g.enemies:
			if other.hp>0 and other.get("link",-1)==id and other.get("role","")=="lock":
				var link=point(other.x)-Vector2(0,8*z)
				seg(center,link,Color(c,.6),4*z);seg(center,link,white,z)
				flare(center.lerp(link,fmod(tm*1.5,1.)),c,4)
	if role!="":
		c=mint if role=="heal" else gold if role=="ember" else pink
		arc_px(center,19,c,tm*3,4.7,2);glow(a.x,48,c)
	var frame_id=int(tm*(9 if a.warn>0 else 5)+id)%4
	var tint=Color(2,1.55,1.65) if a.hit>0 or (a.warn>0 and a.warn<.12) else Color.WHITE
	if id==2 and not a.awake:tint=Color(.83,.91,.99)
	if a.boss:
		glow(a.x,133,Color("a38a8c"));glow(a.x-Vector2(0,37),79,Color("765d67"))
		if a.hp<a.max*.5:
			for j in 7:
				var o=center+Vector2(sin(j*7.1+tm*2)*33,24-fposmod(j*13+tm*31,62)).round()*z
				flare(o,c,2)
	if a.has("fuse"):core_px(v,22,Color(c,.35));arc_px(v,23,white,0,TAU*(1-a.fuse/.56))
	if id>=73:colossus(a,v,shift,tint)
	else:specimen(id,frame_id,center,z,tint)
	if a.get("shell",0.)>0 or (id in [1,38,43] and a.warn>0):
		arc_px(center,r+8,mint,a.ang-1.39,2.78,3)
		arc_px(center,r+9,white,a.ang-1.39,2.78)
	if not a.boss and (a.hp<a.max or role!=""):
		rect(v.x-18,v.y-26*z,36,4,dark);rect(v.x-18,v.y-26*z,36*a.hp/a.max,3,pink if role=="" else c)
func tide_fx():
	for a in g.beams:
		if a.x.distance_to(p.x)>550:continue
		var u=point(a.x);var v=point(a.end);var delta=a.end-a.x
		var c=Color(a.get("tone",g.COLORS[a.k]))
		var axis=delta.normalized().orthogonal()
		if a.wait>0:
			seg(u,v,Color(c,.19),z*a.r*2)
			for j in [-1,1]:
				var offset=axis*j*a.r*z
				seg(u+offset,v+offset,c,z)
			for j in 6:
				var b=u.lerp(v,fposmod(j/6.+g.clock*.63,1.))
				rect(b.x,b.y,2*z,2*z,white)
			flare(u,c,3+6*(1.-a.wait/a.delay))
		else:
			for j in 4:
				var col=[Color(c,.23),c.darkened(.15),c.lerp(white,.54),white][j]
				seg(u,v,Color(col,col.a*minf(1.,a.t*7)),z*a.r*[3.2,1.99,1.1,.44][j])
			for j in 6:
				var q=j/6.+.08
				if a.get("tone","")==g.GEM[0]:
					var base=u.lerp(v,j/6.)
					for h in 4:
						var next=u.lerp(v,(j+(h+1.)*.25)/6.)
						if h!=3:next+=axis*z*round(13*sin(j*99+h*52+floor(g.clock*24)*87))
						seg(base,next,c,z*3);seg(base,next,white,z)
						base=next
				glow(a.x.lerp(a.end,q),41,c*.72)
				flare(u.lerp(v,q)+axis*z*round(sin(g.clock*42+j*12)*a.r),white,3)
	for a in g.pools:
		if p.x.distance_to(a.x)>385:continue
		var u=point(a.x);var r=a.r
		var c=Color({"void":"cc70ff","acid":"b1f248","fire":"ff5931","wax":"49c2ff","root":"77e985"}[a.kind])
		if a.wait>0:
			core_px(u,r,Color(c,.17));arc_px(u,r,c,0,TAU)
			arc_px(u,r,white,-PI/2,TAU*(1.-a.wait/a.delay));continue
		if a.kind=="void":
			glow(a.x,78,c*.72)
			for j in 4:
				var d=1.-fposmod(g.clock*.9+j*.25,1.)
				arc_px(u,12+66*d,Color(c,1.-d),g.clock*4+j*1.57,1.6,2)
			core_px(u,r,Color("180a30"))
		var fade=minf(1.,a.t*4)
		core_px(u,r,Color(c.darkened(.47),.51*fade))
		arc_px(u,r,c,g.clock,5.8,1)
		for j in 8:
			var v=u+(Vector2.from_angle(2.4*j+g.clock*.41)*sqrt(j/9.)*r).round()*z
			var t=fposmod(j*.73+g.clock*1.55,1.)
			if a.kind=="fire":
				line_px(v,Vector2.ZERO,Vector2(sin(t*5)*2,-t*13),Color(c,fade),3)
				line_px(v,Vector2.ZERO,Vector2(0,-t*7),gold,2)
			else:arc_px(v,2+t*3,Color(c.lerp(white,.5),1.-t),j,5.)
		glow(a.x,r*2.2,c*.62)
	for a in g.links_fx:
		var u=point(a[0]);var v=point(a[1])
		seg(u,v,Color(mint,a[2]),z*3);flare(u.lerp(v,1-a[2]/.62),mint,5)
func challenge_panel(x,pad):
	var opt=g.Fauna.EXTRA[p.row]
	var ch=p.get("ch",0)
	rect(x+20,98,532,40,Color("28455a"))
	var label="Pedido" if ch==0 else "Eco "+str(ch)+" / "+str(opt.size())
	txt(w*.5,124,"‹     "+label+"     ›",18,mint,1)
	txt(w*.5,631,("LB / RB" if pad else "Q / R")+"   Alternar pedido e ecos     •     "+str(g.challenges_done())+" / 19",15,muted,1)
	if ch==0:return false
	var id=opt[ch-1]
	txt(w*.5,184,g.LAND[p.row],18,gold,1)
	specimen(id,int(g.clock*5)%4,Vector2(w*.5,312),3)
	txt(w*.5,478,g.Fauna.TITLES[id],23,mint,1)
	txt(w*.5,510,g.Fauna.TIPS[id],15,white,1,516)
	var line="A / E    Convocar    •    24 moedas e 2 barras"
	if g.solved.has(-id):line="A / E    Repetir    •    5 moedas e 1 barra"
	for foe in g.enemies:
		if foe.hp>0 and g.species(foe)==id:line="A / E    Entrar na luta"
	if g.progress<=p.row:line="Vença "+g.NAMES[p.row]+" para liberar"
	txt(w*.5,578,line,17,gold,1,514)
	return true

func field_guide(x,pad):
	var k=p.page-1
	var group=g.roster(k)
	var sid=group[p.bookidx]
	var tone=Color(g.COLORS[k])
	txt(x+25,113,g.LAND[k],18,mint)
	for i in group.size():
		var id=group[i];var y=126+i*40
		rect(x+18,y,266,38,Color("2c5162") if p.bookidx==i else Color("182d43"))
		if i==p.bookidx:rect(x+18,y,4,38,tone)
		specimen(id,0,Vector2(x+46,y+20),1. if id<51 else .40)
		txt(x+73,y+25,g.Fauna.TITLES[id],14,gold if id>=51 else white,0,203)
	var mid=x+423
	txt(mid,158,"Inimigo" if sid<51 else "Guardião" if sid<60 else "Eco opcional",17,gold,1)
	rect(mid-126,178,252,222,Color("0a2031"))
	specimen(sid,int(g.clock*5)%4,Vector2(mid,292),5 if sid<51 else 2.6)
	txt(mid,431,g.Fauna.TITLES[sid],18,mint,1,253)
	var words=""
	var y=465
	for word in g.Fauna.TIPS[sid].split(" "):
		if font.get_string_size(words+" "+word,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x>243:
			txt(mid,y,words,15,white,1);words="";y+=21
		words+=((" " if words else "")+word)
	txt(mid,y,words,15,white,1)
	if sid>=60:txt(mid,569,"Eco vencido" if g.solved.has(-sid) else "Use o pergaminho local",14,gold,1)
	txt(w*.5,621,"‹    "+("LB / RB" if pad else "Q / R")+"   Região    •    ↑ ↓   Criatura    •    "+str(k+1)+" / 9    ›",16,mint,1)

const Port=preload("res://Porto.gd")
const ART=preload("res://arte/porto.png")
func art(x,y,sx,sy,b,h):
	x=round(x);y=round(y)
	if x>w or x+b*z<0 or y>720 or y+h*z<0:return
	dst.draw_texture_rect_region(ART,Rect2(x,y,b*z,h*z),Rect2(sx,sy,b,h))
	if g.capture:records.append(["P",x,y,sx,sy,b,h,z])
const OUTDOORS=[preload("res://arte/vila.png"),preload("res://arte/fazenda.png")]
const AUTUMN=[preload("res://arte/vila2.png"),preload("res://arte/fazenda2.png")]
const WINTER=[preload("res://arte/vila3.png"),preload("res://arte/fazenda3.png")]
const SUMMER=[preload("res://arte/vila1.png"),preload("res://arte/fazenda1.png")]
const TERRAINS=[OUTDOORS,SUMMER,AUTUMN,WINTER]
const GRASS_VARIANTS=[6,11,12,13,14]
const SOIL=preload("res://arte/canteiros.png")
const Breeze=preload("res://Brisa.gd")
const GROVE=preload("res://arte/bosque.png")
const LOOKS=[
	[0,1,1,3,3,5,0,0,1],[1,2,2,0,0,1,1,0,2],[0,3,3,6,2,2,2,0,0],
	[1,1,7,0,4,5,1,2,1],[1,3,8,6,0,1,4,3,2],[0,0,6,3,2,7,0,1,1],
	[0,2,1,1,1,6,0,0,0],[1,4,6,6,1,0,5,4,3],[0,0,3,2,4,6,3,0,1],
	[1,2,9,0,2,4,1,1,0],[0,4,2,3,4,3,4,0,2],[1,1,4,4,0,2,5,0,3]]
func stile(i):return LOOKS[i%12]
func tiny(style,v,face,moving):
	var a=0 if face.y>0 else 3 if face.y<0 else 1 if face.x<0 else 2
	for n in 3:rect(v.x-z*(9-n),v.y+(n-1)*z,z*(18-2*n),z,Color("2d213b59"))
	var f=int(g.clock*12)%8 if moving else 0
	var parts=avatar.layers(style,a,f+8*int(Avatar.blink(g.clock)),false)
	for group in ["feet","rear","cloth","cuffs","head"]:
		for run in parts[group]:
			rect(v.x+(run[0]-Avatar.CX)*z,v.y+(run[1]-Avatar.SOLE)*z,run[2]*z,z,run[3])
func plate(v,msg,col):
	var width=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+18
	rect(v.x-width/2,v.y-18,width,25,Color("142235df"))
	rect(v.x-width/2,v.y+6,width,2,col)
	txt(v.x,v.y,msg,15,col,1)
func currents(m):
	for a in Port.Land.GLINT[m]:
		if not m and (abs(a[1]-392)<39 or abs(a[1]-776)<39):continue
		var v=point(Vector2(a[0],a[1]))
		if v.x<0 or v.x>w or v.y<0 or v.y>720:continue
		var tick=g.clock*1.9+a[0]*.06+a[1]*.35
		var wave=sin(tick)
		if wave<.12:continue
		var x=v.x+round(2*sin(tick*.5))*z
		rect(x,v.y,(2+round(wave*4))*z,z,Color(.7,1.,1.,wave*.46))
		if wave>.92:rect(x+3*z,v.y-z,z,3*z,Color(.84,1.,1.,.44))
	for a in Port.Land.FISH[m]:
		if not m and (abs(a[1]-392)<45 or abs(a[1]-776)<45):continue
		var phase=g.clock*(.44+a[1]%5*.035)+a[0]
		var pos=Vector2(a[0]+sin(phase)*18,a[1]+cos(phase)*7).round()
		var v=point(pos)
		if v.x< -18*z or v.x>w+18*z or v.y<0 or v.y>720:continue
		var dir=1 if cos(phase)>0 else -1
		var col=Color("143960d8") if int(a[1]/16)%4 else Color("ffb36cc4")
		rect(v.x-6*z,v.y+3*z,13*z,3*z,Color("11285560"))
		for j in range(-7,6):
			var r=2 if abs(j)<4 else 1 if j>=-4 else 0
			var y=v.y+roundi(maxi(0,-j-3)*.42*sin(g.clock*7.+phase))*z
			rect(v.x+j*dir*z,y-r*z,z,(2*r+1)*z,col)
			if j== -7:rect(v.x+j*dir*z,y-2*z,z,5*z,col)
		rect(v.x-2*z,v.y-z,5*z,z,Color("83e0da6b"))
		rect(v.x+dir*3*z,v.y-z,z,z,Color("e4fcbea6"))
const BUILDINGS=preload("res://arte/fachadas.png")
const WIDTHS=[64,58,64,62,64,64,65,52,53,67,35,35]
static func facade_id(i,stall):return 11 if i==7 and not stall else i
func stamp_facade(v,k,sz,night=false,alpha=1.,rotor=-1):
	var sx=144*(k%4);var sy=160*(k/4)+480*int(night)
	var b=Vector2(144,160)
	if rotor>=0:sx=48*rotor;sy=960;b=Vector2(48,48)
	var target=Rect2(v.round(),(b*sz).round())
	dst.draw_texture_rect_region(BUILDINGS,target,Rect2(Vector2(sx,sy),b),Color(1.,1.,1.,alpha))
	if g.capture:records.append(["B",target.position.x,target.position.y,sx,sy,target.size.x,target.size.y,alpha])
# As camadas externas são registradas no pé da fachada, em píxeis do mundo.
const SURROUND=[preload("res://arte/patios.png"),preload("res://arte/beirais.png"),preload("res://arte/sombras.png"),preload("res://arte/reflexos.png"),preload("res://arte/contato.png"),preload("res://arte/varandas.png")]
const DRIP_LINE=[-54,-57,-58,-58,-51,-64,-48,-47,-54,-61,-42,-19]
var sun_vector=Vector2.ZERO
var sun_amount=0.
var lantern_amount=0.
var lit_posts=[]
# Uma coluna da máscara representa a altura. O relógio só muda o eixo Y
# da transformação, preservando os pés e a largura original da silhueta.
static func solar_vector(minutes):
	var angle=clampf((minutes-720.)/360.,-1.,1.)
	return Vector2(.74*angle,.21+.24*angle*angle)

static func sunlight(minutes,raining):
	var daylight=smoothstep(360.,455.,minutes)*(1.-smoothstep(990.,1110.,minutes))
	return daylight*(.085 if raining else .415)

static func dusk(minutes):
	return Daylight.darkness(minutes)

func surround(layer,at,sx,sy,b,h,opacity=1.,ratio=0.):
	var scale_px=z if ratio==0. else ratio
	if opacity<=.002 or at.x>w or at.y>720 or at.x+b*scale_px<0 or at.y+h*scale_px<0:return
	dst.draw_texture_rect_region(SURROUND[layer],Rect2(at.x,at.y,b*scale_px,h*scale_px),Rect2(sx,sy,b,h),Color(1,1,1,opacity))
	if g.capture:records.append(["E",at.x,at.y,sx,sy,b,h,scale_px,layer,opacity])

func project_shadow(pt,k,axis,strength):
	if strength<.003 or absf(axis.y)<.01:return
	var half=76 if k<12 else 27 if k<27 else 16
	var h=156 if k<12 else 68 if k<27 else 38
	var reach=(half+absf(axis.x)*h)*z
	if pt.x< -reach or pt.x>w+reach or pt.y< -h*z or pt.y>720+maxf(5.,-axis.y*h)*z:return
	var source=Rect2(k%8*160+80-half,k/8*160,2*half,h)
	dst.draw_set_transform_matrix(Transform2D(Vector2(z,0),axis*z,pt))
	dst.draw_texture_rect_region(SURROUND[2],Rect2(-half,-4,2*half,h),source,Color(1.,1.,1.,strength))
	dst.draw_set_transform_matrix(Transform2D.IDENTITY)
	if g.capture:records.append(["D",pt.x,pt.y,k,half,h,z,axis.x,axis.y,strength])

static func lamp_shadow(ground_delta):
	# A luz vem da luminária, não da base do poste.
	var d=ground_delta.length()
	if d>=57. or d<1.:return Vector3.ZERO
	var a=ground_delta*.021
	return Vector3(a.x,a.y,.34*(1.-smoothstep(12.,57.,d)))

func actor_shadow(pt,k):
	if pt.x< -46*z or pt.x>w+46*z or pt.y< -32*z or pt.y>720+32*z:return
	project_shadow(pt,k,sun_vector,sun_amount)
	for lamp in lit_posts:
		var ray=lamp_shadow((pt-lamp)/z)
		if ray.z>.003:project_shadow(pt,k,Vector2(ray.x,ray.y),ray.z*lantern_amount)
	if k==28:shadow(pt.x,pt.y,6,1)

static func crop_stage(a):
	return 3 if a[1]>=Port.DAYS[a[0]] else 1+int(a[1]>0)

static func grove_index(kind,x,y):
	if kind!=6:return kind
	return GRASS_VARIANTS[absi(hash(Vector2i(x,y)))%GRASS_VARIANTS.size()]

func eave_rain(pt,k):
	if not g.effects or not g.town.s.rain or k in [9,11]:return
	for j in 4:
		var side=-1 if j%2==0 else 1
		var fx=side*(WIDTHS[k]-7-(j/2)*11)
		var progress=fposmod(g.clock*1.6+k*.46+j*.78,2.)
		if progress>1.18:continue
		var fy=lerpf(float(DRIP_LINE[k]),4.,minf(1.,progress*progress))
		var tip=pt+Vector2(fx,round(fy))*z
		if progress<1.:rect(tip.x,tip.y,z,z*2,Color("b3e5fbab"))
		else:rect(tip.x-2*z,tip.y,4*z,z,Color("dffaff9e"))

# Máscara da silhueta real, compartilhada pelas duas vistas. O recorte
# acompanha o telhado e deixa de fora o céu e a sombra translúcida no piso.
static var silhouettes:BitMap
static func behind_facade(k,delta):
	if delta.y>=0 or delta.y< -146 or abs(delta.x)>80:return false
	if not silhouettes:
		silhouettes=BitMap.new()
		silhouettes.create_from_image_alpha(BUILDINGS.get_image(),.75)
	for h in [6,17,26]:
		for dx in [-5,0,5]:
			var local=Vector2i(72+roundi(delta.x)+dx,146+roundi(delta.y)-h)
			if Rect2i(0,0,144,160).has_point(local) and silhouettes.get_bitv(local+Vector2i(k%4*144,k/4*160)):
				return true
	return false

static var foreground_mask:BitMap
static func behind_props(origin,delta,side):
	if delta.y>16 or delta.y< -52 or abs(delta.x)>119:return false
	if not foreground_mask:
		foreground_mask=BitMap.new()
		foreground_mask.create_from_image_alpha(SURROUND[5].get_image(),.72)
	var bounds=Rect2i(side*112,0,112,96)
	for h in [10,18,25]:
		for dx in [-5,0,5]:
			var sample=Vector2i(112+roundi(delta.x)+dx,68+roundi(delta.y)-h)
			if bounds.has_point(sample) and foreground_mask.get_bitv(origin+sample):
				return true
	return false

func porch(pt,i):
	var k=facade_id(i,g.town.s.shops[0])
	var row=k/4+3*g.town.season()
	var delta=p.street-g.pos(Port.ST[i])
	var origin=Vector2i((k%4+4*(row%2))*224,(row/2)*96)
	var at=pt-Vector2(112,68)*z
	if behind_facade(k,delta):
		surround(5,at,origin.x,origin.y,224,96,.28)
		return
	for side in 2:
		var opacity=.42 if behind_props(origin,delta,side) else 1.
		surround(5,at+Vector2(side*112*z,0),origin.x+side*112,origin.y,112,96,opacity)

func building(pt,i):
	var t=g.town
	var k=facade_id(i,t.s.shops[0])
	var v=pt-Vector2(72,146)*z
	var delta=p.street-g.pos(Port.ST[i])
	var hidden=behind_facade(k,delta)
	var alpha=.28 if hidden else 1.
	var night=lantern_amount>.42
	if k==9:portal_arch(pt,z,alpha,night)
	elif not hidden and lantern_amount>.16 and lantern_amount<.78:
		stamp_facade(v,k,z)
		stamp_facade(v,k,z,true,smoothstep(.16,.78,lantern_amount))
	else:stamp_facade(v,k,z,night,alpha)
	var row=k/4+3*t.season()
	surround(1,pt-Vector2(112,164)*z,(k%4+4*(row%2))*224,(row/2)*192,224,192,alpha)
	if k==2:
		stamp_facade(v+Vector2(8,15)*z,k,z,false,alpha,int(g.clock*9)%12)
	if hidden:return
	sky_light.facade(pt,k)
	# A luz da fachada é composta antes de quem passa à frente dela.
	var lit=maxf(lantern_amount,.46 if k in [9,5] else 0.)
	if lit>.01 and k!=11:
		surround(3,pt-Vector2(112,44)*z,(k%4)*224,(k/4)*96,224,96,lit)
		if lantern_amount>0. and g.effects:
			var tint=Color(.16,.8,1.,.26*lantern_amount) if i in [2,9] else Color(1.,.65,.22,.29*lantern_amount)
			sprite("glow",pt.x,pt.y+6*z,z*.97,tint)
	eave_rain(pt,k)
	if k==0:
		var center=v+Vector2(72,68)*z
		for n in 2:
			var dir=Vector2.UP.rotated(TAU*t.s.time/(720. if n==0 else 60.))
			for j in (7 if n==0 else 10):
				var a=center+(dir*j).round()*z
				rect(a.x,a.y,z*(2-n),z*(2-n),Color("242541"))
		rect(center.x-z,center.y-z,z*2,z*2,Color("b55629"))
	if not g.effects:return
	if k in [3,5,6]:
		var chimney={3:Vector2(106,20),5:Vector2(111,15),6:Vector2(100,23)}[k]
		for j in 6:
			var phase=fposmod(g.clock*.36+j/6.,1.)
			var pos=v+(chimney+Vector2(phase*14+sin(phase*9+g.clock)*3,-phase*32)).round()*z
			var r=round(2+phase*4)*z
			var vapor=Color(.91,.84,.76,.37*(1.-phase))
			rect(pos.x-r,pos.y-r+z,r*2,r*2-2*z,vapor)
			rect(pos.x-r+z,pos.y-r,r*2-2*z,z,vapor)
			rect(pos.x-r+z,pos.y+r-z,r*2-2*z,z,vapor)
	if k==5:
		for j in 10:
			var h=round(6+3*sin(g.clock*8+j*1.5)+4*sin(g.clock*11+j))
			rect(v.x+(102+2*j)*z,v.y+(137-h)*z,z*2,z*h,Color("ffae2abb"))
			rect(v.x+(102+2*j)*z,v.y+(138-round(h*.5))*z,z*2,z*round(h*.5),Color("fff19edd"))
			var y=fposmod(g.clock*18+j*3.3,25.)
			rect(v.x+(102+2*j)*z,v.y+(134-round(y))*z,z,z,Color("ffea88"))
func portal_arch(foot,scale_px,alpha,night=false):
	var v=(foot-Vector2(72,146)*scale_px).round()
	stamp_facade(v,9,scale_px,night,alpha)
	if not g.effects or alpha<1.:return
	var unit=maxi(1,roundi(scale_px))
	for j in 18:
		var h=fposmod(g.clock*10+j*9,42.)
		var a=v+(Vector2(72+round(20*sin(j*8+g.clock)),127-round(h))*scale_px).round()
		rect(a.x,a.y,unit,unit,Color(.65,1.,1.,sin(h*PI/42.)))
	sprite("glow",v.x+72*scale_px,v.y+79*scale_px,scale_px*.53,Color(.14,.89,1.,.38+.14*sin(g.clock*3)))
func soil_art(pt,sx,sy,b,h):
	dst.draw_texture_rect_region(SOIL,Rect2(pt.x,pt.y,b*z,h*z),Rect2(sx,sy,b,h))
	if g.capture:records.append(["S",pt.x,pt.y,sx,sy,b,h,z])

static func plot_mask(plots,cell):
	var mask=0
	if plots.has(cell+Vector2i.UP):mask|=1
	if plots.has(cell+Vector2i.RIGHT):mask|=2
	if plots.has(cell+Vector2i.DOWN):mask|=4
	if plots.has(cell+Vector2i.LEFT):mask|=8
	return mask

func puddles(t,m):
	# Busca esparsa, em blocos fixos do mapa, para as duas câmeras.
	var start=Vector2i((cam/(z*64.)).floor())
	var end=Vector2i(((cam+size)/(z*64.)).ceil())
	for y in range(start.y,end.y):
		for x in range(start.x,end.x):
			var h=absi(hash(Vector2i(x,y)))
			if h%3!=0:continue
			var cell=Vector2i(x*4+h%4,y*4+(h>>3)%4)
			if t.ground(cell,m)!="." or (m and t.s.tilled.has(cell)):continue
			var step=mini(3,(h+int(g.clock*8))%11) if g.effects else 3
			soil_art(point(Vector2(cell)*16),192+step*16,136,16,16)

func outside():
	var t=g.town;var s=t.s;var m=p.zoneid
	var epoch=t.season()
	var texture=TERRAINS[epoch][m]
	cam=(p.street*z-size*.5-Vector2(0,38)).round().clamp(Vector2.ZERO,texture.get_size()*z-size)
	dst.draw_texture_rect(texture,Rect2(-cam,texture.get_size()*z),false)
	if g.capture:records.append(["W",m+2*epoch,-cam.x,-cam.y,z])
	currents(m)
	if s.rain:puddles(t,m)
	var season=epoch
	sun_vector=solar_vector(s.time)
	sun_amount=sunlight(s.time,s.rain)
	lantern_amount=dusk(s.time)
	sky_light.begin(self,s)
	street_signs.clear()
	lit_posts.clear()
	for i in 11:
		if t.area(i)!=m:continue
		var site=point(g.pos(Port.ST[i]))
		var k=facade_id(i,s.shops[0])
		surround(0,site-Vector2(112,44)*z,(k%4)*224,(k/4+3*season)*112,224,112)
	var objects=[]
	t.breeze.populate(self,objects)
	if m:
		for cell in s.tilled:
			var pt=point(Vector2(cell)*16)
			if pt.x< -24*z or pt.x>w or pt.y< -16*z or pt.y>720+30*z:continue
			var h=absi(hash(cell))
			var a=s.soil.get(cell,[])
			var wet=s.rain or (a and a[2])
			soil_art(pt,16*plot_mask(s.tilled,cell),16*((h%4)+4*int(wet)),16,16)
			if a:objects.append([cell.y*16+15,cell.x*16+8,"crop",a])
	for i in 11:
		if t.area(i)!=m:continue
		var v=point(g.pos(Port.ST[i]))
		var k=facade_id(i,s.shops[0])
		surround(4,v-Vector2(112,30)*z,(k%4)*224,(k/4)*64,224,64)
		project_shadow(v,k,sun_vector,sun_amount)
	for obj in Port.Land.DECOR[m]:
		# As cercas genéricas deram lugar aos detalhes dos mesmos lotes.
		if obj[2]==8:continue
		if m and s.cleared.has(Vector2i(obj[0],obj[1])):continue
		var x=obj[0]*16+8;var y=obj[1]*16+11
		if x*z<cam.x-100*z or x*z>cam.x+w+100*z or y*z<cam.y-100*z or y*z>cam.y+720+100*z:continue
		var foot=point(Vector2(x,y))
		if obj[2]==7:
			sky_light.lantern(foot)
			if lantern_amount>.01 and g.effects:lit_posts.append(foot)
		project_shadow(foot,12+grove_index(obj[2],x,y),sun_vector,sun_amount)
		if obj[2]<3:
			soil_art(point(Vector2(x-30,y-16)),obj[2]*64,128,64,32)
			shadow(foot.x,foot.y,8,2)
		elif obj[2] in [3,4,5]:shadow(foot.x,foot.y,7,1)
		objects.append([y,x,"grove",obj[2]])
	for i in 11:
		if t.area(i)!=m:continue
		var at=g.pos(Port.ST[i])
		objects.append([at.y,at.x,"house",i])
		objects.append([at.y+16,at.x,"porch",i])
	for i in 12:
		if t.npm[i]!=m:continue
		var v=t.np[i]
		objects.append([v.y,v.x,"npc",i])
	for a in g.party:
		if a.zoneid==m:objects.append([a.street.y,a.street.x,"person",a.id])
	for i in 4:
		if t.area(Port.SHOP[i])!=m:continue
		for j in s.queues[i].size():
			var at=g.pos(Port.ST[Port.SHOP[i]])+Vector2(17*j-25,35+5*(j%2))
			objects.append([at.y,at.x,"guest",j+i*2])
	if m:
		for i in mini(8,s.hens):
			var at=g.pos(Port.ST[8])+Vector2(sin(i*6.6+g.clock*.6)*51,44+cos(i*7.9+g.clock*.9)*22)
			objects.append([at.y,at.x,"hen",i])
	# Conclua todas as sombras no chão antes de desenhar qualquer sprite.
	for ob in objects:
		match ob[2]:
			"person","guest","npc","hen":
				actor_shadow(point(Vector2(ob[1],ob[0])),28 if ob[2]=="hen" else 27)
			"crop":
				var a=ob[3]
				var pt=point(Vector2(ob[1],ob[0]))
				var stage=crop_stage(a)
				project_shadow(pt,28+3*a[0]+stage,sun_vector,sun_amount)
				shadow(pt.x,pt.y-z,3+stage,1)
	objects.sort_custom(func(a,b):return a[0]<b[0])
	for ob in objects:
		var pt=point(Vector2(ob[1],ob[0]));var x=pt.x;var y=pt.y;var i=ob[3]
		if x< -112*z or x>w+112*z or y< -28*z or y>720+180*z:continue
		match ob[2]:
			"crop":
				var f=crop_stage(i)
				var shift=0
				if g.effects and f>0:
					shift=roundi(Breeze.gust(Vector2(ob[1],ob[0]),g.clock,s.rain)*f*.68)
				var row=230+30*f
				if not shift:art(x-12*z,y-25*z,800+26*i[0],row,25,29)
				else:
					# Folhas e fruto inclinam, a raiz permanece no sulco.
					art(x+(-12+shift)*z,y-25*z,800+26*i[0],row,25,14)
					art(x+(-12+signi(shift))*z,y-11*z,800+26*i[0],row+14,25,6)
					art(x-12*z,y-5*z,800+26*i[0],row+20,25,9)
			"tuft","spark","pollinator","songbird":
				Breeze.small_life(self,pt,ob[2],i,season)
			"grove":
				var fade=i<3 and abs(ob[1]-p.street.x)<25 and ob[0]>=p.street.y and ob[0]-p.street.y<66
				var variant=grove_index(i,ob[1],ob[0])
				var bend=0
				if g.effects and (i<3 or i==6):
					var pos=Vector2(ob[1],ob[0])
					bend=Breeze.bend_at(pos,g.clock,s.rain,i)
					if i==6:bend=Breeze.swish(pos,m,g.party,bend)
				var sy=season*64+(bend+3)*256
				dst.draw_texture_rect_region(Breeze.POSES,Rect2(x-24*z,y-60*z,48*z,64*z),Rect2(variant*48,sy,48,64),Color(1,1,1,.33 if fade else 1.))
				if g.capture:records.append(["G",x-24*z,y-60*z,variant*48,sy,int(fade),0,z])
				if g.effects and i<3 and not fade:Breeze.shed(self,Vector2(ob[1],ob[0]),i,season)
				if i>=9:street_signs.append(pt-Vector2(0,26*z))
				if i==7 and lantern_amount>.01:sprite("glow",x,y-24*z,z*.85,Color(1.,.69,.29,.64*lantern_amount))
			"house":building(pt,i)
			"porch":porch(pt-Vector2(0,16*z),i)
			"npc","guest":
				var walk=ob[2]=="npc" and t.np[i].distance_to(g.pos(t.destination(i)))>2
				tiny(stile(i),pt,Vector2.DOWN if not walk else g.pos(t.destination(i))-t.np[i],walk)
				
			"person":
				var a=g.party[i]
				var behind=a.dig>0 and a.reach.y<0
				if behind:swing(a,pt)
				tiny(a.look,pt,a.dir,a.moving)
				if a.dig>0 and not behind:swing(a,pt)
			"hen":
				rect(x-5*z,y-8*z,11*z,7*z,dark);rect(x-4*z,y-8*z,9*z,6*z,white)
				rect(x+z,y-11*z,4*z,5*z,light_color());rect(x+z,y-12*z,3*z,2*z,pink);rect(x+5*z,y-9*z,2*z,z,gold);rect(x+3*z,y-10*z,z,z,dark)
	for a in g.party:
		if a.zoneid==m:sky_light.wanderer(point(a.street))
	t.breeze.sky(self,m,season)
	sky_light.finish(records,g.capture)

func outdoor_labels():
	var m=p.zoneid
	if g.town.s.rain:
		for i in 90:
			var v=Vector2(fposmod(i*227-g.clock*88,w),fposmod(i*97+g.clock*410,720))
			seg(v,v+Vector2(-4,14),Color(.79,.92,1.,.46-lantern_amount*.21),1)
	for pt in street_signs:plate(pt,"← Fazenda" if m==0 else "Vila →",gold)
	if p.menu or not m:return
	var at=point(g.pos(g.tile(p.street)+p.dir))
	var needed=g.town.need(p)
	if needed==-1:return
	var tint=Color("fff3c3") if needed!=p.tool else Color("baffba")
	for d in [Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
		var north=p.dir==Vector2i.UP
		var pos_px=at+d*Vector2(10 if north else 7,7)*z
		for end in [pos_px-Vector2(d.x,0)*(2 if north else 4)*z,pos_px-Vector2(0,d.y)*4*z]:
			seg(pos_px,end,Color("502b34ae"),z+2);seg(pos_px,end,tint,z)
func light_color():return Color("ffe8a5")
func paragraph(st,x,y,limit,n=16):
	for section in st.split("\n"):
		var line=""
		for word in section.split(" "):
			if font.get_string_size(line+word,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>limit:
				ink(x,y,line,n,INK);line=""
				y+=n+6
			line+=word+" "
		ink(x,y,line,n,INK);y+=n+8
	return y
func atlas_page(pad):
	var t=g.town
	var x=round(w*.5)-303
	var m=t.area(p.cursor)
	var tex=TERRAINS[t.season()][m]
	var at=Vector2(x+22,185)
	var dims=tex.get_size()*.25
	rect(0,0,w,720,Color("08152a7e"));journal(x,97,606,508)
	ink(x+22,136,"Destinos   /   "+("Volta do Rio" if m else "Porto de Cima"),22,PINE)
	ink(x+583,135,Port.AREA[p.zoneid]+" "+str(g.tile(p.street)),15,PINE,2)
	border(at.x-1,at.y-1,dims.x+2,dims.y+2,edge)
	dst.draw_texture_rect(tex,Rect2(at,dims),false)
	if g.capture:records.append(["W",m+2*t.season(),at.x,at.y,.25])
	for obj in Port.Land.DECOR[m]:
		if obj[2]>2 or (m and t.s.cleared.has(Vector2i(obj[0],obj[1]))):continue
		rect(at.x+obj[0]*4,at.y+obj[1]*4,4,4,Color("17493d99"))
	for i in Port.ST.size():
		if t.area(i)!=m:continue
		var v=at+Vector2(Port.ST[i])*4+Vector2(2,2)
		var on=p.cursor==i
		var k=facade_id(i,t.s.shops[0])
		var ratio=.16 if k<10 else .21
		var corner=(v-Vector2(72,146)*ratio).round()
		var row=k/4+3*t.season()
		surround(0,(v-Vector2(112,44)*ratio).round(),(k%4)*224,row*112,224,112,1.,ratio)
		stamp_facade(corner,k,ratio)
		surround(1,(v-Vector2(112,164)*ratio).round(),(k%4+4*(row%2))*224,(row/2)*192,224,192,1.,ratio)
		surround(5,(v-Vector2(112,68)*ratio).round(),(k%4+4*(row%2))*224,(row/2)*96,224,96,1.,ratio)
		if k==2:stamp_facade(corner+Vector2(8,15)*ratio,k,ratio,false,1.,2)
		if on:
			border(v.x-14,v.y-25,28,29,PINE);border(v.x-15,v.y-26,30,31,dark)
	for a in g.party:
		if a.zoneid!=m:continue
		var v=(at+a.street/4.).round()
		rect(v.x-5,v.y-5,11,11,dark);rect(v.x-3,v.y-3,7,7,mint if a.id==p.id else pink)
	var gate=at+Vector2(Port.GATE[m])*4
	plate(gate,"Vila →" if m else "← Campo",white)
	var ords=Port.ST[p.cursor]
	ink(x+22,490,Port.SITE[p.cursor]+"   "+str(ords),17,PINE)
	ink(x+22,520,"Vá pela estrada até "+str(Port.GATE[p.zoneid])+" para trocar de mapa." if m!=p.zoneid else "Você está em verde. Marque o local para exibir a direção.",15,INK)
	ink(x+22,550,"LB/RB ou Q/R  •  X ou F para usar" if m else "Pontes nas linhas 24 e 48   •   Saída da vila a oeste",15,INK)
	for j in Port.SITE.size():
		var y=166+j*30;var on=j==p.cursor
		rect(x+385,y,201,28,Color("a2c4a1") if on else Color("e9ca98"))
		ink(x+394,y+20,Port.SITE[j],15,PINE if on else INK,0,180)
		hit(x+385,y,201,28,j,"use")
	ink(x+22,583,"↑ ↓   Destino       A   Marcar       B   Voltar" if pad else "↑ ↓   Destino       Enter   Marcar       Esc   Voltar",16,PINE)
func building_label(i):
	var t=g.town
	if i==10:return "Gazeta"
	if i==7 and not t.s.shops[0]:return "Construir banca"
	var shop=Port.SHOP.find(i)
	var label=Port.SITE[i]
	if shop>=0:
		if not t.s.shops[shop]:label+=" • disponível"
		elif t.s.opened[shop]:label+=" • fila "+str(t.s.queues[shop].size())
	if i in [1,2] and not t.open_store(i):label+=" • fechado"
	return label
# Cinto, diário e instrumentos de Porto de Cima.
const KIT=preload("res://arte/cinto.png")
const INK=Color("4d302c")
const PINE=Color("285350")
func detail(x,y,u,v,a,b,scale_px=2,flip=false):
	x=roundi(x);y=roundi(y)
	dst.draw_texture_rect_region(KIT,Rect2(x,y,(-a if flip else a)*scale_px,b*scale_px),Rect2(u,v,a,b))
	if g.capture:records.append(["K",x,y,u,v,a,b,scale_px,flip])

func ink(x,y,text,n=15,color=INK,align=0,limit=0):
	text=str(text)
	if limit:
		while n>10 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>limit:n-=1
	x=roundi(x-align*.5*font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x)
	dst.draw_string(font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,n,color)
	if g.capture:records.append(["I",x,y,text,n,color.to_html()])

func tool_icon(slot):
	if slot<5:return slot
	if slot==Port.Kit.BASKET:return 5
	return 6+g.town.season()*2+slot-Port.Kit.FIRST

func swing(a,pt):
	var t=clampf(1.-a.dig/Port.SWING,0.,1.)
	var forward=Vector2(a.reach)
	var side=-1 if forward.x<0 else 1
	var tool=a.stroke
	var phase=smoothstep(.15,.60,t)*(1.-smoothstep(.75,1.,t)*.6)
	var f=clampi(roundi(phase*6+(1 if forward.y>0 else -2 if forward.y<0 else 0)),0,7)
	var id=tool_icon(tool)
	var hand=pt+Vector2(side*(5+phase*3),-11+phase*4+forward.y*6)*z
	if tool>=4:hand+=Vector2(forward.x*2,forward.y*3)*z
	var shoulder=Vector2(side*4,-11)
	arm(pt,shoulder,(hand-pt)/z,Avatar.color(a.look,5),Avatar.color(a.look,1),side*1.5,false)
	var flip=side<0
	if tool==Port.Kit.CAN:flip=not flip
	detail(hand.x-15*z,hand.y-15*z,f*30+240*int(id>=7),168+id%7*30,30,30,z,flip)
	grip_px(pt,(hand-pt)/z,Avatar.color(a.look,1),false)
	if not g.effects or t<.36:return
	var landing=point(a.impact)
	if tool==Port.Kit.CAN:landing.y-=3*z
	for i in 8:
		var u=clampf((t-.36)*2.-i*.047,0.,1.)
		if u<=0. or u>=1.:continue
		var off=Vector2((i*7%17-8)*u,2.-sin(PI*u)*(5+i%4))
		var loc=landing+off.round()*z
		var c=["e5a362","b3bac0","7ea741","b86837","75d7eb","f6d077","f6d077","ffd785"][tool]
		if tool==Port.Kit.CAN:
			loc=(hand+Vector2(side*6,0)*z).lerp(landing+Vector2(i%5-2,0)*z,u).round()
			loc.x+=roundi(sin(u*PI)*2)*side*z
			rect(loc.x-z,loc.y-z,3*z,4*z,Color("2e6498ae"))
		rect(loc.x,loc.y,z,2*z,Color(c))
		if i%2==0:rect(loc.x,loc.y,z,z,Color("ffefbc"))

func field_clock():
	var t=g.town;var s=t.s
	var k=3 if s.rain else 2 if s.time>=1110 or s.time<393 else 1 if s.time>=990 or s.time<455 else 0
	detail(80,10,200,0,89,34)
	detail(78,67,420,0,82,18)
	detail(8,8,k*48,0,48,48)
	ink(106,35,"%02d  %s"%[(s.day-1)%28+1,Port.SEASON[t.season()]],16,INK,0,128)
	ink(106,60,"%02d:%02d"%[t.hour(),int(s.time)%60],18,PINE)
	ink(238,59,"Ano "+str((s.day-1)/112+1),14,INK,2,60)
	detail(96,72,200,36,11,11)
	ink(121,89,s.cash,15,INK,0,62)
	detail(181,71,214,36,12,12)
	ink(229,89,s.pop,14,INK,2,28)

func field_guidepost(pad):
	var t=g.town
	var loc=g.tile(p.street)
	var remote=t.area(p.route)!=p.zoneid
	var dest=Port.GATE[p.zoneid] if remote else Port.ST[p.route]
	var dir=dest-loc
	var arrow="•" if dir==Vector2i.ZERO else ["→","↘","↓","↙","←","↖","↑","↗"][posmod(roundi(Vector2(dir).angle()/(PI/4)),8)]
	var label=Port.AREA[1-p.zoneid] if remote else Port.SITE[p.route]
	var x=w-242
	detail(x,10,300,0,116,23)
	detail(x-8,13,232,33,16,16)
	ink(x+31,35,t.status(),15,INK,0,189)
	detail(x+67,49,420,0,82,18)
	ink(x+149,71,arrow+"  "+label,15,PINE,1,142)
	hit(x-8,10,240,40,-1,"menu")
	hit(x+67,50,164,34,-1,"map")

func ribbon(msg,y):
	var a=mini(w-26,roundi(font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)+36)
	var x=roundi((w-a)/2.)
	detail(x,y,420,0,8,18)
	var at=x+16
	while at<x+a-16:
		var chunk=mini(65,ceili((x+a-16-at)*.5))
		detail(at,y,428,0,chunk,18);at+=chunk*2
	detail(x+a-16,y,494,0,8,18)
	ink(w*.5,y+22,msg,15,INK,1,a-22)

func tool_belt(pad):
	var t=g.town;var s=t.s
	var x=w/2-212
	var y=149 if point(p.street).y>552 else 628
	detail(x,y,0,50,212,44)
	for i in Port.TOOLS.size():
		var dx=x+4+52*i
		var selected=p.tool==i
		var dy=y+12-(6 if selected else 0)
		detail(dx,dy,277+int(selected)*30,56,26,28)
		detail(dx+2,dy+2,tool_icon(i)*26,142,24,24)
		if not pad:
			detail(dx-1,dy-2,370,55,8,9)
			ink(dx+7,dy+11,i+1,12,Color("fff0b4"),1)
		if i in [Port.Kit.FIRST,Port.Kit.SECOND]:
			detail(dx+25,dy+40,383,55,13,9)
			ink(dx+38,dy+54,s.seed[i-Port.Kit.FIRST],13,white,1,23)
		if selected:detail(dx+13,dy-12,338,54,13,9)
		hit(dx,dy,52,60,i,"tool")
	var near=g.town.near(p);var need=t.need(p)
	var msg=t.tool_name(p.tool)
	var use="A" if pad else "E"
	var action="X" if pad else "F"
	if not s.own:msg=use+"   Comprar fazenda"
	elif near[0]=="site":msg=use+"   "+building_label(near[1])
	elif near[0]=="gate":msg=use+"   Ir para a "+Port.AREA[1-p.zoneid]
	elif near[1]>=0:msg=use+"   Conversar com "+Port.N[near[1]][0]
	elif need==-2:msg=Port.CROP[s.soil[g.tile(p.street)+p.dir][0]]+"  ·  Regado"
	elif need==p.tool:msg=action+"   "+["Cortar","Quebrar pedra","Ceifar","Arar","Regar","Plantar ","Plantar ","Colher"][p.tool]+(t.tool_name(p.tool) if p.tool in [5,6] else "")
	elif need>=0:msg+="  ·  "+("Escolha sementes" if need==Port.Kit.FIRST else "Use "+t.tool_name(need).to_lower())
	elif not p.zoneid:msg=("Y" if pad else "Tab")+"   Caderno     "+("View" if pad else "M")+"   Mapa"
	if near[0]=="site" and t.closest(p)>=0 and s.own:
		msg+=("    B   " if pad else "    X   ")+"Conversar"
	if p.nt>0:msg=p.note
	elif pad and p.zoneid and near[0]!="site":msg="‹  LB     "+msg+"     RB  ›"
	ribbon(msg,y-39)

func journal(x,y,a,b):
	for row in [[0,4,"37263285"],[0,0,"4a2931"],[3,0,"915535"],[6,0,"ebb866"],[8,0,"895035"],[10,0,"dab07b"],[13,0,"f4dfb5"]]:
		var n=row[0];var c=Color(row[2])
		rect(x+n+7,y+n+row[1],a-2*n-14,b-2*n,c)
		rect(x+n,y+n+7+row[1],a-2*n,b-2*n-14,c)
	for dx in [x+6,x+a-28]:
		for dy in [y+4,y+b-31]:detail(dx,dy,255,34,14,14)

func village_hud(pad):
	var t=g.town
	field_clock()
	if not p.menu:
		field_guidepost(pad)
		tool_belt(pad)
	elif p.pageid=="map":atlas_page(pad)
	else:
		rect(0,0,w,720,Color("37273954"))
		var page=t.tab(p)
		var x=w/2-297
		journal(x,97,594,505)
		detail(x+25,112,232,33,16,16)
		rect(x+24,151,546,2,Color("ba895f"))
		ink(x+67,138,page[0],22,PINE,0,490)
		var y=paragraph(page[1],x+27,182,540)+6
		var rows=page[2]
		var count=mini(rows.size(),maxi(1,int((551-y)/37)))
		p.cursor=clampi(p.cursor,0,rows.size()-1)
		var start=clampi(p.cursor-count+1,0,rows.size()-count)
		for i in range(start,start+count):
			var on=p.cursor==i
			rect(x+25,y,544,33,Color("a2c4a1") if on else Color("e9ca98"))
			if p.pageid=="kit":detail(x+30,y+4,tool_icon(i)*26,142,24,24,1)
			elif on:detail(x+28,y+3,255,34,14,14)
			ink(x+60,y+23,rows[i],16,PINE if on else INK,0,500)
			hit(x+25,y,544,34,i,"use");y+=37
		ink(x+28,578,"↑ ↓    A   Escolher      B   Voltar" if pad else "↑ ↓   Enter / E   Escolher    Esc   Voltar",15,INK)
		ink(x+562,578,str(p.cursor+1)+" / "+str(rows.size()),15,INK,2)
	if p.menu and p.nt>0:ribbon(p.note,610)
	if g.scene=="pause":pause_menu()
	if p.fade>0:rect(0,0,w,720,Color(0,0,0,clampf(1.18-absf(2*p.fade/Port.FADE-1.)*1.18,0.,1.)))
