extends "res://Expeditions.gd"

const View=preload("res://View.gd")
const LAYOUT=["Solo • teclado e mouse","Dupla • teclado + controle","Dupla • dois controles","Solo • controle"]
const TABS=["Construir","Forja","Cozinha","Energia","Loja","Mochila","Talentos","Básicos","Equipamentos","Fundição"]
var layout=0
var selected=0
var panels=[]
var pause_idx=0
var muted=false
var bright=1.0
var effects=true
var scale_px=2
var capture=false
var game_rng=1
var mouse_lock=false
func _ready():
	test="--test" in OS.get_cmdline_user_args()
	capture="--frames" in OS.get_cmdline_user_args()
	get_tree().auto_accept_quit=false
	for i in 8:
		samples.append(load("res://arte/s"+str(i)+".wav"))
		var a=AudioStreamPlayer.new();a.volume_db=-9;add_child(a);voices.append(a)
	town.climate.setup_audio(self)
	music=AudioStreamPlayer.new()
	music.stream=load("res://arte/lume.ogg");music.stream.loop=true
	music.volume_db=-12;add_child(music)
	if DisplayServer.get_name()=="headless":vol=0
	elif not test:music.play()
	game_rng=randi_range(1000,999999)
	read_catalog()
	make_views()
	if test:call_deferred("surface_tests" if "--porto" in OS.get_cmdline_user_args() else "tests")
func make_views():
	for v in panels:v.hide();v.queue_free()
	panels=[]
	var n=1 if scene=="title" else alive
	for i in n:
		var v=View.new()
		v.g=self;v.idx=i;v.size=Vector2(1280.0/n,720);v.position=Vector2(v.size.x*i,0);v.clip_contents=true
		add_child(v);panels.append(v);v.setup()
func assign():
	var pads=Input.get_connected_joypads()
	if layout==0:devices=[-1]
	elif layout==1 and pads.size()>=1:devices=[-1,pads[0]]
	elif layout==2 and pads.size()>=2:devices=[pads[0],pads[1]]
	elif layout==3 and pads.size()>=1:devices=[pads[0]]
	else:return false
	return true
const Avatar=preload("res://Avatar.gd")
var screen="home"
var editing=false
var typing=""
var new_label=""
var difficulty=0
var job=1
var look=[]
var facing=0
func go(page,index=0):
	if panels:panels[0].hits.clear()
	screen=page;selected=index;editing=false;info=""
func to_title():
	if not save_game():return
	scene="title";travelers=[];go("home");make_views()
var closing=false
func close_game():
	if closing:return
	closing=true
	set_process(false);set_process_input(false)
	music.stop()
	for voice in voices:voice.stop()
	await get_tree().create_timer(.15).timeout
	get_tree().quit()
func _exit_tree():
	if music:music.stop()
	for voice in voices:voice.stop()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if save_game():close_game()
		else:scene="play"
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and scene=="play" and not test:scene="pause";pause_idx=0
func page_count():
	match screen:
		"home":return 3
		"settings":return 5
		"controls","new_world":return 4
		"worlds":return catalog.worlds.size()+1
		"people":return catalog.people.size()+1
	return 12
func accept_person(uid):
	if uid<0:return
	if uid in travelers:info="Este personagem já foi escolhido por J1.";return
	travelers.append(uid)
	if travelers.size()==devices.size():
		play()
		if scene=="title":travelers.pop_back()
	else:go("people",catalog.people.size())
func finish_edit(ok):
	if ok and typing.strip_edges()!="":
		if screen=="new_world" and selected==2:game_rng=int(typing)
		else:new_label=typing.strip_edges()
	editing=false
func type_key(e):
	match e.keycode:
		KEY_ESCAPE:finish_edit(false)
		KEY_ENTER,KEY_KP_ENTER:finish_edit(true)
		KEY_BACKSPACE:typing=typing.left(maxi(0,typing.length()-1))
		_:
			var number=screen=="new_world" and selected==2
			if e.unicode>=32 and e.unicode<65535 and typing.length()<(6 if number else 16):
				if not number or e.unicode in range(48,58):typing+=String.chr(e.unicode)
func title_action(key):
	if editing:
		if key in ["use","back","pause"]:finish_edit(key=="use")
		return
	info=""
	if key in ["back","pause"]:
		match screen:
			"settings","controls":go("home")
			"worlds":go("controls",layout)
			"new_world":go("worlds",catalog.worlds.size())
			"people":
				if travelers:go("people",travelers.pop_back())
				else:go("worlds",slot)
			"editor":go("people",catalog.people.size())
		return
	if screen=="editor":
		while look.size()<9:look.append(0)
		if key in ["up","down"]:
			var order=[0,1,2,3,4,5,6,10,11,7,8,9]
			selected=order[posmod(order.find(selected)+(-1 if key=="up" else 1),12)];sound(7);return
	if key in ["up","down"]:
		selected=posmod(selected+(-1 if key=="up" else 1),page_count());sound(7);return
	if key in ["next","prev","eat","home"] and screen=="editor":
		var around=[0,2,3,1]
		facing=around[posmod(around.find(facing)+(1 if key in ["next","home"] else -1),4)];return
	if key=="hit" and screen=="editor":
		for i in 9:look[i]=randi()%Avatar.OPTIONS[i].size()
		return
	if key not in ["left","right","use"]:return
	var d=-1 if key=="left" else 1
	var ok=key=="use"
	match screen:
		"home":
			if not ok:return
			match selected:
				0:go("controls",layout)
				1:go("settings")
				2:close_game()
		"settings":
			if selected==4:go("home",1)
			else:pause_idx=selected+1;pause_action("use")
		"controls":
			if not ok:return
			layout=selected
			if not test and not assign():info="Conecte os controles necessários para este modo.";return
			travelers=[];go("worlds",mini(slot,catalog.worlds.size()))
		"worlds":
			if not ok:return
			if selected==catalog.worlds.size():
				game_rng=randi_range(1000,999999);difficulty=0;new_label="Enseada "+str(selected+1);go("new_world")
			else:slot=selected;go("people")
		"new_world":
			match selected:
				0:
					if ok:typing=new_label;editing=true
				1:difficulty=posmod(difficulty+d,4)
				2:
					if ok:typing=str(game_rng);editing=true
					else:game_rng=posmod(game_rng+d,1000000)
				3:
					if not ok:return
					var id=create_world(new_label,difficulty,game_rng)
					if id>=0:slot=id;go("people")
		"people":
			if not ok:return
			if selected==catalog.people.size():
				job=1 if not travelers else 7
				look=Avatar.default_style(travelers.size());facing=0
				new_label="Viajante "+str(selected+1);go("editor")
			else:accept_person(selected)
		"editor":
			if selected<7 or selected>=10:
				var opt=selected if selected<7 else selected-3
				look[opt]=posmod(look[opt]+d,Avatar.OPTIONS[opt].size())
			elif selected==7:job=posmod(job+d,CLASSES.size())
			elif selected==8 and ok:typing=new_label;editing=true
			elif selected==9 and ok:accept_person(create_person(new_label,job,look))
func sections(tab):
	if tab in [5,7,8]:return [5,7,8]
	if tab in [0,3]:return [0,3]
	return [tab]
func pointer(m,click):
	if not panels or (scene!="title" and (scene!="play" or devices[0]!=-1 or party[0].menu!=1)):return
	if editing and not click:return
	if editing:finish_edit(true)
	for h in panels[0].hits:
		if not h[0].has_point(m):continue
		if scene=="title":
			if h[1]>=0:selected=h[1]
			if click:title_action(h[2])
		else:
			var p=party[0]
			if h[1]==-1:
				if click:p.menu=0
			elif h[1]==-2:
				if click:p.slot=h[2]
			elif h[1]==-3:
				if click:menu_input(p,h[2])
			elif h[1] in sections(p.tab):
				if h[2]<0:
					if click:p.tab=h[1];p.row=0
				elif h[1]==p.tab or p.tab in [5,7,8]:
					p.tab=h[1];p.row=h[2]
					if click and p.row<menu_list(p).size():menu_input(p,"use")
		return
func pause_action(key):
	if key in ["pause","back"]:
		if not disconnected or assign():scene="play";disconnected=false
	elif key in ["up","down"]:pause_idx=posmod(pause_idx+(-1 if key=="up" else 1),7)
	elif key in ["use","left","right"]:
		match pause_idx:
			0:pause_action("back")
			1:bright=.75 if bright>1.25 else bright+.25
			2:muted=not muted;AudioServer.set_bus_mute(0,muted)
			3:scale_px=3 if scale_px==2 else 2
			4:effects=not effects
			5:
				if key=="use" and save_game():note(party[0],"Mundo salvo");pause_action("back")
			6:
				if key=="use":to_title()
func backpack(p):
	var a=[""]
	for k in ["pick","sword","bow","staff"]:
		if owned(p,k):a.append(k)
	return a+p.inv.keys()
func menu_list(p):
	match p.menu:
		1:
			if p.tab==5:return backpack(p)
			if p.tab==6:return SKILLS
			if p.tab==8:return EQUIP
			return recipes(p,p.tab)
		4:
			var destinations=linked.map(func(i):return LAND[i])
			if town.s.own:destinations.push_front("Voltar à fazenda")
			return destinations
		5:return (p.inv if p.tab==0 else boxes.get(p.stash,{})).keys()
	return []
func menu_input(p,key):
	if p.menu==4 and key in ["back","map","pause","help","bag","menu","talents"]:
		if town.passage.erase(p.id):p.nt=0.
	if key in ["bag","menu","talents"]:
		var t=6 if key=="talents" else 5
		if p.menu==1 and t in sections(p.tab):p.menu=0
		else:p.menu=1;p.tab=t;p.row=0;p.nt=0;p.station=null
		return
	if key in ["back","map","pause","help"]:p.menu=0;return
	if p.menu==3:
		if key in ["prev","next","eat","home","left","right"]:
			p.page=posmod(p.get("page",0)+(-1 if key in ["prev","eat","left"] else 1),10)
			p.bookidx=0
		if key in ["up","down"] and p.get("page",0)>0:
			p.bookidx=posmod(p.bookidx+(1 if key=="down" else -1),roster(p.page-1).size())
		return
	if p.menu==1:
		if p.tab in STATIONS and not station_ok(p):p.menu=0;return
		if key in ["pageup","pagedown"] and p.tab in [5,7,8]:
			p.tab=5
			p.row=clampi(p.get("first_item",0)+(-10 if key=="pageup" else 30),0,backpack(p).size()-1)
			return
		if key in ["prev","next","eat","home"]:
			var tabs=sections(p.tab)
			if tabs.size()>1:p.tab=tabs[posmod(tabs.find(p.tab)+(-1 if key in ["prev","eat"] else 1),tabs.size())];p.row=0
			return
		if key in ["up","down","left","right"]:
			var n=menu_list(p).size()
			var cols={5:10,7:3,8:2,6:2,2:1,9:n}.get(p.tab,4)
			if n:
				var step={"up":-cols,"down":cols,"left":-1,"right":1}[key]
				if cols==n and key in ["up","down"]:p.row=posmod(p.row+(-1 if key=="up" else 1),n)
				elif key=="up" and p.row<cols:p.row=mini(n-1,p.row+cols*((n-1)/cols))
				elif key=="down" and p.row+cols>=n:p.row=mini(p.row+cols,n-1) if p.row/cols<(n-1)/cols else p.row%cols
				else:p.row=posmod(p.row+step,n)
				sound(7)
			return
	if p.menu==6:
		var opts=Fauna.EXTRA[p.row]
		if key in ["left","right","prev","next","eat","home"]:
			p.ch=posmod(p.get("ch",0)+(-1 if key in ["left","prev","eat"] else 1),opts.size()+1)
		if key=="use":
			if p.get("ch",0)==0:fulfill(p)
			else:challenge(p,opts[p.ch-1])
		return
	if p.menu==2:
		if key=="use":p.mark=tile(p.x) if p.mark==null else null
		if key in ["prev","next","eat","home"]:
			p.zoom=posmod(p.zoom+(-1 if key in ["prev","eat"] else 1),3);p.offset=Vector2i.ZERO
		if key in ["up","down","left","right"]:p.offset+=D[["right","down","left","up"].find(key)]*[20,160,640][p.zoom]
		p.offset=(p.offset+tile(p.x)).clampi(0,N-1)-tile(p.x)
		return
	if key in ["prev","next","left","right"] and p.menu==5:
		p.tab=posmod(p.tab+(-1 if key in ["prev","left"] else 1),2);p.row=0;return
	var a=menu_list(p)
	if not a:return
	p.row=clampi(p.row,0,a.size()-1)
	if key in ["up","down"]:p.row=posmod(p.row+(-1 if key=="up" else 1),a.size());sound(7)
	if key!="use":return
	var item=a[p.row]
	match p.menu:
		1:
			if p.tab==5:
				if item=="":p.bar[p.slot]="";p.menu=0
				elif item in ["food","meat","shroom","milk","salad","ration"]:eat(p,item)
				elif item in BUILD or item in HANDHELD:
					equip(p,item);p.menu=0
				elif item in EQUIP:toggle_piece(p,item)
				else:note(p,"Material de fabricação")
			elif p.tab==8:toggle_piece(p,item)
			elif p.tab==6:
				if level(p,p.row)/5>p.tal[p.row]:p.tal[p.row]+=1;sound(3)
				else:note(p,"Ganhe 1 ponto a cada 5 níveis")
			else:craft(p,item)
		4:
			if town.s.own and p.row==0:
				town.travel(p);return
			town.passage.erase(p.id)
			var region=linked[p.row-int(town.s.own)]
			p.x=pos(center(region)+Vector2i(1,2));p.ifr=3;p.menu=0;p.act={};p.swing=0;discover(p);sound(3)
		5:
			var box=boxes.get(p.stash,{})
			if not boxes.has(p.stash):p.menu=0;return
			if p.tab==0:
				if item=="boat" and cell(tile(p.x))=="sea":note(p,"Desembarque em terra firme");return
				add(p,item,-1);clean_bar(p);box[item]=box.get(item,0)+1
			else:
				add(p,item);box[item]-=1
				if box[item]==0:box.erase(item)
			sound(7)
func command(device,key):
	if scene=="title":title_action(key);return
	var i=devices.find(device)
	if i<0 and not (device==-1 and (scene=="pause" or key=="pause")):return
	if scene=="pause":pause_action(key);return
	if scene=="end":scene="play";return
	if i<0:scene="pause";pause_idx=0;return
	var p=party[i]
	if town.s.up:town.input(p,key);return
	if town.s.own and not p.menu and (key=="surface" or (device>=0 and key in ["prev","next"] and Input.is_joy_button_pressed(device,JOY_BUTTON_LEFT_SHOULDER) and Input.is_joy_button_pressed(device,JOY_BUTTON_RIGHT_SHOULDER))):
		town.travel(p);return
	if p.menu:menu_input(p,key);return
	if device>=0 and key in ["hit","use","back"]:pad_front(p,stick(device,0))
	match key:
		"pause":scene="pause";pause_idx=0
		"menu","bag","talents":p.menu=1;p.tab=6 if key=="talents" else 5;p.row=0;p.station=null;p.nt=0
		"map":p.menu=2;p.offset=Vector2i.ZERO
		"help":p.menu=3;p.page=0;p.bookidx=0
		"prev","next":p.slot=posmod(p.slot+(-1 if key=="prev" else 1),10)
		"use":interact(p)
		"eat":eat(p)
		"home":recall(p)
		"back":
			if p.dash<=0:
				p.ifr=.31;p.dash=1.23;p.sprint=p.face;sound(4);burst(p.x,"bceafa")
		"light":
			if quantity(p,"torch"):equip(p,"torch")
			else:note(p,"Faça 4 tochas com 1 madeira")
		"hit":
			if p.cd<=0 and not p.guard:action(p)
func click_menu(p,m):
	if p.menu==1:pointer(m,true);return
	var x=panels[0].size.x*.5-286
	if m.x<x or m.x>x+572 or m.y<37 or m.y>650:return
	if m.y<90 and m.x>x+407:menu_input(p,"back");return
	if p.menu==6 and m.y<164:
		menu_input(p,"left" if m.x<x+286 else "right");return
	if p.menu in [2,6]:menu_input(p,"use");return
	if p.menu==3:
		if m.y>=583 or p.get("page",0)==0:menu_input(p,"left" if m.x<x+286 else "right")
		elif m.y>=126 and m.y<566:
			var j=int((m.y-126)/40)
			if j<roster(p.page-1).size():p.bookidx=j
		return
	if m.y>=96 and m.y<=129 and p.menu==5:
		var n=2
		p.tab=clampi(int((m.x-x-21)*n/530),0,n-1);p.row=0
	elif m.y>=138 and m.y<538:
		var ar=menu_list(p)
		var j=clampi(p.row-5,0,maxi(0,ar.size()-10))+int((m.y-138)/40)
		if j<ar.size():p.row=j;menu_input(p,"use")
func _input(e):
	if e is InputEventMouseMotion:pointer(e.position,false);return
	if editing and e is InputEventKey and e.pressed:type_key(e);return
	if e is InputEventMouseButton and e.button_index==1 and not e.pressed:mouse_lock=false
	var dev=-1
	var key=""
	if e is InputEventJoypadButton and e.pressed:
		dev=e.device
		key={JOY_BUTTON_A:"use",JOY_BUTTON_B:"back",JOY_BUTTON_X:"hit",JOY_BUTTON_Y:"menu",JOY_BUTTON_START:"pause",JOY_BUTTON_BACK:"map",JOY_BUTTON_LEFT_SHOULDER:"prev",JOY_BUTTON_RIGHT_SHOULDER:"next",JOY_BUTTON_DPAD_UP:"up",JOY_BUTTON_DPAD_DOWN:"down",JOY_BUTTON_DPAD_LEFT:"left",JOY_BUTTON_DPAD_RIGHT:"right",JOY_BUTTON_RIGHT_STICK:"help",JOY_BUTTON_LEFT_STICK:"talents"}.get(e.button_index,"")
		if scene=="play" and dev in devices and party[devices.find(dev)].menu==0:
			key={"up":"eat","down":"home","left":"prev","right":"next"}.get(key,key)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_WINDOWED);return
		if e.keycode>=KEY_0 and e.keycode<=KEY_9 and scene=="play" and devices[0]==-1 and not party[0].menu:
			var num=posmod(e.keycode-KEY_1,10)
			if town.s.up:
				if num<town.TOOLS.size():town.select_tool(party[0],num)
			else:party[0].slot=num
			return
		key={KEY_V:"surface",KEY_E:"use",KEY_ENTER:"use",KEY_SPACE:"back",KEY_ESCAPE:"pause",KEY_Q:"eat",KEY_R:"home",KEY_I:"bag",KEY_TAB:"menu",KEY_C:"talents",KEY_X:"hit" if scene=="title" else "talk",KEY_M:"map",KEY_H:"help",KEY_F:"light",KEY_LEFT:"left",KEY_RIGHT:"right",KEY_UP:"up",KEY_DOWN:"down",KEY_A:"left",KEY_D:"right",KEY_W:"up",KEY_S:"down"}.get(e.keycode,"")
	elif e is InputEventMouseButton and e.pressed:
		if scene=="pause" and e.button_index==1:
			mouse_lock=true
			var m=e.position
			for panel in panels:
				var loc=m-panel.position
				if absf(loc.x-panel.size.x*.5)<195 and loc.y>=207 and loc.y<529:
					pause_idx=int((loc.y-207)/46);pause_action("use");return
			return
		if scene=="title":
			if e.button_index==1:mouse_lock=true;pointer(e.position,true);return
			key={2:"back",4:"up",5:"down"}.get(e.button_index,"")
		elif scene=="play" and devices[0]==-1:
			if town.s.up:
				var p=party[0]
				if not Rect2(Vector2.ZERO,panels[0].size).has_point(e.position):return
				if e.button_index==1:
					for h in panels[0].hits:
						if not h[0].has_point(e.position):continue
						if p.menu and h[2]=="use":p.cursor=h[1];command(-1,"use")
						elif not p.menu and h[2]=="tool":town.select_tool(p,h[1])
						elif not p.menu and h[2] in ["map","menu"]:command(-1,h[2])
						return
					if p.menu or p.fade>0. or p.dig>0.:return
					var delta=tile((e.position+panels[0].cam)/panels[0].z)-tile(p.street)
					if maxi(absi(delta.x),absi(delta.y))>1:
						note(p,"Escolha uma casa ao seu lado.",1.2);return
					if delta!=Vector2i.ZERO:p.dir=delta
				key={1:"use" if p.menu else "hit",2:"back" if p.menu else "use",4:"up" if p.menu else "prev",5:"down" if p.menu else "next"}.get(e.button_index,"")
			elif party[0].menu:
				if e.button_index==1:mouse_lock=true;click_menu(party[0],e.position);return
				key={2:"back",4:"up",5:"down"}.get(e.button_index,"")
				if party[0].menu==1 and party[0].tab==9 and e.button_index in [4,5]:key="left" if e.button_index==4 else "right"
			else:
				aim_player(party[0],-1,Vector2.ZERO)
				key={1:"hit",2:"use",4:"prev",5:"next"}.get(e.button_index,"")
	if key!="":command(dev,key)
func stick(dev,n):
	var v=Vector2(Input.get_joy_axis(dev,n),Input.get_joy_axis(dev,n+1))
	if v.length()<.24:return Vector2.ZERO
	return v.limit_length()
func aim_player(p,dev,v):
	var a=Vector2.ZERO
	if dev<0:
		p.pad=false
		a=(get_viewport().get_mouse_position()-panels[0].size*.5)/panels[0].zoom()
		if a.length()>1:p.aim=a.normalized()
		p.target=tile(p.x+a.limit_length(32))
		var first=tile(p.x+p.aim*15)
		if a.length()>19 and p.bar[p.slot] in ["pick",""] and cell(first) in ["stone","ore","tree","wall"]:p.target=first
	else:
		pad_front(p,v)

# A casa é calculada na grade, sem arredondar a posição em pixels do jogador.
func pad_front(p,v):
	p.pad=true
	var dir=p.get("front",Vector2i.DOWN)
	if v.length()>=.24:
		var idx=roundi(v.angle()/(PI/4.))
		if Vector2(dir).normalized().dot(v.normalized())<.905:
			dir=Vector2i(Vector2.from_angle(idx*PI/4.).round())
	p.front=dir
	p.aim=Vector2(dir).normalized()
	p.face=p.aim
	p.target=tile(p.x)+dir
	if p.act and not p.act.released:
		p.act.aim=p.aim;p.act.q=p.target
func _process(dt):

	clock+=dt
	if vol and not test:town.climate.mix_weather(self,dt)
	if scene=="play" and town.s.up:
		town.breeze.step(self,town.s)
		town.climate.step(self)
	elif not town.climate.trails.is_empty() or not town.climate.last.is_empty():town.climate.reset()
	for v in panels:v.refresh()
	if scene!="play" or test:return
	play_tick(dt)
func play_tick(dt):
	dt=minf(.05,dt)
	if not test or town.s.up:
		if not (alive==1 and party[0].menu and not (town.s.up and party[0].pageid=="site" and party[0].place in [3,4,5,7])):
			town.tick(dt)
			town.last_save+=dt
			if town.last_save>30:town.last_save=0;save_game()
		if town.s.up:
			for i in alive:
				if not test and devices[i]>=0 and devices[i] not in Input.get_connected_joypads():
					scene="pause";disconnected=true;pause_idx=0;return
				town.step(party[i],devices[i],dt)
			return
	for i in alive:
		var dev=devices[i]
		if not test and dev>=0 and dev not in Input.get_connected_joypads():
			scene="pause";disconnected=true;pause_idx=0;return
		var p=party[i]
		var v=Vector2.ZERO
		if p.menu==1 and p.tab in STATIONS and not station_ok(p):p.menu=0;note(p,"Estação fora de alcance")
		p.guard=not p.menu and not p.act and active(p,"shield") and (Input.is_key_pressed(KEY_SHIFT) if dev<0 else Input.get_joy_axis(dev,JOY_AXIS_TRIGGER_LEFT)>.4)
		if not p.menu:
			if dev<0:v=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
			else:v=stick(dev,0)
			aim_player(p,dev,v)
			if not p.guard and p.cd<=0 and ((dev<0 and not mouse_lock and Input.is_mouse_button_pressed(1)) or (dev>=0 and (Input.is_joy_button_pressed(dev,JOY_BUTTON_X) or Input.get_joy_axis(dev,JOY_AXIS_TRIGGER_RIGHT)>.45))):action(p)
		if alive!=1 or not p.menu:update_player(p,dt,v)
		if dev>=0 and not p.menu:pad_front(p,v)
	if alive==1 and party[0].menu:party[0].nt-=dt;return
	simulate(dt)
	if victory and not shown:shown=true;scene="end";save_game()
	if tick-save_time>29:save_game()
func frame(tag):
	for v in panels:v.refresh()
	await get_tree().process_frame
	await get_tree().process_frame
	if capture:
		var file_out=FileAccess.open("user://"+tag+".json",FileAccess.WRITE)
		var a=[]
		for v in panels:a.append(v.records)
		file_out.store_string(JSON.stringify(a))
		print(tag," ",a[0].size()," ",file_out.get_path_absolute())
func press(id,button):
	var e=InputEventJoypadButton.new();e.device=id;e.button_index=button;e.pressed=true;_input(e)
func check(condition,msg):
	if not condition:
		printerr("FAIL ",msg);get_tree().quit(1);assert(condition)
	else:print("OK ",msg)
func axis_input(id,axis,val):
	var e=InputEventJoypadMotion.new();e.device=id;e.axis=axis;e.axis_value=val
	Input.parse_input_event(e);Input.flush_buffered_events()
func make_item(p,key,tab=0):
	var old=p.x;var target=p.target
	if key in BASICS:tab=7
	if key.begins_with("bar"):tab=9
	if tab==7:p.menu=1;p.tab=7
	else:
		var pt=grid.find_key(STATIONS[tab])
		check(pt!=null,"estação presente para "+key)
		p.x=pos(pt+Vector2i.DOWN);p.target=pt;interact(p)
		check(p.menu==1 and station_ok(p) and p.tab==tab,"estação correta para "+key)
	for re in recipes(p,tab):
		if re[0]==key:craft(p,re);p.menu=0;p.x=old;p.target=target;return
	check(false,"receita ausente "+key)
func finish_action(p):
	p.cd=0;action(p);update_player(p,.22,Vector2.ZERO);update_player(p,.55,Vector2.ZERO)
func cleanup_test():
	if not test:return
	for path in DirAccess.get_files_at("user://"):
		if path.begins_with("CheckLume12_"):DirAccess.remove_absolute("user://"+path)
func qa_click(x,y):
	var ev=InputEventMouseButton.new();ev.position=Vector2(x,y);ev.button_index=1;ev.pressed=true;_input(ev)
	ev.pressed=false;_input(ev)
func tests():
	cleanup_test();catalog={"format":12,"people":[],"worlds":[]}
	if "--coast" in OS.get_cmdline_user_args():await coast_test();return
	devices=[-1];await frame("inicio12")
	qa_click(216,380);check(screen=="controls","clique em Jogar")
	title_action("use");title_action("use")
	check(screen=="new_world","mundo antes do perfil")
	game_rng=27473;new_label="Baía de Cristal";selected=3;await frame("mundo12");title_action("use")
	check(screen=="people" and catalog.worlds.size()==1,"criação do mundo")
	title_action("use");look=[0,1,1,1,0,1,3];job=3;new_label="Marina";selected=7
	avatar_checks()
	await frame("criar12")
	qa_click(475,186);check(look[0]==1,"alterar corpo pelo mouse");qa_click(475,186)
	var down=InputEventKey.new();down.keycode=KEY_BACKSPACE;down.pressed=true
	qa_click(201,565);_input(down);down.keycode=KEY_A;down.unicode=97;_input(down);title_action("use")
	check(new_label=="Marina" and not editing,"edição do nome com teclado")
	selected=9;title_action("use")
	check(scene=="play" and party.size()==1 and party[0].label=="Marina","viajante solo")
	var solo=party[0]
	check("bench" not in grid.values(),"sem bancada inicial")
	add(solo,"log",4);command(-1,"bag");command(-1,"home")
	check(solo.tab==7,"mochila para fabricação básica")
	await frame("basicos12");qa_click(252,250);check(quantity(solo,"bench")==1 and not quantity(solo,"log"),"bancada custa quatro madeiras")
	command(-1,"back");solo.target=HOME+Vector2i(-2,2);finish_action(solo)
	check(cell(solo.target)=="bench","instalar bancada")
	command(-1,"use");check(solo.tab==0 and station_ok(solo),"interagir com bancada")
	command(-1,"next");check(solo.tab==3 and station_ok(solo),"energia na segunda aba")
	command(-1,"next");check(solo.tab==0,"bancada com somente duas abas")
	add(solo,"log",24);add(solo,"rock",12);add(solo,"seed",3);add(solo,"food",4)
	await frame("bancada12")
	qa_click(733,167);check(solo.tab==3,"clique na aba Energia")
	await frame("energia12")
	qa_click(892,168);check(solo.menu==0,"fechar bancada pelo mouse")
	solo.tab=3;solo.menu=1;solo.station=null
	add(solo,"bar0",2);craft(solo,recipes(solo,3)[1]);check(not quantity(solo,"wire"),"sem fabricação remota")
	add(solo,"ore0",2)
	for tab in [1,2,9,4]:
		grid[solo.target]=STATIONS[tab];interact(solo)
		check(solo.tab==tab and station_ok(solo),"uso de "+STATIONS[tab])
		await frame(STATIONS[tab]+"12")
		if tab==9:
			qa_click(632,448);check(quantity(solo,"bar0")==3,"fundir por clique")
		if tab==2:
			qa_click(772,464);check(quantity(solo,"salad") in [1,2],"cozinhar por clique")
		command(-1,"next");check(solo.tab==tab,"sem troca remota "+str(tab))
		command(-1,"back")
	grid[solo.target]="bench"
	for k in ["lamp","shield","ring","pick","torch","bridge","sword","can","hoe","rod","bow","chest"]:
		if k in solo.gear:solo.gear[k]=1
		else:add(solo,k,4 if k in ["torch","bridge"] else 1)
		if not k in EQUIP:equip(solo,k)
	solo.gear.armor=1;solo.buff=45;solo.slow=3;solo.xp[4]=35;solo.recent=4
	solo.nt=0;solo.ifr=0;solo.slot=2;solo.target=HOME+Vector2i(0,3);discover(solo,true)
	await frame("hud12")
	command(-1,"menu");command(-1,"prev");solo.row=2
	menu_input(solo,"use");check(not active(solo,"lamp"),"desequipar lanterna")
	menu_input(solo,"use");check(active(solo,"lamp"),"equipar lanterna")
	solo.nt=0;command(-1,"prev");await frame("bolsa12")
	qa_click(857,262);check(not active(solo,"lamp"),"alternar acessório pelo mouse")
	qa_click(857,262);check(active(solo,"lamp"),"reativar pelo mouse")
	var snap=solo.inv.duplicate()
	for kind in BUILD+HANDHELD+EQUIP+["fish0","ore1","rock","ore2","bar4","bar3"]:add(solo,kind)
	solo.tab=5;solo.row=0;await frame("grande12");qa_click(909,621);await frame("itens12")
	check(solo.first_item>0 and solo.row>=30,"itens após a terceira linha")
	solo.inv=snap;solo.first_item=0
	var event=InputEventKey.new();event.keycode=KEY_C;event.pressed=true;_input(event)
	check(solo.tab==6 and solo.menu==1,"tecla C abre talentos")
	solo.row=4;command(-1,"use");await frame("talentos12");_input(event)
	check(solo.tal[4]==1 and not solo.menu,"investir ponto de talento")
	solo.x=pos(HOME+Vector2i(2,3));solo.quests=7
	to_title();read_catalog();go("worlds",1);title_action("use");game_rng=35130;selected=3;title_action("use")
	await frame("pessoas12")
	title_action("use")
	check(worldseed==35130 and party[0].look==solo.look and party[0].tal[4]==1 and active(party[0],"lamp") and quantity(party[0],"log")==24,"perfil persistente em outro mundo")
	check(party[0].x!=solo.x and party[0].quests==0 and "bench" not in grid.values(),"mapas e missões independentes")
	add(party[0],"log",5);to_title();read_catalog();go("worlds",0);await frame("mundos12")
	title_action("use");title_action("use")
	check(party[0].x==solo.x and party[0].quests==7 and quantity(party[0],"log")==29,"retorno ao mapa preserva visita e progresso global")
	var legacy={"party":party,"version":2}
	for k in WORLD_KEYS:legacy[k]=get(k)
	var src=base_path()+"legacy1.sav"
	var f=FileAccess.open(src,FileAccess.WRITE);f.store_var(legacy);f.close()
	to_title();import_legacy(base_path()+"legacy")
	check(catalog.worlds.size()==3 and FileAccess.file_exists(src),"migração mantém arquivo original")
	slot=2;travelers=[1];play();check(party[0].x==solo.x and party[0].quests==7,"leitura da migração")
	to_title();devices=[-1,5];slot=create_world("Enseada",0,27473);go("people",2)
	title_action("use");selected=9;title_action("use")
	selected=2;title_action("use");check(travelers==[2] and screen=="people","mesmo perfil não ocupa os dois controles")
	selected=3;title_action("use");selected=9;title_action("use")
	check(scene=="play" and alive==2,"dupla com dois perfis")
	party[1].quests=5;add(party[1],"log",12);save_game()
	devices=[-1];travelers=[2];play()
	check(alive==1 and party[0].quests==0,"retorno em solo ao mesmo mundo")
	devices=[-1,5];travelers=[2,3];play()
	check(party[1].quests==5 and quantity(party[1],"log")==12,"progresso de J2 após sessão solo")
	var extra=HOME+Vector2i(-1,3)
	grid[extra]="bench";party[0].target=extra;interact(party[0]);press(5,JOY_BUTTON_Y)
	await frame("dupla12")
	grid[extra]="";command(-1,"next")
	check(party[0].menu==0 and party[1].menu==1,"remover estação fecha só o painel vinculado")
	press(5,JOY_BUTTON_B)
	var starts=[{"lamp":1,"ration":3},{"ration":3},{"ration":3},{"pot":1,"shroom":8},{"hoe":1,"can":1},{"rod":1,"ration":3},{"ration":3},{"ration":3},{"scepter":1,"tome":1},{"bomb":10,"grenade":10},{}]
	for j in 11:
		var u=player(0,j)
		check(u.inv==starts[j] and u.gear.pick==(1 if j==1 else -1) and u.gear.sword==(1 if j==2 else -1) and u.gear.bow==(0 if j==6 else -1) and u.gear.staff==(0 if j==7 else -1),"kit "+CLASSES[j])
	devices=[-1,5]
	var a=party[0];var b=party[1]
	await frame("nova")
	check(seen.size()<300 and linked==[0] and known.is_empty() and not seen.has(bosses[0]),"névoa no início")
	command(-1,"menu");press(5,JOY_BUTTON_RIGHT_SHOULDER)
	check(a.menu==1 and b.menu==0 and b.slot==1 and a.slot==0,"barra e menus independentes")
	var last=b.x
	update_player(b,.05,Vector2.RIGHT)
	check(last!=b.x,"movimento independente")
	press(5,JOY_BUTTON_BACK);await frame("menus11")
	command(-1,"back");press(5,JOY_BUTTON_B)
	devices=[7,3]
	press(7,JOY_BUTTON_Y);press(3,JOY_BUTTON_LEFT_SHOULDER);press(5,JOY_BUTTON_Y)
	check(a.menu==1 and b.menu==0 and b.slot==0,"dois dispositivos isolados")
	press(7,JOY_BUTTON_B)
	var before=a.x
	last=b.x
	axis_input(3,JOY_AXIS_LEFT_X,.9);axis_input(7,JOY_AXIS_RIGHT_Y,-.9)
	play_tick(.04)
	check(a.x==before and b.x.x>last.x and a.aim==Vector2.DOWN and b.aim==Vector2.RIGHT,"analógico direito não rouba a mira de J1")
	axis_input(3,JOY_AXIS_LEFT_X,0);axis_input(7,JOY_AXIS_RIGHT_Y,0)
	devices=[-1,3]
	var ev=InputEventKey.new();ev.keycode=KEY_A;ev.pressed=true
	Input.parse_input_event(ev);Input.flush_buffered_events();last=b.x
	play_tick(.04)
	check(a.x.x<before.x and b.x==last,"teclado isolado")
	ev=ev.duplicate();ev.pressed=false;Input.parse_input_event(ev);Input.flush_buffered_events()
	for k in [5,6,7,8]:
		a.menu=1;a.tab=k;await frame("painel12"+str(k))
	a.menu=0
	press(3,JOY_BUTTON_LEFT_STICK);check(b.menu==1 and b.tab==6 and not a.menu,"L3 individual")
	press(3,JOY_BUTTON_B)
	for k in 9:check(zone(bosses[k])==k and abs(near(HOME,bosses[k])-RADII[k])<1,"distância "+str(k))
	var original=bosses.duplicate()
	var probe=HOME+Vector2i(678,-139)
	var t=cell(probe)
	for i in 115:cell(Vector2i(3201,i*32+3))
	check(patches.size()<=96 and t==cell(probe),"regeneração após descarte de chunks")
	for s in [0,13,43,901,7081,782937,999999,27473]:
		worldseed=s;generate()
		var valid=true
		for k in 9:
			if zone(bosses[k])!=k or zone(ruins[k])!=k or zone(center(k))!=k:valid=false
		check(valid,"posições garantidas na semente "+str(s))
	check(original==bosses,"semente determinística")
	a=player(0,10);party[0]=a
	a.target=HOME+Vector2i(-3,1);a.aim=Vector2.LEFT
	action(a);update_player(a,.09,Vector2.ZERO)
	check(not quantity(a,"log"),"sem coleta durante antecipação")
	update_player(a,.12,Vector2.ZERO)
	check(quantity(a,"log")==4,"madeira à mão no contato")
	update_player(a,.3,Vector2.ZERO)
	make_item(a,"pick");check(a.gear.pick==0 and a.bar[a.slot]=="pick","picareta fabricada")
	make_item(a,"torch");check(quantity(a,"torch")==4 and lit(a),"tochas fabricadas")
	var q=HOME+Vector2i(0,-6)
	a.x=pos(q+Vector2i.DOWN);a.target=q;a.aim=Vector2.UP;equip(a,"pick")
	for j in 3:finish_action(a)
	check(quantity(a,"ore0")==2 and cell(q)=="","mineração com picareta básica")
	for x in [-2,2]:
		a.x=pos(q+Vector2i(x,1));a.target=q+Vector2i(x,1)
		a.x=pos(a.target+Vector2i.DOWN)
		for j in 3:finish_action(a)
	check(quantity(a,"rock")>=6,"recursos para fornalha")
	add(a,"log",4);make_item(a,"bench");a.target=HOME+Vector2i(1,-2);a.x=pos(HOME+Vector2i(1,-1));finish_action(a)
	check(cell(a.target)=="bench","primeira bancada instalada")
	make_item(a,"oven");a.target=HOME+Vector2i(2,-2);finish_action(a)
	make_item(a,"bar0",1)
	check(quantity(a,"bar0")==1,"fundição construída e utilizada")
	recall(a)
	for d in [Vector2i(-3,0),Vector2i(-2,0)]:grid[HOME+d]="tree";a.target=HOME+d;a.x=pos(a.target+Vector2i.DOWN);finish_action(a)
	make_item(a,"bench");a.target=HOME+Vector2i(-2,1);a.x=pos(HOME+Vector2i(-2,2));finish_action(a)
	make_item(a,"chest");a.target=HOME+Vector2i(-3,2);finish_action(a);interact(a)
	check(a.menu==5,"baú construído")
	var key=a.inv.keys()[0];menu_input(a,"use");check(boxes[a.stash].has(key),"depósito")
	menu_input(a,"right");menu_input(a,"use");a.menu=0
	add(a,"log",25);add(a,"rock",10);add(a,"seed",4)
	var soil=HOME+Vector2i(-1,3)
	make_item(a,"hoe");a.target=soil;finish_action(a);equip(a,"seed");finish_action(a)
	make_item(a,"can");finish_action(a)
	for j in 30:electrics()
	check(cell(soil)=="crop" and a.water==9,"enxada, plantio e irrigação");interact(a)
	make_item(a,"rod");a.x=pos(HOME+Vector2i(-5,1));a.target=HOME+Vector2i(-6,1);interact(a);a.fish=-.5;interact(a)
	check(quantity(a,"fish0")>0,"pesca")
	var h=a.stash
	for j in 3:
		var obj=["generator","wire","drill"][j];var pt=h+Vector2i(j-1,1)
		grid[pt]="";a.x=pos(pt+Vector2i.UP);add(a,obj);build(a,pt,obj)
	tick=12;electrics()
	check(boxes[h].get("ore0",0)==1,"rede e depósito automático")
	tick=int(elapsed)
	for j in 4:
		a.target=ruins[0]+D[(j+3)%4]*2;a.x=pos(ruins[0]+D[(j+3)%4]);interact(a)
	check(solved.get(0,0)==4,"runas")
	var darkspot=HOME+Vector2i(-80,0)
	clear_area(darkspot,11)
	a.x=pos(darkspot);equip(a,"pick");discover(a,true)
	check(mist[0].size()<40 and not seen.has(darkspot+Vector2i(7,0)),"alcance sem tocha")
	equip(a,"torch");discover(a)
	check(mist[0].size()>200 and seen.has(darkspot+Vector2i(7,0)),"alcance da tocha empunhada")
	grid[darkspot+Vector2i(2,0)]="stone";discover(a,true)
	check(not mist[0].has(darkspot+Vector2i(3,0)),"oclusão da parede")
	a.target=darkspot+Vector2i(0,1);finish_action(a);equip(a,"pick");discover(a)
	check(mist[0].size()>140,"tocha colocada permanece acesa")
	a.x=pos(center(1)+Vector2i.DOWN);discover(a)
	check(linked==[0,1],"descoberta presencial do portal")
	a.menu=4;a.row=0;menu_input(a,"use");check(near(tile(a.x),HOME)<4,"teleporte")
	save_game();var old=a.x;recall(a);read_catalog();play()
	check(party[0].x==old and linked==[0,1] and cell(q)=="" and seen.has(darkspot),"persistência de alterações, mapa e portais")
	a=party[0];b=party[1]
	a.menu=2;a.zoom=0;menu_input(a,"right");menu_input(a,"use")
	check(a.offset.x==20 and a.mark==tile(a.x),"pan e marcador local")
	menu_input(a,"next");await frame("regional")
	menu_input(a,"next");await frame("mundial")
	check(a.zoom==2 and b.zoom==0,"zoom independente")
	a.menu=0
	await fauna_tests()
	for k in 9:
		var e=spawn(bosses[k],k,true)
		e.aimpoint=e.x+Vector2(39,0)
		var phases=0
		for j in range(1,7):
			e.step=j;e.rush=Vector2.ZERO;shots=[];dangers=[];beams=[];pools=[];e.erase("flight");e.hp=e.max*(.9 if j<=3 else .35)
			enemy_attack(e)
			if shots or dangers or e.rush!=Vector2.ZERO or beams or pools or e.has("flight"):phases+=1
		enemies.erase(e)
		check(phases==6,"variações em duas fases • "+NAMES[k])
	shots=[];dangers=[];shimmer=[];fx=[];beams=[];pools=[]
	for child in enemies.duplicate():
		if child.get("child",false):enemies.erase(child)
	a=party[0];b=party[1]
	for k in 9:
		a.x=pos(bosses[k]+Vector2i(-2,5));b.x=a.x+Vector2(59,9);a.nt=0;b.nt=0
		a.ifr=60;b.ifr=60;discover(a,true);discover(b,true)
		for e in enemies.duplicate():
			if e.boss and e.k==k:
				for i in 320:
					simulate(.025)
					if i==76:await frame("chefe"+str(k))
				check(e.step>=2,"ciclos de ataque "+NAMES[k])
				if live_keys(e):
					for child in enemies.duplicate():
						if child.get("role","")=="lock":hit(a,child,2000,2)
				a.gear.sword=k;equip(a,"sword");a.x=e.x+Vector2(0,24);a.aim=Vector2.UP
				for strike in 130:
					if e.hp<=0:break
					finish_action(a)
		check(progress==k+1,"selo "+str(k+1))
		simulate(.02)
		if k==3:
			recall(a);b.x=pos(center(3)+Vector2i(1,2));discover(b,true)
			await frame("distantes")
			check(panels[0].cam!=panels[1].cam,"câmeras separadas")
	recall(a);a.target=HOME;interact(a);check(victory,"final")
	scene="end";await frame("end11")
	scene="play";devices=[-1];alive=1;make_views();await frame("solo11")
	scene="pause";await frame("pause11")
	scene="title";devices=[-1];slot=create_world("Costa",0,27473);travelers=[create_person("Marina",1,Avatar.default_style(0))]
	play()
	await sea_checks()
	cleanup_test()
	print("TEST COMPLETE")
	get_tree().quit()
func sea_checks():
	var a=party[0]
	a.x=pos(HOME+Vector2i(4,3));a.ifr=0;a.nt=0
	var lake=HOME+Vector2i(6,3)
	add(a,"rod");add(a,"lamp");add(a,"torch",5);add(a,"bridge",5);add(a,"boat");add(a,"can")
	equip(a,"pick");a.aim=Vector2.RIGHT;a.target=lake
	clock=1.;discover(a,true)
	await frame("leste13")
	var ocean=panels[0].ocean
	check(lake in ocean.water and ocean.shores.has(lake),"enseada visível na costa")
	check(ocean.shores[lake]==64,"máscara costeira de oito vizinhos")
	check(ocean.water.keys().all(func(q):return seen.has(q)),"água respeita a névoa")
	var borders=ocean.shores.duplicate()
	equip(a,"rod");interact(a)
	check(a.line==lake and surf.size()==1,"impacto da boia")
	a.fish=.03;update_player(a,.05,Vector2.ZERO)
	check(surf.size()==2,"ondulação na fisgada")
	await frame("boia13")
	interact(a);check(quantity(a,"fish0")>0 and surf.size()==3,"captura com respingos")
	simulate(1.)
	check(surf.is_empty(),"expiração dos efeitos")
	water(a,lake);check(surf.size()==1 and a.water==10,"ondas do regador")
	build(a,lake,"bridge");await frame("ponte13")
	check(lake not in ocean.water and cell(lake)=="bridge","ponte oculta o fundo")
	mine(a,lake);await frame("aberta13")
	check(lake in ocean.water and ocean.shores[lake]==borders[lake],"restauração da margem")
	a.x=pos(HOME+Vector2i(-5,2));a.target=HOME+Vector2i(-7,2);a.aim=Vector2.LEFT
	equip(a,"torch");a.nt=0;discover(a,true);clock=2.
	await frame("oeste13")
	a.x=pos(HOME+Vector2i(-7,2));equip(a,"rod")
	for j in 6:update_player(a,.04,Vector2.LEFT)
	check(surf.size()>1,"esteira de barco")
	await frame("barco13")
	for i in 45:splash(a.x,12)
	check(surf.size()==32,"limite de partículas na água")
	configure()
	check(surf.is_empty(),"ondas reiniciam ao mudar de mundo")
	save_game()
	devices=[-1,8];travelers.append(create_person("Dália",5,Avatar.default_style(1)))
	play();a=party[0]
	var b=party[1]
	b.x=pos(HOME+Vector2i(4,2));b.target=lake;b.aim=Vector2.RIGHT
	interact(b);discover(b,true)
	a.x=pos(HOME+Vector2i(-8,3));a.line=null;discover(a,true)
	await frame("duo13")
	check(b.line==lake and a.line==null,"pesca independente da segunda câmera")
	check(panels[0].ocean!=panels[1].ocean and panels[0].ocean.active!=panels[1].ocean.active,"luz e máscaras por câmera")
	check(gate_probe(),"sombreamento das nove regiões")
func gate_probe():
	for i in 9:
		if panels[0].ocean.DEEP[i].length()!=6 or panels[1].ocean.LIT[i].length()!=6:return false
	return true
func coast_test():
	devices=[-1]
	slot=create_world("Enseada",0,27473)
	travelers=[create_person("Marina",1,Avatar.default_style(0))]
	play()
	await sea_checks()
	cleanup_test()
	get_tree().quit()
func avatar_checks():
	var model=Avatar.new()
	for width in 2:
		for style in Avatar.OPTIONS[2].size():
			var a=[width,(style+width)%5,style,style%7,style%5,(style+width)%8,style%6,style%5,style%4]
			var fits=true
			for d in 4:
				for step in 8:
					var suit=step%2==1
					var parts=model.layers(a,d,step,suit)
					for side in [-1,1]:
						var joint=Avatar.shoulder(a,d,side)+Vector2(Avatar.CX,Avatar.ANCHOR)
						fits=fits and parts.cloth.any(func(r):return r[1]==joint.y and r[0]<=joint.x and joint.x<r[0]+r[2])
					if not parts.cuffs or not parts.head or not parts.feet:fits=false
				var sprite=model.parts(a,d,0,true)
				fits=fits and sprite.all(func(r):return r[0]>=0 and r[0]+r[2]<=Avatar.W and r[1]>=0 and r[1]<Avatar.H)
				if d!=3:fits=fits and model.parts(a,d,8,true)!=sprite
			check(fits,"ombros, expressão e limites • "+Avatar.OPTIONS[0][width]+" • "+Avatar.OPTIONS[2][style])
	var sample=Avatar.default_style(0)
	var hair_layer=model.layers(sample,0,0).head
	check(hair_layer.all(func(r):return r[1]>0),"sem segunda borda sobre a risca do cabelo")
	check(hair_layer.any(func(r):return r[1]==11 and r[3]==Avatar.INK),"olhos mantêm contraste")
	check(hair_layer.any(func(r):return r[1]==1 and r[3]!=Avatar.INK),"contorno pigmentado no cabelo")
	check(model.layers(sample,0,0).feet.any(func(r):return r[3].a<1.),"borda leve nas botas")
	for i in 9:
		var ref=model.parts(sample,0,0,true)
		var alt=sample.duplicate();alt[i]=(alt[i]+1)%Avatar.OPTIONS[i].size()
		check(ref!=model.parts(alt,0,0,true),"edição da aparência • "+Avatar.LABELS[i])
	var rotation=[]
	for i in 4:
		rotation.append(facing)
		title_action("next")
	check(rotation==[0,2,3,1] and facing==0,"giro completo do personagem")

func fauna_tests():
	pad_checks()
	for k in 9:
		command(-1,"help")
		var user=party[0]
		user.menu=3;user.page=k;user.bookidx=0
		menu_input(user,"next");menu_input(user,"up")
		check(user.page==k+1 and user.bookidx==roster(k).size()-1,"bestiário de "+LAND[k])
		user.menu=0
	var prev=[party,enemies,shots,fx,pops,shimmer,dangers,pools,beams,links_fx,progress,solved,known,grid,seen,linked]
	party=party.duplicate(true);solved={};known={};grid=grid.duplicate();seen={};linked=[0]
	for a in party:a.ifr=500.
	for i in Fauna.TITLES.size():
		var k=Fauna.AREA[i];progress=k+int(i>=60)
		var q=bosses[k]
		clear_area(q,10)
		party[0].x=pos(q)+Vector2(46,0);party[1].x=pos(q)+Vector2(-57,14)
		enemies=[];shots=[];fx=[];pops=[];shimmer=[];dangers=[];beams=[];pools=[];links_fx=[]
		var e=spawn(q,k,i>=51,0,i)
		e.hp*=.91
		for j in (485 if i>=73 else 150):
			if j==206 and i>=73:e.hp=e.max*.42
			ai(.045);update_shots(.045)
			if e.hp<=0:break
		check(e.step>0 and species(e)==i and e.x.is_finite(),"comportamento • "+foe_name(e))
		if i>=73:
			check(e.step>=7 and i in Fauna.EXTRA[k],"duas fases • "+foe_name(e))
			if i==74:
				check(e.chain.size()==9 and e.has("brood"),"nove segmentos e duas crias")
				e.height=0.
				var prev_hp=e.hp
				shots=[]
				enemies=[e]
				projectile(e.chain[4],Vector2.RIGHT,0,20,2)
				update_shots(.02)
				check(prev_hp-e.hp>=30 and shots.is_empty(),"disparo na pérola e consumo do projétil")
				var u=party[0]
				u.x=pos(tile(e.chain[4])+Vector2i.LEFT)
				pad_front(u,Vector2.RIGHT)
				check(pearl_strike(u,e,u.aim,6),"golpe na pérola com analógico esquerdo")
			if i==76:
				var before=e.hp
				hit(party[0],e,9000,2)
				check(live_keys(e) and before==e.hp,"lacres em órbita")
		if i>=60:
			for a in enemies.duplicate():
				if a.get("role","")=="lock":hit(party[0],a,9000,2)
			hit(party[0],e,50000,2)
			check(progress==k+1 and solved.has(-i),"eco sem selo • "+foe_name(e))
	check(challenges_done()==19,"todos os ecos")
	progress=9;enemies=[];pools=[];beams=[];links_fx=[]
	var levi=spawn(bosses[4],4,true,0,70)
	levi.hp=levi.max*.6;levi.step=1;levi.aimpoint=levi.x+Vector2(34,0)
	enemy_attack(levi);flight_tick(levi,.60)
	check(enemies.size()==4 and levi.has("split"),"Espinha de Marfim chama três crias")
	enemy_attack(levi);flight_tick(levi,.60)
	check(enemies.size()==4,"a divisão só acontece uma vez")
	var hero=party[0];hero.x=levi.home;hero.ifr=0;hero.hp=100;hero.guard=false
	beams=[];beam(hero.x-Vector2(48,0),hero.x+Vector2(48,0),4)
	fx_tick(.3);check(hero.hp==100,"aviso de raio não causa dano")
	fx_tick(.44);check(hero.hp<100,"feixe ativo acerta o alvo")
	hero.ifr=0;var hp=hero.hp;hero.x.y+=25
	fx_tick(.05);check(hero.hp==hp,"é possível sair do feixe")
	var shielded=spawn(bosses[8],8,true)
	hit(hero,shielded,200,2)
	check(live_keys(shielded) and shielded.hp==shielded.max,"lacres bloqueiam o ataque inicial")
	for lock in enemies.duplicate():
		if lock.get("role","")=="lock":hit(hero,lock,3000,2)
	hit(hero,shielded,100,2)
	check(shielded.hp<shielded.max,"quebrar lacres expõe o guardião")
	var a=party[0]
	solved={};progress=0;enemies=[];a.row=0;a.station=HOME+Vector2i(0,-4);a.x=pos(a.station+Vector2i.DOWN)
	a.menu=6;a.ch=0;menu_input(a,"next");menu_input(a,"use")
	check(enemies.is_empty() and a.ch==1,"eco bloqueado")
	progress=1;menu_input(a,"use")
	check(enemies.filter(func(z):return z.boss).size()==1 and species(enemies[0])==60 and a.menu==0,"invocar pelo pergaminho")
	var b=party[1];b.menu=6;b.station=a.station;b.x=pos(a.station+Vector2i.DOWN);b.row=0;b.ch=1
	menu_input(b,"use")
	check(enemies.filter(func(z):return z.boss).size()==1 and a.x.distance_to(b.x)<40,"dupla na mesma arena sem duplicação")
	party=prev[0];enemies=prev[1];shots=prev[2];fx=prev[3];pops=prev[4];shimmer=prev[5];dangers=prev[6];pools=prev[7];beams=prev[8];links_fx=prev[9]
	progress=prev[10];solved=prev[11];known=prev[12];grid=prev[13];seen=prev[14];linked=prev[15]

func pad_checks():
	var a=player(0,1)
	var b=player(1,1)
	var old_grid=grid;var old_enemies=enemies;var old_boxes=boxes
	grid=grid.duplicate();enemies=[];boxes={}
	var q=HOME+Vector2i(26,7);clear_area(q,7)
	pad_front(b,Vector2.LEFT)
	for i in 8:
		var d=Vector2.from_angle(i*PI/4.)
		var cell_dir=Vector2i(d.round())
		var ok=true
		for dx in [-7.,0.,7.]:
			for dy in [-7.,0.,7.]:
				a.x=pos(q)+Vector2(dx,dy);pad_front(a,d)
				pad_front(a,Vector2.ZERO)
				ok=ok and a.target==q+cell_dir and a.aim.dot(d)>.999 and b.front==Vector2i.LEFT
		check(ok,"controle • uma casa adiante "+str(cell_dir))
	a.x=pos(q);pad_front(a,Vector2.RIGHT)
	grid[q+Vector2i.LEFT]="bench";interact(a)
	check(a.menu==0,"não interage com bancada atrás")
	grid[q+Vector2i.RIGHT]="bench";interact(a)
	check(a.menu==1 and a.station==q+Vector2i.RIGHT,"bancada à frente")
	a.menu=0;grid[q+Vector2i.RIGHT]="";grid[q+Vector2i.LEFT]=""
	var f=spawn(q+Vector2i.RIGHT,0)
	var rear=spawn(q+Vector2i.LEFT,0)
	a.gear.sword=1;equip(a,"sword");action(a);animate(a,.4)
	check(f.hp<f.max and rear.hp==rear.max,"golpe para frente")
	a.act={};a.cd=0;equip(a,"pick");grid[q+Vector2i.UP]="tree"
	pad_front(a,Vector2.UP);action(a);animate(a,.5)
	check(quantity(a,"log")==4,"colheita sem mira manual")
	pad_front(a,Vector2.DOWN);a.cd=0;add(a,"torch");equip(a,"torch")
	action(a);a.x+=Vector2(0,16);pad_front(a,Vector2.ZERO);animate(a,.5)
	check(cell(q+Vector2i.DOWN*2)=="torch","construção acompanha a mudança de casa")
	a.x=pos(q);a.cd=0;add(a,"rod");equip(a,"rod")
	grid[q+Vector2i.DOWN]="sea";pad_front(a,Vector2.ZERO);interact(a)
	check(a.line==q+Vector2i.DOWN,"pesca no primeiro tile")
	a.line=null;pad_front(a,Vector2(.08,.1))
	check(a.front==Vector2i.DOWN,"zona morta preserva direção")
	grid=old_grid;enemies=old_enemies;boxes=old_boxes

func test_outside_light(s):
	var previous=s.time;var rain=s.rain;var detail=effects;var zoom=scale_px
	var left=panels[0].sky_light;var right=panels[1].sky_light
	var moon=View.Daylight.sky(1.,0.,false,1.)
	check(moon.b>moon.r*3. and moon.g<.3,"céu noturno azul e escuro")
	check(View.Daylight.sky(0.,0.,false,1.)==Color.WHITE,"cores de dia sem filtro noturno")
	check(View.Daylight.sky(1.,0.,false,1.5).g>moon.g,"opção de brilho afeta a noite")
	check(View.dusk(1030)<View.dusk(1080) and View.dusk(1080)<View.dusk(1150),"crepúsculo gradual")
	check(View.dusk(360)>View.dusk(405) and View.dusk(405)>View.dusk(465),"amanhecer gradual")
	s.time=720.;s.rain=false;effects=true
	await frame("dupla_dia")
	check(left.veil.visible and left.cloud_power==1. and left.beam_strength()>.01,"feixes de sol entre sombras de nuvens")
	var brightest=0.;var darkest=1.
	for y in left.field.get_height():
		for x in left.field.get_width():
			var color=left.field.get_pixel(x,y)
			brightest=maxf(brightest,color.r);darkest=minf(darkest,color.r)
	check(brightest>.98 and darkest<.85 and darkest>.58,"sol direto e sombra parcial ao meio-dia")
	var world_anchor=(left.camera-left.grid_shift)/left.zoom
	check(world_anchor.posmod(10.)==Vector2.ZERO,"malha diurna ancorada no mapa")
	var sample=Vector2(572,398)
	check(left.cloud_cover(sample)==right.cloud_cover(sample),"nuvens coincidem na mesma posição mundial")
	var before=left.wind;var start_time=clock
	clock+=10.
	await frame("dupla_vento")
	check(left.wind.x>before.x+60. and left.wind==right.wind,"vento move o céu das duas câmeras em conjunto")
	scale_px=3;await frame("dupla_sol_zoom")
	check(left.spacing==30 and right.spacing==30 and left.veil.size.x+left.veil.position.x>=left.span.x,"sombra diurna cobre as duas câmeras com zoom")
	scale_px=zoom
	s.rain=true;await frame("dupla_dia_chuva")
	check(panels[0].weather_kind==panels[1].weather_kind and panels[1].weather_kind>=View.Climate.DRIZZLE,"mesmo clima nas duas câmeras")
	check(left.cloud_power==0. and left.beam_strength()<.06,"chuva evita sombra dupla sob céu fechado")
	s.rain=false;effects=false;await frame("dupla_dia_simples")
	check(not left.veil.visible and not right.veil.visible and left.cloud_power==0.,"dia sem sombras móveis com efeitos desativados")
	effects=true;clock=start_time
	s.time=1245.;await frame("dupla_noite")
	check(left.cloud_power==0. and right.cloud_power==0.,"nuvens diurnas ausentes à noite")
	check(left.field!=right.field and left.texture!=right.texture,"mapas de luz separados nas duas câmeras")
	check(left.veil.visible and right.veil.visible and right.beam_strength()>.01,"luar na fazenda e noite na vila")
	check(left.last_draw_count>0 and right.last_draw_count>0,"camada aditiva em ambas as câmeras")
	check(left.field.get_pixel(32,37).r>left.field.get_pixel(0,0).r,"entorno do jogador permanece visível")
	s.rain=true;await frame("dupla_chuva")
	check(left.beam_strength()<.06 and right.beam_strength()<.06,"nuvens atenuam os feixes")
	s.rain=false;scale_px=3;effects=false
	await frame("dupla_semfeixes")
	check(left.beam_strength()==0. and right.beam_strength()==0. and left.veil.visible,"iluminação básica sem feixes")
	check(left.spacing==15 and right.spacing==15,"grade noturna acompanha o zoom")
	effects=detail;scale_px=zoom;s.time=previous;s.rain=rain

func breeze_checks(t,s,p,b):
	var B=View.Breeze
	var src=B.POSES.get_image()
	var original=View.GROVE.get_image()
	# O importador estende a cor para pixels invisíveis junto às bordas.
	# Comparar a imagem visível sobre transparência, incluindo seu alfa.
	for image in [src,original]:
		for y in image.get_height():
			for x in image.get_width():
				if image.get_pixel(x,y).a==0.:image.set_pixel(x,y,Color.TRANSPARENT)
	check(src.get_size()==Vector2i(720,1792) and B.ART.get_size()==Vector2(384,504),"atlas do vento e fauna ambiente")
	check(src.get_region(Rect2i(0,768,720,256)).get_data()==original.get_data(),"pose central preserva a arte aprovada")
	var roots=true
	for m in 4:
		var anchor=original.get_region(Rect2i(0,m*64+52,144,12)).get_data()
		for k in 7:
			if src.get_region(Rect2i(0,k*256+m*64+52,144,12)).get_data()!=anchor:roots=false
	check(roots,"raízes imóveis nas 28 combinações")
	for m in 2:
		var clean=true
		for y in B.FIELD[m].size():
			for x in B.FIELD[m][y]:
				if t.Land.GRID[m][y][x]!=".":clean=false
		check(clean,"flores em terreno livre no mapa "+str(m))
	var pos1=p.street;var pos2=b.street;var hour=s.time;var rain=s.rain
	var start=clock;var state=rng.state
	s.rain=false;s.time=670.
	b.street=pos(B.PERCH[1][0]);p.street=b.street
	var grass=b.street+Vector2(1,0)
	check(B.swish(grass,1,party,0)==3 and B.swish(grass-Vector2(2,0),1,party,0)==-3,"folhas se afastam para ambos os lados")
	check(B.swish(grass,1,[p],0)==0,"passos em mapas diferentes não dobram a grama")
	t.breeze.step(self,s)
	check(t.breeze.flights.has(16),"segundo jogador espanta o sabiá")
	p.street=pos1;b.street=pos2
	clock+=11.;t.breeze.step(self,s)
	check(not t.breeze.flights.has(16),"ave pousa depois da passagem")
	s.rain=true;t.breeze.step(self,s)
	check(not B.daylight(s) and t.breeze.flights.is_empty(),"chuva recolhe aves e polinizadores")
	s.rain=false;s.time=1200.
	check(not B.daylight(s),"fauna diurna em repouso à noite")
	check(rng.state==state,"vento não consome sorteios do mundo")
	clock=start;s.rain=rain;s.time=hour

func weather_checks(t,s,p,b):
	var C=View.Climate
	var state=rng.state
	var channels=t.climate.sounds
	check(channels.size()==3 and channels[0].stream.loop and channels[1].stream.loop and not channels[2].stream.loop,"dois ambientes e um trovão compartilhados")
	check(C.levels(C.SNOW)[0]==-60. and C.levels(C.STORM)[0]>C.levels(C.DRIZZLE)[0],"neve sem som de chuva e volume por intensidade")
	var seen={}
	var stable=true
	var winter=true
	for date in range(1,1121):
		var k=C.forecast(worldseed,date)
		seen[k]=true
		stable=stable and k==C.forecast(worldseed,date)
		if k>=C.DRIZZLE:winter=winter and (k==C.SNOW)==(C.season(date)==3)
	check(stable and seen.size()==6 and rng.state==state,"seis estados do tempo sem interferência nos sorteios")
	check(not C.wet_on(worldseed,1) and winter,"chegada seca e precipitação de inverno em forma de neve")
	check(C.fog_strength(C.FOG,395.)>C.fog_strength(C.FOG,450.) and C.fog_strength(C.FOG,505.)==0.,"neblina se dissipa pela manhã")
	check(C.flash(2.46)==1. and C.flash(3.5)==0.,"duração do clarão")
	check(t.bulletin().contains(C.report(worldseed,s.day+1)),"Gazeta antecipa o clima de amanhã")
	var date0=s.day;var wet=s.rain;var start=clock;var detail=effects
	var zone=p.zoneid;var zone2=b.zoneid;var loc=p.street;var loc2=b.street
	var weather=t.climate
	s.day=90;s.rain=true;effects=true
	p.zoneid=1;b.zoneid=1;p.street=pos(Vector2i(30,30));b.street=pos(Vector2i(32,30))
	weather.reset();weather.step(self)
	p.street.x+=16;b.street.x+=16;weather.step(self)
	check(weather.trails.size()==2 and weather.trails[0][4],"duas trilhas simultâneas na neve")
	clock+=7.;weather.step(self)
	check(weather.trails.is_empty(),"pegadas somem sem alterar o solo")
	s.day=32;weather.step(self);p.street.x-=16;weather.step(self)
	check(weather.trails.size()==1 and not weather.trails[0][4],"passos na chuva geram respingos")
	effects=false;weather.step(self)
	check(weather.trails.is_empty(),"efeitos desligados limpam as trilhas")
	var seed0=s.seed[0]
	var field=Vector2i(30,30)
	s.tilled[field]=true
	s.day=90
	check(t.plot(field,t.Kit.FIRST) and s.soil[field][2],"plantio sob neve já nasce regado")
	s.seed[0]=seed0;s.soil.erase(field);s.tilled.erase(field)
	p.zoneid=zone;b.zoneid=zone2;p.street=loc;b.street=loc2
	clock=start;s.day=date0;s.rain=wet;effects=detail;weather.reset()

func motion_checks(t,s,p,b):
	var M=t.Motion
	var up=M.sample(t.Kit.HOE,Vector2i.UP,M.CONTACT[t.Kit.HOE])
	check((up.hand+up.axis*14).distance_to(Vector2(0,-16))<7.,"lâmina de costas alcança a parcela marcada")
	var c=Vector2i(31,29)
	var a=p.duplicate(true);var other=b.duplicate(true)
	var before_seed=s.seed.duplicate()
	var saved_effects=effects
	var saved_day=s.day
	var save_bag=s.bag[0];var collected=s.harvest
	var facts=s.facts.duplicate(true)
	var ok=true
	for j in 8:
		var face=Vector2i(Vector2.from_angle(j*PI*.25).round())
		for tool in 8:
			for moment in [0.,.28,M.CONTACT[tool],.77,1.]:
				var pose=M.sample(tool,face,moment)
				ok=ok and pose.angle in range(48) and pose.axis.is_normalized() and pose.hand.is_finite()
	check(ok and M.ART.get_size()==Vector2(2304,672),"oito direções e 48 orientações para os 14 desenhos do cinto")
	for tool in 8:
		var left=M.sample(tool,Vector2i.LEFT,M.CONTACT[tool])
		var right=M.sample(tool,Vector2i.RIGHT,M.CONTACT[tool])
		check(left.hand==right.hand*Vector2(-1,1) and left.axis==right.axis*Vector2(-1,1),"punho espelhado • "+t.tool_name(tool))
	for actor in [a,other]:
		actor.zoneid=1;actor.menu=0;actor.fade=0.;actor.dig=0.
		actor.dir=Vector2i.RIGHT if actor.id==0 else Vector2i.LEFT
		actor.street=pos(c-actor.dir);actor.tool=t.Kit.HOE
	t.work(a);t.advance_work(a,.18)
	check(a.dig>0. and not s.tilled.has(c),"preparação ainda não modifica o solo")
	a.tool=t.Kit.AXE;t.advance_work(a,.1)
	check(a.landed and a.stroke==t.Kit.HOE and s.tilled.has(c),"trocar de ferramenta preserva o golpe iniciado")
	t.advance_work(a,1.)
	a.tool=t.Kit.FIRST;other.tool=t.Kit.SECOND
	t.work(a);t.work(other);t.advance_work(other,.3);t.advance_work(a,.3)
	check(s.soil[c][0]==1 and s.seed==[before_seed[0],before_seed[1]-1] and not a.landed,"plantio simultâneo gasta apenas o pacote que chegou primeiro")
	t.advance_work(other,1.);t.advance_work(a,1.)
	check(s.seed[1]==before_seed[1]-1,"quadro longo não reaplica o plantio")
	s.soil[c][1]=t.DAYS[1]
	effects=false
	a.tool=t.Kit.BASKET;other.tool=t.Kit.BASKET
	t.work(a);t.work(other);t.advance_work(a,1.);t.advance_work(other,1.)
	check(s.harvest==collected+1 and s.bag[0]==save_bag+2 and a.landed and not other.landed,"uma só colheita mesmo em dupla sem efeitos")
	a.tool=t.Kit.FIRST;t.work(a);s.day+=1;t.advance_work(a,1.)
	check(not s.soil.has(c) and s.seed[0]==before_seed[0],"virada do dia cancela plantio pendente")
	s.day=saved_day
	t.work(a);t.cross(a);t.advance_work(a,1.)
	check(not s.soil.has(c) and a.dig==0.,"transição cancela o gesto anterior")
	effects=saved_effects;s.tilled.erase(c);s.soil.erase(c)
	s.seed=before_seed;s.facts=facts;s.harvest=collected;s.bag[0]=save_bag
	var dst=t.np[0];var home=t.npm[0]
	var old_pose=t.gait[0].duplicate()
	var old_plan=t.plans[0];var old_dest=t.dests[0]
	t.dests[0]=t.destination(0);t.plans[0]=[Vector2i(32,29)]
	t.np[0]=pos(c);t.npm[0]=1
	var prev=t.gait[0].distance
	t.navigate(0,.1)
	check(is_equal_approx(t.gait[0].distance,prev+4.5) and t.gait[0].face.x>0. and t.gait[0].face.y==0.,"passos do morador seguem o trecho atual da rota")
	t.plans[0]=[];t.navigate(0,.1)
	check(not t.gait[0].moving,"morador parado não caminha no lugar")
	t.gait[0]=old_pose;t.np[0]=dst;t.npm[0]=home;t.dests[0]=old_dest;t.plans[0]=old_plan;t.greeting.clear()

# Registro em câmera lenta para conferir o instante de contato.
func motion_reel(t,s,p):
	var old_zoom=scale_px;var start=clock
	var cleared=s.cleared;var soil=s.soil;var tilled=s.tilled
	s.cleared={};s.soil={};s.tilled={}
	s.day=5;s.time=750.;s.rain=false;s.seed=[5,4]
	scale_px=3;p.dig=0.;p.fade=0.;p.menu=0;p.nt=0.
	for shot in 9:
		var slot55=[-1,0,1,2,3,5,4,6,7][shot]
		var target=[Vector2i(28,31),Vector2i(38,27),Vector2i(28,24),Vector2i(29,35),Vector2i(31,29),Vector2i(31,29),Vector2i(31,29),Vector2i(31,29),Vector2i(31,29)][shot]
		var heading=Vector2i.RIGHT if shot not in [5,7] else Vector2i.LEFT
		p.zoneid=int(shot!=0);p.street=pos(target-heading);p.dir=heading;p.tool=maxi(0,slot55)
		p.moving=false;p.stride=0.;p.dig=0.;p.nt=0.
		t.breeze.debris.clear();t.breeze.flights.clear();t.greeting.clear()
		if shot==0:
			for j in 12:
				t.npm[j]=t.area(t.post(j));t.np[j]=pos(t.destination(j));t.gait[j].moving=false
			t.np[0]=pos(Vector2i(33,30));t.npm[0]=0
		if shot==7:s.soil.erase(target)
		if shot==8:s.soil[target][1]=t.DAYS[s.soil[target][0]]
		for tick in 36:
			var f=shot*36+tick
			clock=start+f/24.
			if shot==0:
				p.stride=mini(29,tick)*3.;p.moving=tick<29;p.street=pos(target-heading)+Vector2(p.stride,0)
				t.gait[0].wave=clampf((tick-15)/21.,0.,1.)
			else:
				if tick==6:command(-1,"light")
				if tick>6:t.advance_work(p,t.Motion.DURATION[slot55]/21.)
			await frame("gesto%03d"%f)
		if shot>0:check(p.landed,"demonstração de "+t.tool_name(slot55))
	p.street=pos(Vector2i(32,29));p.tool=t.Kit.HOE
	for j in 8:
		p.dir=Vector2i(Vector2.from_angle(j*PI/4.).round())
		s.tilled={};s.soil={};p.dig=0.
		t.work(p)
		for k in 2:
			t.advance_work(p,.15)
			await frame("rumo%d%d"%[j,k])
		check(p.landed and s.tilled.has(tile(p.street)+p.dir),"contato da enxada na direção "+str(j))
	s.cleared=cleared;s.tilled=tilled;s.soil=soil;scale_px=old_zoom;clock=start
	p.moving=false;p.dig=0.;p.dir=Vector2i.DOWN

func surface_tests():
	devices=[-1,7];catalog={"format":12,"people":[],"worlds":[]}
	slot=create_world("Porto",0,66321)
	travelers=[create_person("Cora",1,[0,1,2,1,0,1,0]),create_person("Davi",2,[1,2,0,0,2,5,3])]
	play()
	var t=town;var s=t.s;var p=party[0];var b=party[1]
	check(s.up and p.pageid=="paper" and b.pageid=="paper","classificados ao chegar")
	play_tick(.04)
	await frame("jornal")
	var shapes=[Vector2(896,1344),Vector2(1792,1152),Vector2(1280,1120),Vector2(896,288),Vector2(896,192),Vector2(1792,576)]
	for layer in shapes.size():check(View.SURROUND[layer].get_size()==shapes[layer],"camada exterior "+str(layer))
	var morning=View.solar_vector(480)
	var noon=View.solar_vector(720)
	var afternoon=View.solar_vector(960)
	check(morning.x<0 and afternoon.x>0 and noon.x==0.,"a sombra muda de direção")
	check(morning.length()>noon.length() and is_equal_approx(morning.length(),afternoon.length()),"sol alto encurta a sombra")
	check(View.solar_vector(501).distance_to(View.solar_vector(500))<.003,"deslocamento contínuo por minuto")
	check(View.lamp_shadow(Vector2(23,12)).x>0 and View.lamp_shadow(Vector2(-23,12)).x<0,"sombra se afasta do poste")
	check(View.lamp_shadow(Vector2.ZERO)==Vector3.ZERO and View.lamp_shadow(Vector2(60,0))==Vector3.ZERO,"limite do lampião")
	check(View.lamp_shadow(Vector2(10,8)).z>View.lamp_shadow(Vector2(36,8)).z,"queda de luz com distância")
	for crop in 8:
		check(View.crop_stage([crop,0,false])==1 and View.crop_stage([crop,1,true])==2 and View.crop_stage([crop,t.DAYS[crop],false])==3,"sombra do cultivar "+str(crop))
	check(View.sunlight(700,true)<View.sunlight(700,false) and View.sunlight(1220,false)==0.,"sombra com nuvens e à noite")
	check(View.dusk(720)==0. and View.dusk(1200)==1.,"iluminação dos acessos")
	check(View.GROVE.get_size()==Vector2(720,256),"vegetação de quatro estações")
	check(View.SOIL.get_size()==Vector2(256,160),"textura de sulcos e umidade")
	for season_id in 4:
		for map_id in 2:
			var rows=t.Land.GRID[map_id]
			check(View.TERRAINS[season_id][map_id].get_size()==Vector2(rows[0].length(),rows.size())*16,"terreno e grade %d/%d"%[season_id,map_id])
	for mask in 16:
		var plots={Vector2i.ZERO:true}
		for k in 4:
			if mask & (1<<k):plots[[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT][k]]=true
		check(View.plot_mask(plots,Vector2i.ZERO)==mask,"contorno do canteiro "+str(mask))
	check(View.BUILDINGS.get_size()==Vector2(576,1008),"atlas da vila e da fazenda")
	var facades=View.BUILDINGS.get_image()
	var equal_edges=true
	for y in 480:
		for x in 576:
			if facades.get_pixel(x,y).a!=facades.get_pixel(x,y+480).a:equal_edges=false;break
	check(equal_edges,"mesma silhueta das fachadas de dia e à noite")
	check(View.facade_id(7,false)==11 and View.facade_id(7,true)==7,"fases da banca")
	for i in 11:
		var at=t.ST[i]+Vector2i(0,1)
		p.street=pos(at);p.zoneid=t.area(i);p.dir=Vector2i.UP
		check(not t.blocked(at,p.zoneid) and t.near(p)==["site",i],"entrada de "+t.SITE[i])
		check(not View.behind_facade(i,Vector2(0,16)) and View.behind_facade(i,Vector2(0,-12)),"soleira e oclusão de "+t.SITE[i])
	var gate=Vector2i(224,96)
	check(View.behind_props(gate,Vector2(41,13),1) and not View.behind_props(gate,Vector2(41,13),0),"pilar do Lume por lado")
	check(not View.behind_props(gate,Vector2(41,20),1),"personagem na frente do pilar")
	check(not View.behind_facade(6,Vector2(59,-92)) and View.behind_facade(11,Vector2(0,-12)),"quina do telhado e placa da banca")
	p.street=pos(t.ST[0]+Vector2i(0,4));p.zoneid=0
	command(-1,"down");command(-1,"use");command(-1,"use")
	check(s.own and s.cash==60 and s.step==1 and b.menu==0,"escritura única")
	b.street=pos(t.GATE[0]+Vector2i(1,0))
	command(7,"use")
	check(b.fade>0 and p.fade==0,"transição independente")
	for j in 10:play_tick(.045)
	check(b.zoneid==1 and p.zoneid==0 and b.fade==0,"mapas independentes")
	b.street=pos(Vector2i(28,31))
	b.dir=Vector2i.UP;b.route=0
	var target=Vector2i(28,30)
	check(not t.plot(target,t.Kit.FIRST) and t.need(b)==t.Kit.HOE,"solo virgem protegido")
	press(7,JOY_BUTTON_A)
	check(not s.tilled.has(target),"A nunca ara a terra")
	t.close(b);press(7,JOY_BUTTON_X)
	for step_idx in 8:t.step(b,7,.0425)
	check(s.tilled.has(target) and t.need(b)==t.Kit.FIRST,"enxada pelo controle")
	await frame("dupla")
	breeze_checks(t,s,p,b)
	weather_checks(t,s,p,b)
	await test_outside_light(s)
	motion_checks(t,s,p,b)
	b.dig=0.;press(7,JOY_BUTTON_X)
	check(not s.soil.has(target) and s.seed[0]==5,"repetir enxada não planta")
	for i in 2:press(7,JOY_BUTTON_RIGHT_SHOULDER)
	check(b.tool==t.Kit.FIRST and p.tool==t.Kit.HOE,"cinto individual via RB")
	press(7,JOY_BUTTON_X)
	t.advance_work(b,.34)
	check(s.soil.has(target) and s.seed[0]==4,"plantar com o controle")
	b.dig=0.;press(7,JOY_BUTTON_X)
	check(s.seed[0]==4 and not s.soil[target][2],"pacote não rega nem gasta sementes em dobro")
	press(7,JOY_BUTTON_LEFT_SHOULDER);press(7,JOY_BUTTON_X)
	t.advance_work(b,.34)
	check(s.soil[target][2],"regar com o controle")
	b.dig=0.;s.soil[target][1]=t.DAYS[0];press(7,JOY_BUTTON_X)
	check(s.soil.has(target),"regador não colhe plantas maduras")
	t.select_tool(b,t.Kit.BASKET);press(7,JOY_BUTTON_X)
	t.advance_work(b,.34)
	check(not s.soil.has(target) and s.harvest==1 and s.bag[0]==2,"só a cesta colhe o cultivo maduro")
	b.dig=0.;s.seed[0]+=1;s.bag[0]=0;s.harvest=0
	var key=InputEventKey.new();key.keycode=KEY_7;key.pressed=true;_input(key)
	check(p.tool==t.Kit.SECOND and b.tool==t.Kit.BASKET,"atalho numérico só afeta o teclado")
	var click=InputEventMouseButton.new();click.button_index=1;click.pressed=true
	click.position=Vector2(235,656);_input(click)
	check(p.tool==t.Kit.SICKLE,"clique na barra de ferramentas")
	var prevzone=p.zoneid;var prevloc=p.street
	p.zoneid=1;p.street=b.street;p.dir=b.dir
	command(-1,"help")
	check(p.pageid=="kit" and t.tab(p)[2].size()==8,"guia ilustrado de ferramentas")
	p.cursor=t.Kit.FIRST;command(-1,"use")
	check(p.tool==t.Kit.FIRST and not p.menu,"equipar sem usar pelo guia")
	command(-1,"use");t.close(p)
	check(not s.soil.has(target),"E não planta na parcela arada")
	key.keycode=KEY_7;_input(key);key.keycode=KEY_F;_input(key)
	t.advance_work(p,.34)
	check(s.soil[target][0]==1 and s.seed[1]==3,"F planta a segunda variedade")
	b.dig=0.;command(7,"hit")
	check(s.soil.has(target) and s.harvest==0,"cesta preserva a muda de outro jogador")
	s.soil.erase(target);s.seed[1]+=1;p.dig=0.
	await frame("dupla_horta")
	var last_seed=s.seed[1];s.seed[1]=0
	click.position=panels[0].point(pos(target));_input(click)
	check(not s.soil.has(target) and s.seed[1]==0,"estoque vazio preserva o canteiro")
	s.seed[1]=last_seed
	click.position=panels[0].point(pos(target+Vector2i.UP));_input(click)
	check(not s.soil.has(target) and s.seed[1]==last_seed,"clique distante não afeta a casa à frente")
	click.position=panels[0].point(pos(target));_input(click)
	t.advance_work(p,.34)
	check(s.soil.has(target) and s.seed[1]==last_seed-1,"clique adjacente usa a ferramenta")
	s.soil.erase(target);s.seed[1]=last_seed;p.dig=0.
	t.run_job(0);t.run_job(1)
	check(s.soil[target][2] and s.seed[0]==4,"equipe semeia e rega com operações separadas")
	s.soil[target][1]=t.DAYS[0];t.run_job(2)
	check(not s.soil.has(target) and s.bag[0]==2,"equipe recolhe o cultivo maduro")
	s.seed[0]+=1;s.bag[0]=0;s.harvest=0
	p.zoneid=prevzone;p.street=prevloc
	for i in t.ST.size():
		var m=t.area(i)
		check(not t.paths[m].get_id_path(t.GATE[m],t.ST[i]+Vector2i(0,2)).is_empty(),"acesso a "+t.SITE[i])
	var seen_kinds=[]
	for obj in t.Land.DECOR[1]:
		var pt=Vector2i(obj[0],obj[1]);var kind=obj[2]
		if kind in seen_kinds or t.ground(pt,1)!="b" or t.blocked(pt+Vector2i.DOWN,1):continue
		b.street=pos(pt+Vector2i.DOWN);b.dir=Vector2i.UP;b.dig=0.
		var wood=s.bag[5];var rock=quantity(b,"rock")
		var correct=[0,0,0,1,0,0,2][kind]
		t.select_tool(b,t.Kit.HOE);command(7,"use");t.close(b);command(7,"hit")
		check(t.blocked(pt,1) and not s.cleared.has(pt) and s.bag[5]==wood,"ferramenta errada preserva obstáculo "+str(kind))
		t.select_tool(b,correct);command(7,"hit")
		t.advance_work(b,.34)
		check(not t.blocked(pt,1) and not t.paths[1].is_point_solid(pt),"limpeza com a ferramenta certa "+str(kind))
		if kind in [0,1,2,6]:check(t.breeze.debris.back()[0]==pos(pt),"partículas da limpeza "+str(kind))
		if correct==1:check(quantity(b,"rock")==rock+1,"picareta concede pedra")
		if correct==0:check(s.bag[5]>wood,"machado concede madeira")
		seen_kinds.append(kind);s.bag[5]=wood
	check(seen_kinds.size()==7,"todos os sete tipos de obstáculo")
	b.dig=0.
	b.street=pos(t.GATE[1]+Vector2i(-1,0));command(7,"use")
	for j in 9:play_tick(.045)
	check(b.zoneid==0 and b.fade==0,"retorno da fazenda")
	b.zoneid=1;b.street=pos(Vector2i(28,31))
	t.remember(b)
	check(save_game(),"gravar em áreas distintas")
	var temp=t.s.duplicate(true)
	t.begin(self,{"porto":temp})
	s=t.s
	check(p.zoneid==0 and b.zoneid==1 and s.tilled.has(target) and s.cleared.size()==7,"restaurar áreas e terreno")
	check(b.tool==s["kit"+str(b.uid)] and p.tool==t.Kit.SECOND,"restaurar cinto por viajante")
	var legacy=s.duplicate(true)
	legacy.erase("kit"+str(p.uid));legacy.erase("cleared");legacy.erase("tilled")
	legacy.erase("area"+str(p.uid));legacy.erase("area"+str(b.uid))
	legacy.soil[Vector2i(26,28)]=[0,1,true]
	t.begin(self,{"porto":legacy})
	check(p.tool==t.Kit.HOE and t.s.tilled.has(Vector2i(26,28)) and not t.blocked(Vector2i(26,28),1) and p.zoneid==0,"migração de plantio 0.1")
	t.begin(self,{"porto":s})
	for i in 12:
		t.show(p,"npc",i);command(-1,"use")
		check(t.relation(p,i)==2 and t.relation(b,i)==0,"relações "+t.N[i][0])
	t.show(p,"site",6);p.cursor=3;t.choice(p)
	t.show(p,"site",7);t.choice(p)
	check(s.shops[0] and s.cash==40,"banca rural")
	t.close(p)
	axis_input(7,0,1.);var old_b=b.street;var old_p=p.street
	play_tick(.045);axis_input(7,0,0.)
	check(b.stride>0. and b.street.x>old_b.x and old_p==p.street,"controle move somente J2 na rua")
	for i in 9:
		var q=Vector2i(25+i,27)
		s.tilled[q]=true;t.plot(q,t.Kit.FIRST+i%2);t.plot(q,t.Kit.CAN)
	var expected_weather=View.Climate.forecast(worldseed,s.day+1)
	t.dawn()
	check(View.Climate.current(self)==expected_weather,"previsão confirmada ao amanhecer")
	t.dawn()
	check(s.soil[Vector2i(25,27)][1]==1,"irrigação")
	for q in s.soil.keys():t.plot(q,t.Kit.BASKET if s.soil[q][1]>=t.DAYS[s.soil[q][0]] else t.Kit.CAN)
	t.dawn()
	for q in s.soil.keys():t.plot(q,t.Kit.BASKET if s.soil[q][1]>=t.DAYS[s.soil[q][0]] else t.Kit.CAN)
	check(s.harvest>=5,"colheitas")
	t.show(p,"site",7);t.choice(p)
	s.queues[0].append(["Leo",2,s.time]);p.cursor=1;t.choice(p)
	check(s.sales==1 and s.income==13,"venda direta")
	s.cash=3200;s.time=600
	for i in [0,1,2]:
		t.show(p,"site",0);p.cursor=i;t.choice(p)
	check(s.shops.count(true)==4,"três escrituras")
	s.staff=range(8);s.bag=[30,6,0,0,12,6,0,0];s.hens=2
	t.dawn()
	check(s.on.size()==8 and s.bag[3]==3 and s.bag[2]==4 and s.fed,"equipe e receitas")
	for cat in [1,3]:
		check(t.alt(cat),"produção alternativa "+str(cat))
		t.show(p,"site",t.SHOP[cat]);p.cursor=6;t.choice(p)
		s.queues[cat].append(["Isa",3,s.time])
		check(t.serve(cat).contains("comprou"),"venda alternativa "+str(cat))
	t.show(p,"npc",1);p.cursor=1;t.choice(p);p.cursor=1;t.choice(p)
	check(t.relation(p,1)==10,"presente favorito")
	t.close(p)
	t.travel(p);check(s.up,"voto de viagem")
	t.travel(b);check(not s.up,"dupla no Lume")
	command(-1,"use");command(7,"use")
	check(p.menu==4 and b.menu==4 and menu_list(b)[0]=="Voltar à fazenda","portal acessível pelos dois controles de entrada")
	command(7,"use")
	check(not s.up and t.passage.has(1),"espera o outro jogador no portal")
	command(7,"back")
	check(t.passage.is_empty() and not s.up,"cancelar voto de retorno")
	command(-1,"use");command(7,"use");command(7,"use")
	check(s.up and p.zoneid==1 and b.zoneid==1 and not p.menu and not b.menu,"dupla retorna à fazenda pelo portal")
	t.travel(p);t.travel(b)
	command(-1,"surface");command(7,"surface")
	var forecast_before_save=t.bulletin()
	check(s.up and save_game(),"retorno por atalho e gravação")
	read_catalog();play()
	s=t.s;p=party[0];b=party[1]
	check(t.bulletin()==forecast_before_save,"clima e previsão persistem ao reabrir o mundo")
	check(s.shops.count(true)==4 and s.sales==3 and t.relation(p,1)==10,"persistência")
	for i in 1200:t.tick(.25)
	check(s.pairs.size()>0,"encontros autônomos")
	for day in 6:s.days[day]=true
	var old=s.duplicate(true)
	for i in 12:
		t.show(p,"npc",i);var lines=t.tab(p);check(lines[2].size()==5,"diálogo de "+t.N[i][0])
		t.show(p,"favor",i);p.cursor=i%2;s.bag=[10,10,10,10,10,10,0,0];t.choice(p)
	check(s.fav.size()==12,"doze favores opcionais")
	for i in 11:
		t.show(p,"site",i)
		check(t.tab(p)[2].size()>0,"painel "+t.SITE[i])
	t.s=old;s=t.s
	s.step=3;t.advance(p,0);t.advance(b,1)
	check(s.step==3,"votos divergentes")
	t.advance(b,0);check(s.step==4 and t.goal()!="","primeira audiência e estação")
	for outcome in 4:
		s.step=0;s.end=-1;s.votes=[];s.results=[]
		for day in 224:s.days[day]=1
		s.facts={"produção":99,"conversa":99,"serviço":99}
		s.day=224
		s.cash=5100;s.bag=[200,0,0,0,200,0,0,0];s.met={}
		for j in 32:
			if t.WITNESS[j]>=0:
				t.show(p,"npc",t.WITNESS[j]);t.choice(p)
			if t.evidence():t.contribute(p,(j/4)%3)
			var option=outcome/2 if j==31 else outcome%2
			t.advance(p,option)
			if j%4==3:t.advance(b,option)
		check(s.end==outcome,"desfecho "+str(outcome))
	if capture:
		alive=1;make_views();await get_tree().process_frame;party=[p];t.close(p);s.rain=false;s.time=560.;s.day=1;s.end=-1;s.step=1;s.met={};s.cash=60;s.pop=11;s.bag=[0,0,0,0,0,3,0,0];s.on=[];s.shops=[false,false,false,false];s.opened=[false,false,false,false];s.queues=[[],[],[],[]];s.paper="Dia de feira • ofertas de abertura"
		p.dir=Vector2i.DOWN;p.tool=t.Kit.HOE;p.dig=0.;p.zoneid=0;p.street=pos(Vector2i(30,28));p.nt=0;p.route=6;s.seed=[5,4]
		for i in 12:t.npm[i]=t.area(t.post(i));t.np[i]=pos(t.destination(i))
		await frame("centro")
		for i in 12:
			var j=i if i<11 else 7
			s.shops[0]=i==7
			p.zoneid=t.area(j);p.street=pos(t.ST[j]+Vector2i(0,3))
			p.route=j
			await frame("predio"+str(i))
			s.time=1200.;await frame("noite"+str(i));s.time=560.
		if "--bases" in OS.get_cmdline_user_args():
			var positions=t.np.duplicate()
			for actor in t.np.size():t.np[actor]=Vector2(-200,-200)
			for month in 4:
				s.day=month*28+1
				for j in 12:
					var site=j if j<11 else 7
					s.shops[0]=j==7
					p.zoneid=t.area(site);p.route=site
					p.street=pos(t.ST[site]+Vector2i(0,4))
					await frame("base%d_%d"%[month,j])
			t.np=positions
			s.shops[0]=false;s.day=1
		p.zoneid=1;p.route=6;p.street=pos(t.ST[6]+Vector2i(0,3))
		for month in 4:
			s.day=month*28+1;await frame("clima"+str(month))
		s.day=29;s.rain=true;await frame("chuva05");s.rain=false;s.day=1
		for time in [430,720,990,1050,1190]:
			s.time=float(time);await frame("luz"+str(time))
		p.street=pos(t.ST[6]+Vector2i(-2,2));s.time=1200.;await frame("lampiao")
		s.time=480.;p.street=pos(t.ST[6]+Vector2i(-2,4));await frame("amanhecer")
		s.time=720.;await frame("meiodia")
		t.show(p,"kit");p.cursor=p.tool;await frame("ferramentas");t.close(p)
		s.time=980.;await frame("entardecer")
		s.time=1200.;await frame("luzes")
		s.rain=true;await frame("temporal");s.rain=false
		s.time=1350.;await frame("tarde_noite")
		effects=false;await frame("semfeixes");effects=true
		s.time=1080.;await frame("azul")
		s.time=1030.;await frame("ocaso")
		p.street=pos(t.ST[6]+Vector2i(0,3))
		if "--clima" in OS.get_cmdline_user_args():
			var start=clock;var old_zoom=scale_px
			var C=View.Climate
			scale_px=3
			for shot in 5:
				var origin=[Vector2i(41,26),Vector2i(30,28),Vector2i(38,25),Vector2i(48,24),Vector2i(29,29)][shot]
				p.zoneid=[0,0,1,0,1][shot];p.route=6 if not p.zoneid else 0
				var epoch=[2,0,2,1,3][shot]
				for d in 448:
					var date=112*(d/28)+epoch*28+d%28+1
					if C.forecast(worldseed,date)==shot+1:
						s.day=date;break
				s.rain=C.wet_on(worldseed,s.day)
				s.time=[411.,680.,1200.,920.,580.][shot]
				check(C.current(self)==shot+1,"cena de clima "+C.NAMES[shot+1])
				t.breeze.flights.clear();t.climate.reset()
				for tick in 54:
					clock=38.+tick/15.
					p.moving=shot==4 and tick>=6 and tick<38
					p.dir=Vector2i.RIGHT if p.moving else Vector2i.DOWN
					p.street=pos(origin)
					if shot==4:p.stride=4*clampi(tick-6,0,32);p.street.x+=p.stride
					await frame("tempo%03d"%(shot*54+tick))
			var history=s.log;s.log=[]
			t.show(p,"log");await frame("gazeta54");t.close(p);s.log=history
			p.moving=false;clock=start;scale_px=old_zoom;s.day=1;s.time=1030.;s.rain=false
			p.zoneid=1;p.route=6;p.street=pos(t.ST[6]+Vector2i(0,3))
			t.climate.reset();t.breeze.flights.clear()
		if "--brisa" in OS.get_cmdline_user_args():
			var start=clock
			var old_zoom=scale_px
			scale_px=3
			for shot in 5:
				var scene_start=[Vector2i(39,26),Vector2i(22,23),Vector2i(36,26),Vector2i(41,26),Vector2i(21,23)][shot]
				p.zoneid=[0,1,1,0,1][shot];p.route=6 if not p.zoneid else 0
				s.day=[4,32,60,35,87][shot];s.time=[610.,700.,900.,1220.,645.][shot]
				t.breeze.flights.clear()
				for tick in 54:
					var f=shot*54+tick
					clock=start+f/15.
					p.street=pos(scene_start)
					p.moving=tick>=9 and tick<34 and shot<2
					var direction=1 if shot==0 else -1
					p.dir=Vector2i(direction,0) if p.moving else Vector2i.DOWN
					if shot<2:p.stride=clampi(tick-9,0,24)*4;p.street.x+=p.stride*direction
					await frame("vento%03d"%f)
			p.moving=false;clock=start;scale_px=old_zoom;s.day=1;s.time=1030.;p.street=pos(t.ST[6]+Vector2i(0,3))
			t.breeze.flights.clear()
		if "--light-film" in OS.get_cmdline_user_args():
			p.street=pos(t.ST[6]+Vector2i(-2,4))
			for tick in 144:
				s.time=clampf(690.+(tick-18)*5.5,690.,1260.)
				await frame("sky"+str(tick))
		if "--timelapse" in OS.get_cmdline_user_args():
			p.street=pos(t.ST[6]+Vector2i(-2,4))
			for tick in 96:
				s.time=360.+tick*9.
				await frame("sol"+str(tick))
		s.time=560.;p.street=pos(t.ST[6]+Vector2i(0,-4));await frame("atras05")
		p.zoneid=0;p.route=6;p.street=pos(t.ST[0]+Vector2i(0,4))
		t.show(p,"map");p.cursor=2;await frame("mapa");p.cursor=6;await frame("campo");t.close(p)
		p.street=pos(Vector2i(63,24));await frame("rio")
		s.time=1305.;await frame("rio_noite");s.time=560.
		p.zoneid=1;p.street=pos(Vector2i(34,29));p.dir=Vector2i.DOWN;s.tilled.clear();s.soil.clear()
		await frame("fazenda")
		s.time=1260.;await frame("fazenda_noite");s.time=560.
		p.street=pos(Vector2i(29,45));await frame("lago")
		s.time=1280.;await frame("lago_noite")
		s.day=89;await frame("neve_noite")
		s.time=560.;await frame("inverno")
		s.hens=5;s.shops[0]=true;s.cash=157;s.pop=29;s.day=59
		p.street=pos(Vector2i(48,5));s.day=33;await frame("encosta")
		p.street=pos(Vector2i(21,23));s.day=1;await frame("passarela")
		p.street=pos(Vector2i(38,25));await frame("casa")
		p.street=pos(Vector2i(26,44));s.day=32;await frame("verao")
		p.street=pos(Vector2i(59,37));await frame("margem")
		p.zoneid=0;p.street=pos(Vector2i(30,30));s.day=59;await frame("praca")
		p.zoneid=1
		for x in range(25,35):
			for y in range(27,34):
				if x in [28,32] or y==30:continue
				var cell=Vector2i(x,y)
				if t.ground(cell,1)=="b":s.cleared[cell]=true
				if t.ground(cell,1)!=".":continue
				s.tilled[cell]=true
				if x>=33 and y<30:continue
				s.soil[cell]=[4+int(x>=29),(x+y)%5 if x>=29 else 5,y<30 or x>=33]
		p.street=pos(Vector2i(28,30));s.day=59
		await frame("colheita")
		for plant in s.soil.values():plant[0]-=4
		s.day=7
		p.tool=t.Kit.CAN;await frame("horta")
		p.dig=0.;p.dir=Vector2i.RIGHT
		var spot=tile(p.street)+p.dir
		s.tilled[spot]=true;s.soil[spot]=[0,1,false];p.nt=0.
		t.work(p);t.advance_work(p,.44);await frame("regador");p.dig=0.;p.dir=Vector2i.DOWN
		if "--kit-demo" in OS.get_cmdline_user_args():
			p.dir=Vector2i.RIGHT
			s.tilled.erase(spot);s.soil.erase(spot)
			s.seed[0]=5;p.tool=t.Kit.HOE;p.nt=0.
			for n in 144:
				if n==42:t.select_tool(p,t.Kit.FIRST)
				if n==88:t.select_tool(p,t.Kit.CAN)
				if n in [24,70,116]:command(-1,"light")
				await frame("kit"+str(n))
				t.step(p,-1,1./18.)
				s.time+=1./6.
			p.dir=Vector2i.DOWN
		if "--gestos" in OS.get_cmdline_user_args():await motion_reel(t,s,p)
		s.rain=true;await frame("chuva");s.rain=false;s.day=59
		for plant in s.soil.values():plant[0]+=4
		t.show(p,"chapter");await frame("capitulo")
		t.show(p,"book");await frame("caderno")
		t.show(p,"site",7);await frame("banca")
		scene="title";screen="editor";selected=10;look=[1,2,7,0,2,1,0,3,1];facing=0;job=4
		await frame("barba")
	await portal_tests()
	print("PORTO COMPLETE")
	get_tree().quit()

func portal_tests():
	# A second visitor must not inherit the last party's underground state.
	scene="title";devices=[-1];travelers=[]
	slot=create_world("Travessia",0,88170)
	var first=create_person("Leo",1,Avatar.default_style(0))
	travelers=[first];play()
	command(-1,"down");command(-1,"use");command(-1,"use")
	var p=party[0]
	p.zoneid=1;p.street=pos(town.ST[9]+Vector2i.DOWN*2)
	command(-1,"use");command(-1,"use")
	check(town.s.own and not town.s.up,"entrada pelo arco da fazenda em solo")
	var saved=p.x
	to_title();read_catalog()
	# Exercise the 0.3 format, where the world only recorded porto.up.
	var path=world_file(slot,catalog.worlds[slot].gen)
	var old=read_data(path)
	old.visitors[first].erase("surface")
	check(write_data(path,old),"gravação de teste no formato 0.3")
	var second=create_person("Ana",3,Avatar.default_style(1))
	travelers=[second];play()
	check(town.s.up and party[0].zoneid==0 and not party[0].menu and town.s.own,"novo perfil começa na vila sem recomprar a fazenda")
	to_title();read_catalog();travelers=[first];play()
	check(not town.s.up and party[0].x==saved,"veterano mantém posição no Lume após visita de outro perfil")
	p=party[0];p.nt=0;p.target=HOME
	await frame("portal031")
	check(not panels[0].sky_light.veil.visible and not panels[0].sky_light.air.visible,"iluminação da superfície não passa ao Lume")
	command(-1,"use")
	check(p.menu==4 and menu_list(p)==["Voltar à fazenda",LAND[0]],"menu do farol e destino externo")
	await frame("retorno031")
	command(-1,"down");command(-1,"use")
	check(p.menu==0 and not town.s.up and near(tile(p.x),HOME)<3,"viagem interna mantém destino correto")
	p.x=pos(center(1)+Vector2i.DOWN);p.target=center(1);discover(p,true)
	command(-1,"use")
	check(p.menu==4 and menu_list(p).size()==3 and menu_list(p)[2]==LAND[1],"portal regional mantém a rede")
	qa_click(615,156)
	check(town.s.up and p.zoneid==1 and tile(p.street)==town.ST[9]+Vector2i(0,2),"retorno com o mouse na região de argila")
	await frame("faz031")
	to_title();read_catalog();travelers=[first];play()
	check(town.s.up and party[0].zoneid==1,"retorno à fazenda persiste após reabrir")
	command(-1,"use");command(-1,"use")
	check(not town.s.up and tile(party[0].x)==center(1)+Vector2i.DOWN,"nova descida preserva última posição na caverna")
	to_title();read_catalog();devices=[4,5]
	var third=create_person("Lia",0,Avatar.default_style(0))
	travelers=[first,third];play()
	check(town.s.up and party[1].zoneid==0 and not party[1].menu,"dupla com perfil novo entra na superfície")
	town.travel(party[0]);town.travel(party[1])
	for dev in devices:
		command(dev,"use");command(dev,"use")
	check(town.s.up and party[0].zoneid==1 and party[1].zoneid==1,"volta com dois gamepads por portais distintos")
