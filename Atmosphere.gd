extends RefCounted
# Luz da superfície. Cada câmera possui uma grade de iluminação e uma camada
# aditiva. Ambas são desenhadas antes dos nomes, da mira e da interface.
const Climate=preload("res://Clima.gd")
const MASKS=preload("res://arte/feixes.png")
const HALO=Rect2(0,384,256,256)
const CONE=Rect2(256,384,256,256)
const GRAIN=Rect2(512,384,256,256)
const AIR=Rect2(768,384,256,256)
const WINDOWS=[
	[[-21,-27,32],[21,-27,32],[0,-78,22],[-45,-31,29],[43,-31,29]],
	[[-28,-31,41],[19,-31,24],[-22,-68,28]],
	[[-37,-33,35],[37,-33,35],[0,-30,33]],
	[[-38,-33,38],[36,-33,38],[0,-31,34],[0,-72,24]],
	[[-44,-32,34],[39,-32,34],[0,-27,30]],
	[[-37,-40,36],[38,-18,45]],
	[[-33,-34,34],[31,-34,34],[-23,-83,23],[1,-31,29]],
	[[-24,-44,28],[21,-44,28],[47,-45,23]],
	[[-40,-40,26],[29,-40,26],[-12,-62,24]],
	[[0,-84,54],[0,-37,60],[-49,-31,40],[51,-31,40]],
	[[-30,-43,28],[30,-43,28],[0,-24,32]],[]]
var veil=TextureRect.new()
var air=Control.new()
var calls=[]
var field:Image
var texture:ImageTexture
var spacing=12
var span=Vector2.ZERO
var camera=Vector2.ZERO
var zoom=2
var clock=0.
var night=0.
var sunset=0.
var wet=false
var extra=true
var strength=1.
var cloud_power=0.
var grid_shift=Vector2.ZERO
var wind=Vector2.ZERO
var clouds=FastNoiseLite.new()
var base_cache:Image
var last_draw_count=0
var base_key=Color.TRANSPARENT

func setup(parent):
	# O mesmo céu nas duas câmeras. As frequências menores desenham
	# o corpo da nuvem e as maiores quebram a silhueta nas bordas.
	clouds.seed=751
	clouds.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	clouds.frequency=.0046
	clouds.fractal_type=FastNoiseLite.FRACTAL_FBM
	clouds.fractal_octaves=4
	clouds.fractal_gain=.44
	for layer in [veil,air]:
		layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		layer.material=CanvasItemMaterial.new()
		parent.add_child(layer)
	veil.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	veil.material.blend_mode=CanvasItemMaterial.BLEND_MODE_MUL
	air.material.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
	air.draw.connect(draw_air)
	hide_layers()

func hide_layers():
	veil.visible=false
	air.visible=false

static func darkness(minutes):
	return maxf(1.-smoothstep(350.,454.,minutes),smoothstep(1000.,1160.,minutes))

static func amber(minutes):
	return maxf(smoothstep(935.,1035.,minutes)*(1.-smoothstep(1035.,1140.,minutes)),.64*(1.-smoothstep(375.,493.,minutes)))

static func sky(shade,warmth,rain,brightness):
	var lit=Color(1.,1.-.138*warmth,1.-.29*warmth)
	if rain:lit=lit*Color(.73,.82,.94)
	var moon=Color(.145,.228,.52) * clampf(brightness,.75,1.5)
	if rain:moon*=Color(.81,.89,.94)
	var ambient=lit.lerp(moon,shade)
	ambient.a=1.
	return ambient

func cloud_cover(world):
	var point=world-wind
	var sample=clouds.get_noise_2d(point.x,point.y*1.36)
	return smoothstep(-.21,.36,sample)

func shade_ground(ambient,dims):
	var origin=(camera-grid_shift)/zoom
	var step_px=float(spacing)/zoom
	for y in dims.y:
		var point=origin+Vector2(0.,y*step_px)
		for x in dims.x:
			var shadow=cloud_cover(point)*cloud_power
			field.set_pixel(x,y,Color(ambient.r*(1.-.39*shadow),ambient.g*(1.-.31*shadow),ambient.b*(1.-.145*shadow)))
			point.x+=step_px

func begin(view,s):
	span=view.size;zoom=view.z;camera=view.cam
	extra=view.g.effects;clock=view.g.clock if extra else 0.
	night=darkness(s.time);wet=s.rain
	sunset=amber(s.time)*(.18 if wet else 1.)
	strength=view.g.bright
	calls.clear()
	cloud_power=0.
	if extra and not wet:
		cloud_power=smoothstep(425.,502.,s.time)*(1.-smoothstep(949.,1000.,s.time))
	# A malha diurna é mais espaçada. A luz de lampiões e janelas
	# sempre usa a malha fina, inclusive no começo do anoitecer.
	spacing=zoom*(10 if cloud_power>0. else 5)
	wind=Vector2(6.4,1.8)*clock
	var dims=Vector2i(ceil(span.x/spacing)+2,ceil(span.y/spacing)+2)
	if field==null or field.get_size()!=dims:
		field=Image.create(dims.x,dims.y,false,Image.FORMAT_RGBA8)
		texture=ImageTexture.create_from_image(field)
		base_cache=Image.create(dims.x,dims.y,false,Image.FORMAT_RGBA8)
		base_key=Color.TRANSPARENT
		veil.texture=texture
	# A origem da grade segue múltiplos inteiros do passo no mapa.
	# A câmera pode avançar um pixel sem deformar as bordas das nuvens.
	grid_shift=camera.posmod(spacing) if cloud_power>0. else Vector2.ZERO
	veil.position=-Vector2.ONE*spacing*.5-grid_shift
	veil.size=Vector2(dims)*spacing
	air.size=span
	var ambient=sky(night,sunset,wet,strength)
	if wet:
		var lit=sky(night,sunset,false,strength)
		var tint=Climate.TINT[view.weather_kind]
		ambient=lit*tint.lerp(Color(.86,.91,1.),night)
		if extra and view.weather_kind==Climate.STORM:
			var gleam=Climate.flash(clock)
			stamp(AIR,Vector2.ZERO,span,Color(.62,.76,1.,gleam*.18))
			ambient=ambient.lerp(Color(.89,.95,1.),gleam*.21)
	if view.weather_kind==Climate.FOG:
		var amount=Climate.fog_strength(view.weather_kind,s.time)
		cloud_power*=1.-amount*.8
		ambient=ambient.lerp(Color(.65,.74,.8),amount*.36*(1.-night))
	# Reutiliza o fundo enquanto a cor quantizada do céu não muda.
	var key=Color.from_rgba8(roundi(ambient.r*255),roundi(ambient.g*255),roundi(ambient.b*255),roundi(night*255))
	if key!=base_key:
		base_key=key
		if night<=.001:base_cache.fill(ambient)
		else:
			for y in dims.y:
				var vy=y*spacing/span.y*2.-1.
				for x in dims.x:
					var vx=x*spacing/span.x*2.-1.
					var light=1.-.46*night*smoothstep(.18,1.85,vx*vx+vy*vy)
					base_cache.set_pixel(x,y,Color(ambient.r*light,ambient.g*light,ambient.b*light))
	if cloud_power>0.:shade_ground(ambient,dims)
	else:field.blit_rect(base_cache,Rect2i(Vector2i.ZERO,dims),Vector2i.ZERO)
	veil.visible=view.weather_kind==Climate.FOG or night>.001 or sunset>.001 or wet or cloud_power>0.
	if night>.001:stamp(AIR,Vector2.ZERO,span,Color(.067,.125,.365,.38*night))
	if sunset>.001:stamp(AIR,Vector2.ZERO,span,Color(1.,.44,.085,.087*sunset))
	if extra:shafts(view.p.zoneid,s.time)

func visible_at(center,radius):
	return center.x>=-radius and center.y>=-radius and center.x<=span.x+radius and center.y<=span.y+radius

func stamp(src,pos,dims,col):
	if col.a<.001 or pos.x>span.x or pos.y>span.y or pos.x+dims.x<0 or pos.y+dims.y<0:return
	calls.append([src,Rect2(pos,dims),col])

func halo(center,rx,ry,col):
	var size_px=Vector2(rx,ry)*zoom
	stamp(HALO,center-size_px,2*size_px,col)

# A queda elíptica mistura primeiro a luz das fontes com o ambiente.
# A saturação suave evita estourar a cor nas entradas com vários lampiões.
func pool(center,rx,ry,col,power):
	if power<.001 or not visible_at(center,maxf(rx,ry)*zoom):return
	var at=(center+grid_shift)/spacing
	var a=rx*zoom/spacing;var b=ry*zoom/spacing
	for y in range(maxi(0,floori(at.y-b)),mini(field.get_height(),ceili(at.y+b)+1)):
		var dy=(y-at.y)/b
		var row=1.-dy*dy
		for x in range(maxi(0,floori(at.x-a)),mini(field.get_width(),ceili(at.x+a)+1)):
			var dx=(x-at.x)/a
			var q=row-dx*dx
			if q<=0.:continue
			var c=field.get_pixel(x,y)
			var fall=minf(1.,power*q*q*q)
			c.r+=(1.-c.r)*fall*col.r
			c.g+=(1.-c.g)*fall*col.g
			c.b+=(1.-c.b)*fall*col.b
			field.set_pixel(x,y,c)

func wanderer(foot):
	# A luz suave acompanha quem está caminhando longe da vila.
	var at=foot-Vector2(0,10)*zoom
	pool(at,78,60,Color(.92,.87,.79),night*.50)
	pool(at,26,35,Color(1.,.96,.9),night*.49)
	if extra:halo(foot,52,39,Color(1.,.68,.29,night*.095))

func lantern(foot):
	if night<=.001 or not visible_at(foot,zoom*96):return
	var bulb=foot-Vector2(0,24)*zoom
	var energy=night*(.96+.03*sin(6.3*clock+(foot.x+camera.x)/zoom)+.01*cos(clock*11.))
	pool(foot,87,64,Color(1.,.74,.39),.90*energy)
	pool(bulb,28,32,Color(1.,.77,.48),1.16*energy)
	halo(bulb,30,30,Color(1.,.60,.19,.57*energy))
	halo(foot,76,45,Color(1.,.53,.12,.215*energy))
	if extra:stamp(CONE,bulb-Vector2(29,0)*zoom,Vector2(58,39)*zoom,Color(1.,.70,.32,.17*energy))

func facade(foot,k):
	if k==11 or not visible_at(foot,190*zoom):return
	var cold=k==9 or k==2
	var tint=Color(.22,.85,1.) if cold else Color(1.,.65,.24)
	var light=Color(.42,.87,1.) if cold else Color(1.,.78,.44)
	var energy=maxf(night,.28 if k in [5,9] else 0.)
	if energy<=.001:return
	var porch=foot+Vector2(0,5)*zoom
	pool(porch,96,56,light,night*.62)
	for window in WINDOWS[k]:
		var at=foot+Vector2(window[0],window[1])*zoom
		var r=window[2]
		pool(at,r,r*.90,light,night*1.04)
		halo(at,r*1.14,r,Color(tint,energy*(.32 if cold else .28)))
	if k==9:
		pool(foot,94,70,light,night*.91)
		halo(foot,96,41,Color(.06,.82,1.,.24*energy))
	elif k==5:
		var fire=foot+Vector2(40,-9)*zoom
		pool(fire,66,54,Color(1.,.55,.13),night)
		halo(fire,64,59,Color(1.,.28,.025,energy*(.46+.06*sin(clock*6.2))))
	elif extra:
		halo(porch,61,30,Color(1.,.55,.16,.14*night))

func shafts(zone,minutes):
	# Clareiras fixas no mapa. A câmera só recorta os feixes.
	var daylight=1.-night
	var energy=(.31*daylight+.245*night+.045*sunset)*(.105 if wet else 1.)
	var tone=Color(1.,.92,.65).lerp(Color(.32,.63,1.),night)
	var drift=clock*.28
	var origin=camera/zoom
	var limit=(camera+span)/zoom
	var left=floori((origin.x-250)/318.)
	var top=floori((origin.y-215)/259.)
	for y in range(top,floori((limit.y+215)/259.)+1):
		for x in range(left,floori((limit.x+250)/318.)+1):
			var h=absi(hash(Vector3i(x,y,zone+1)))
			var phase=float(h%125)*.40
			var center=Vector2(x*318+68+h%161,y*259+53+(h>>8)%147)
			center+=Vector2(6*sin(drift+phase)+9*cos(minutes*.006),3*cos(drift*.8+phase))
			var q=(.76+float((h>>5)%37)/100.)
			var extent=Vector2(320,384)*q
			var pos=(center-extent*.5)*zoom-camera
			# Uma abertura pode começar pouco além da textura do feixe.
			var margin=16*zoom if cloud_power>0. else 0
			if pos.x>=span.x or pos.y>=span.y or pos.x+extent.x*zoom<=-margin or pos.y+extent.y*zoom<=0:continue
			var pulse=.82+.13*sin(drift+phase)+.05*sin(clock*.86+phase)
			if cloud_power>0.:
				# A luz atravessa uma abertura e recorta a sombra ao tocar o chão.
				var spot=pos+Vector2(.5+.29*[.57,.39,.68][h%3],.77)*extent*zoom
				var cover=cloud_cover((spot+camera)/zoom)
				pool(spot,107*q,62*q,Color(1.,.94,.77),.98*pulse*cloud_power)
				pulse*=1.+.32*cloud_power*cover
			stamp(Rect2((h%3)*320,0,320,384),pos,extent*zoom,Color(tone,pulse*energy))
			if wet:continue
			for j in 12:
				var t=fposmod(phase+j*.621-clock*.035,1.)
				var u=.5+(t-.48)*[.57,.39,.68][h%3]+.078*sin(phase+j*4.1+drift*.63)
				var loc=pos+Vector2(u,t)*extent*zoom
				var a=pow(sin(PI*t),3)*(.32+.25*sin(phase+clock*1.6+j))
				var r=zoom*(3 if j%3 else 4)
				stamp(GRAIN,loc,Vector2.ONE*r,Color(tone,a))

func beam_strength():
	var peak=0.
	for call in calls:
		if call[0].position.y==0 and call[0].size.x==320:peak=maxf(peak,call[2].a)
	return peak

func finish(records,capture):
	if veil.visible:
		texture.update(field)
		if capture:records.append(["N",field.get_width(),field.get_height(),spacing,Marshalls.raw_to_base64(field.get_data()),grid_shift.x,grid_shift.y])
	air.visible=not calls.is_empty()
	if air.visible:air.queue_redraw()
	if capture:
		for call in calls:
			var src=call[0];var dst=call[1]
			records.append(["R",dst.position.x,dst.position.y,src.position.x,src.position.y,src.size.x,src.size.y,dst.size.x,dst.size.y,call[2].to_html()])

func draw_air():
	last_draw_count=calls.size()
	for call in calls:air.draw_texture_rect_region(MASKS,call[1],call[0],call[2])
