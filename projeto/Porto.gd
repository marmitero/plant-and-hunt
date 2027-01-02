extends RefCounted
const Book=preload("res://Chronicle.gd")
const N=Book.NPC
const SITE=["Cartório","Casa Fio","Barlavento","Taverna","Armazém","Equipamentos","Casa da fazenda","Banca rural","Galinheiro","Lume","Praça"]
const Land=preload("res://Terrain.gd")
const ST=Land.ST
const GATE=Land.GATE
const AREA=["Vila","Fazenda"]
const FADE=.36
const Climate=preload("res://Clima.gd")
var climate=Climate.new()
var breeze=preload("res://Brisa.gd").new()
var paths=[]
var npm=[]
var dests=[]
var plans=[]
var shrub={}
const SHOP=[7,3,4,5]
const COST=[0,350,480,640]
const SEASON=["Primavera","Verão","Outono","Inverno"]
const GOODS=["colheita","ovo","sopa","lâmina","minério","madeira"]
const CATALOG=[["Cesta","Ovos"],["Sopa","Suco de pomar"],["Cesta","Ovos"],["Lâmina","Broquel"]]
const ITEMS=[[0,1],[2,6],[0,1],[3,7]]
const CROP=["Ervilha","Rabanete","Melão","Tomate","Abóbora","Batata","Couve","Alho"]
enum Kit { AXE, PICK, SICKLE, HOE, CAN, FIRST, SECOND, BASKET }
const TOOLS=["Machado","Picareta","Foice","Enxada","Regador","Sementes","Sementes","Cesta"]
const CLEAR_TOOL=[Kit.AXE,Kit.AXE,Kit.AXE,Kit.PICK,Kit.AXE,Kit.AXE,Kit.SICKLE]
const Motion=preload("res://Movimento.gd")
var gait=[]
var greeting={}

const DAYS=[2,3,5,3,4,3,3,4]
const JOB=["Canteiros","Regar","Colher","Forja","Servir","Cozinha","Limpeza","Galpão"]
const COSTS=[8,5,7,12,11,9,6,4]
const EMP=[9,4,11,7,10,6,5,1]
const POSTS=[0,10,1,2,10,0,3,5,0,7,4,9]
const WORK=["plantar até 6 casas","regar 14 casas","colher 8 casas","até 3 lâminas","atender as lojas","até 4 sopas","limpar as mesas","cuidar das aves"]
const SKIN=preload("res://Avatar.gd")
var s={}
var game_ref
var g:
	get:return game_ref.get_ref()
var np=[]
var inbox=[]
var last_save=0.
var passage={}
var vote={}
var beds={}
var current={}
func begin(game,loaded):
	game_ref=weakref(game)
	breeze.flights.clear();breeze.debris.clear();climate.reset()
	s=loaded.get("porto",{}) if loaded else {}
	if s.is_empty():
		s={"up":not g.test or "--porto" in OS.get_cmdline_user_args(),"own":false,"day":1,"time":540.,"cash":300,"bag":[0,0,0,0,0,3,0,0],"display":[0,0,0,0],"seed":[5,4],"soil":{},"hens":0,"fed":false,"eggs":0,"pop":8,"side":0,"promo":1,"ads":0,"staff":[],"on":[],"shops":[false,false,false,false],"prices":[1,1,1,1],"opened":[false,false,false,false],"queues":[[],[],[],[]],"dirty":0,"friends":{},"pairs":{},"dates":{},"talk":{},"gifts":{},"fav":[],"log":[],"step":0,"votes":[],"facts":{},"days":{},"sales":0,"harvest":0,"tips":0,"met":{},"rain":false,"results":[],"paper":"Os dois armazéns disputam o primeiro freguês.","end":-1,"income":0,"used":{},"born":{}}
	if s.has("state"):g.rng.state=s.state
	gait.clear();greeting.clear()
	np=[];passage={};beds={};vote={};current={};last_save=0.
	if not s.has("tilled"):
		s.tilled={};s.cleared={}
		for q in s.soil:s.tilled[q]=true
	paths=[];npm=[];plans=[];dests=[];shrub={}
	for m in 2:
		var a=AStarGrid2D.new()
		a.region=Rect2i(0,0,Land.GRID[m][0].length(),Land.GRID[m].size())
		a.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		a.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
		a.update()
		for y in a.region.size.y:
			for x in a.region.size.x:
				var pt=Vector2i(x,y)
				if blocked(pt,m):a.set_point_solid(pt)
		paths.append(a)
	for obj in Land.DECOR[1]:shrub[Vector2i(obj[0],obj[1])]=obj[2]
	for i in 12:
		npm.append(area(post(i)));plans.append([]);dests.append(destination(i))
		np.append(g.pos(dests[i]))
		gait.append({"distance":float(i*7%32),"face":Vector2.DOWN,"moving":false,"wave":0.})
	for p in g.party:
		var id=str(p.uid)
		p.zoneid=s.get("area"+id,0)
		p.street=s.get("loc"+id,g.pos(ST[0]+Vector2i(p.id*2,4)))
		if not s.has("area"+id) or blocked(g.tile(p.street),p.zoneid):
			p.zoneid=0;p.street=g.pos(ST[0]+Vector2i(p.id*2,4))
		p.stride=0.;p.moving=false;p.landed=false;p.fruit=0;p.packet=0;p.action_day=0
		p.fade=0.;p.dig=0.;p.route=6 if s.own and not p.zoneid else 0
		p.dir=Vector2i.UP;p.menu=0;p.place=-1;p.pageid="";p.cursor=0;p.tool=clampi(int(s.get("kit"+id,Kit.HOE)),0,TOOLS.size()-1);p.stroke=p.tool;p.reach=Vector2i.UP;p.impact=Vector2.ZERO;p.nt=0.;p.walk=0.
		if not s.own and s.up:show(p,"paper")
func hour():return int(s.time/60)
func season():return ((s.day-1)/28)%4
func date():
	return "%s %02d  •  Ano %d   %02d:%02d"%[SEASON[season()],(s.day-1)%28+1,(s.day-1)/112+1,hour(),int(s.time)%60]
func price(i):
	return maxi(1,(4 if i==1 else 6)-int(s.promo==i)*2-int(s.side==i)+int(flag(4))-int(s.votes.size()>4 and not flag(4)))
func announce(msg):
	s.log.push_front("D%d  "%s.day+msg)
	if s.log.size()>35:s.log.pop_back()
func rep(n):s.pop=clampi(s.pop+n,0,100)
func pay(p,n):
	if s.cash<n:g.note(p,"Faltam %d coroas."%(n-s.cash));return false
	s.cash-=n;return true
func consume(p,id,n=1):
	if s.bag[id]<n:g.note(p,"Falta: "+GOODS[id]+" ×"+str(n));return false
	s.bag[id]-=n;return true
func uid(p,i):return "%d/%d"%[p.uid,i]
func relation(p,i):return s.friends.get(uid(p,i),0)
func care(p,i,n):
	s.friends[uid(p,i)]=clampi(relation(p,i)+n,-40,100)
func pair(i,j):return "%d-%d"%[mini(i,j),maxi(i,j)]
func npcstatus(i):
	if s.dates.has(i):
		var a=s.dates[i]
		if a is int:return "Namora "+N[a][0]
		return "Namora "+str(a)
	var best=0;var txt="Livre"
	for j in 12:
		var v=s.pairs.get(pair(i,j),0)
		if abs(v)>best and abs(v)>=10:
			best=abs(v);txt=("Amizade • " if v>0 else "Rixa • ")+N[j][0]
	return txt
func post(i):
	var h=hour()
	var site=POSTS[i]
	if h<9 or h>=20:site=(i*3+s.day/7)%6
	elif h>=17 or (h==12 and i not in [0,2,3]):site=3 if s.rain else 10
	elif i in EMP and EMP.find(i) in s.on:site=[6,6,7,5,4,3,3,8][EMP.find(i)]
	elif i==2 and s.day%7==3:site=10
	elif i>=4 and (s.day+i)%4==0:site=(s.day+i)%6
	return site
func destination(i):
	var site=post(i)
	var spot=ST[site]+Vector2i((i*3+s.day)%7-3,2+i%2)
	if site==10:spot=ST[10]+Vector2i(-6+(i%6)*2,2*(i/6))
	if blocked(spot,area(site)):spot=ST[site]+Vector2i(0,2)
	return spot
func navigate(i,dt):
	var gait_i=gait[i]
	gait_i.moving=false;gait_i.wave=0.
	if s.up:
		for actor in g.party:
			if actor.menu and actor.pageid in ["npc","gift","favor"] and actor.place==i and actor.zoneid==npm[i]:
				gait_i.face=actor.street-np[i]
				return
	var dest=destination(i)
	var m=area(post(i))
	if dests[i]!=dest:
		dests[i]=dest
		var here=g.tile(np[i])
		if npm[i]!=m:
			here=GATE[m];np[i]=g.pos(here);npm[i]=m
		plans[i]=paths[m].get_id_path(here,dest)
	var old=np[i]
	if plans[i]:
		var to=g.pos(plans[i][0])
		np[i]=np[i].move_toward(to,dt*45.)
		if np[i]==to:plans[i].pop_front()
	var change=np[i]-old
	if change.length_squared()>.0001:
		gait_i.distance=fposmod(gait_i.distance+change.length(),32.)
		gait_i.face=change;gait_i.moving=true
		return
	gait_i.face=Vector2.DOWN
	if not s.up or not g.effects:return
	# Uma saudação ao cruzar a rua. A proximidade dos dois jogadores conta uma vez.
	var nearest=INF
	for a in g.party:
		if a.zoneid==npm[i]:nearest=minf(nearest,np[i].distance_to(a.street))
	if nearest>76.:greeting.erase(i)
	elif nearest<53. and not greeting.has(i):greeting[i]=g.clock
	if greeting.has(i):
		var elapsed=g.clock-greeting[i]
		if elapsed>0. and elapsed<.96:gait_i.wave=elapsed/.96
func social():
	for i in 12:
		for j in range(i+1,12):
			if npm[i]!=npm[j] or np[i].distance_to(np[j])>72:continue
			var key=pair(i,j)
			var old=s.pairs.get(key,0)
			var roll=g.rng.randi_range(-4,5)
			if i==2 and j==3:roll-=2
			if old<0:roll-=1
			var x=clampi(old+roll,-32,48)
			s.pairs[key]=x
			var names=N[i][0]+" e "+N[j][0]
			if x>=10 and old<10:announce(names+" fizeram amizade.")
			if x<=-10 and old> -10:announce(names+" brigaram.")
			if x>=22 and roll>=3 and not s.dates.has(i) and not s.dates.has(j):
				s.dates[i]=j;s.dates[j]=i;announce(names+" começaram a namorar.")
			if x<2 and s.dates.get(i,-1)==j:
				s.dates.erase(i);s.dates.erase(j);announce(names+" terminaram.")
func mark(kind):
	if not s.own:return
	s.days[s.day]=true
	s.facts[kind]=s.facts.get(kind,0)+1
func weather():
	var k=Climate.current(g)
	if k==Climate.CLEAR and (s.time<395. or s.time>=1110.):return "Céu estrelado"
	return Climate.NAMES[k]
func bulletin():
	var forecast=Climate.report(g.worldseed,s.day+1)
	return "Hoje • "+weather()+"    Amanhã • "+forecast
# Operações explícitas compartilhadas pelo agricultor e pela equipe.
func plot(q,action):
	if not s.tilled.has(q):return false
	if not s.soil.has(q):
		if action not in [Kit.FIRST,Kit.SECOND]:return false
		action-=Kit.FIRST
		if s.seed[action]<=0:return false
		s.seed[action]-=1;s.soil[q]=[season()*2+action,0,s.rain];return true
	var a=s.soil[q]
	if a[1]>=DAYS[a[0]]:
		if action!=Kit.BASKET:return false
		s.bag[0]+=2+int(a[0]%2==0 and DAYS[a[0]]>=4)+int(s.end in [2,3])
		s.harvest+=1;s.soil.erase(q);mark("produção");return true
	if action!=Kit.CAN or a[2]:return false
	a[2]=true;return true
func cook():
	if s.bag[0]<1 or s.bag[1]<1:return false
	s.bag[0]-=1;s.bag[1]-=1;s.bag[2]+=1;mark("produção");return true
func forge():
	if s.bag[4]<2 or s.bag[5]<1:return false
	s.bag[4]-=2;s.bag[5]-=1;s.bag[3]+=1;mark("produção");return true
func alt(t):
	var k=0 if t==1 else 4
	if s.bag[k]<2 or (t==3 and s.bag[5]<2):return false
	s.bag[k]-=2;s.bag[6 if t==1 else 7]+=1
	if t==3:s.bag[5]-=2
	mark("produção");return true
func run_job(j):
	if j<=2:
		var left=[6,14,8][j]
		for q in s.tilled:
			var a=s.soil.get(q,[])
			if j==0 and not a or j==1 and a and a[1]<DAYS[a[0]] or j==2 and a and a[1]>=DAYS[a[0]]:
				if plot(q,[Kit.FIRST if s.seed[0] else Kit.SECOND,Kit.CAN,Kit.BASKET][j]):left-=1
			if not left:return
	elif j==3:
		for h in 3:
			if s.display[3]:alt(3)
			else:forge()
	elif j==5:
		for h in 4:
			if s.display[1]:alt(1)
			else:cook()
	elif j==7 and s.hens:
		s.bag[1]+=s.eggs;s.eggs=0
		if s.bag[0]>0:s.bag[0]-=1;s.fed=true
func dawn():
	var old=season()
	s.day+=1;s.time=360.;s.rain=Climate.wet_on(g.worldseed,s.day)
	s.promo=1+s.day%2
	s.paper=["Casa Fio cobre o preço do vizinho.","Gaspar virou as placas. Fila extra no centro!","Dora deu café aos carregadores. Madeira pela metade.","O cupom de Gaspar sai no verso do jornal."][s.day%4]
	if s.day%7==3:s.promo=2;s.paper="Folga de Dora • o Barlavento oferece cupons."
	if s.day%4==1:s.pairs[pair(2,3)]=maxi(-32,s.pairs.get(pair(2,3),0)-4)
	if old!=season():
		s.seed[0]+=2;announce("Nova estação. As sementes guardadas foram trocadas.")
	for q in s.soil.keys():
		var a=s.soil[q]
		if a[2]:a[1]+=1
		if old!=season() and a[1]<DAYS[a[0]]:s.soil.erase(q)
		else:a[2]=s.rain
	if s.fed:s.eggs+=s.hens
	s.fed=false;s.on=[];s.dirty=0
	for j in s.staff:
		var wage=COSTS[j]+int(flag(5))
		if s.cash>=wage:s.cash-=wage;s.on.append(j)
		else:announce(N[EMP[j]][0]+" sem turno por falta de saldo.")
	for j in [2,0,1,7,3,5]:
		if j in s.on:run_job(j)
	for i in 4:
		s.queues[i]=[]
		if 4 not in s.on:s.opened[i]=false
	s.income=0;s.ads=maxi(0,s.ads-1);beds.clear()
	for p in g.party:
		if s.up:p.food=maxf(p.food,75);p.hp=g.hpmax(p);p.mp=80
		g.note(p,"Dia %d • "%s.day+s.paper,4)
func flag(a):return s.votes.size()>a and s.votes[a]==0
func item(t):return ITEMS[t][s.display[t]]
func value(t):
	var base=[12,34,16,73][t] if s.display[t] else [13,46,19,63][t]
	return roundi(base*[.78,1.,1.28][s.prices[t]])+int(flag(1))*2+int(s.end==1)*3+int(s.end==3 and t==3)*7
func serve(t):
	var q=s.queues[t]
	if not q:return "Sem fila."
	var k=item(t)
	if s.bag[k]<=0:return "Falta "+GOODS[k]+"."
	if t==1 and s.dirty>=3:return "Limpe as mesas."
	var visitor=q.pop_front()
	var limit=visitor[1]
	if s.prices[t]>limit:
		rep(-2);return visitor[0]+" achou caro."
	s.bag[k]-=1;s.sales+=1
	var v=value(t)
	s.cash+=v;s.income+=v;rep(2 if s.prices[t]==0 else 1)
	if t==1:s.dirty+=1
	mark("serviço");mark("produção")
	return visitor[0]+" comprou • +"+str(v)
func trade():
	for t in 4:
		if not s.opened[t]:continue
		var q=s.queues[t]
		if q and s.time-q[0][2]>=100:q.pop_front();rep(-1)
		var chance=.24+.12*int(t!=0 and s.day%4==1)+.10*int(flag(2))+s.pop*.004+.2*int(s.ads>0)+.06*int(s.side==0)+.08*int(flag(0))+.08*int(s.end==0)
		if hour()>=19 and not flag(5):chance*=.5
		if t==1 and hour() in [12,13,18,19]:chance+=.22
		if t==3 and g.progress>0:chance+=.08
		if q.size()<4 and g.rng.randf()<chance:
			q.append([["Cris","Dina","Artur","Isa","Flor","Ari"][g.rng.randi_range(0,5)],g.rng.randi_range(0,3),s.time])
		if 6 in s.on:s.dirty=0
		if 4 in s.on and q:serve(t)
func tick(dt):
	if not s.own:return
	var before=int(s.time/30)
	s.time+=dt*3
	if s.time>=1380:dawn()
	elif int(s.time/30)!=before:
		if int(s.time/30)%4==0:social()
		trade()
	for i in 12:navigate(i,dt)
func status():
	if s.end>=0:return Book.ENDS[s.end][0]
	return "%02d / 32   "%(s.step+1)+Book.Q[s.step][0]
const WITNESS=[-1,4,1,-1,2,3,7,-1,6,1,7,-1,5,0,4,-1,11,9,10,-1,10,7,2,-1,4,1,3,-1,10,0,1,-1]
const EVIDENCE=["cristais de sal","eixo da carroça","metal do sino","escala dos faróis","carroças","lanternas","reguladores","última carga"]
func evidence():return s.step%4==2 and not s.met.has(s.step)
func contribute(p,i):
	var a=s.step/4
	if not evidence():return
	if i==0:
		if not consume(p,0,2+a):return
	elif i==1:
		if not consume(p,4,2+a):return
	elif i==2:
		if not pay(p,40+25*a):return
	elif i==3 and g.progress<a+1:
		g.note(p,"São necessários %d selos."%(a+1));return
	s.met[s.step]=true
	mark("serviço");rep(2)
	announce("Contribuição • "+EVIDENCE[a])
	g.note(p,"Material registrado pela assembleia.")
	p.cursor=0
func goal():
	if s.end>=0:return Book.ENDS[s.end][1]
	if not s.own:return "Compre a fazenda no cartório."
	var a=s.step/4
	var kind=Book.Q[s.step][1]
	var need=1+a*2
	if s.day<1+28*a:return "Próxima leitura do rio em %d dias"%(1+28*a-s.day)
	var witness=WITNESS[s.step]
	if witness>=0 and not s.met.has("w"+str(s.step)):
		return "Ouça "+N[witness][0]+"  •  agora em "+AREA[npm[witness]]+" "+str(g.tile(np[witness]))
	if s.step%4==3:
		var count=s.days.keys().filter(func(day):return day>=1+28*a).size()
		if count<5:return "Dias de trabalho no ciclo do rio • %d / 5"%count
	if s.step%4==3 and s.facts.get("serviço",0)+g.progress*3<2*(a+1):return "Ajude no cais, venda ou complete selos • %d / %d"%[s.facts.get("serviço",0)+g.progress*3,2*(a+1)]
	if s.days.size()<s.step*2:return "Dias ativos • %d / %d   (trabalhe ou converse)"%[s.days.size(),s.step*2]
	if kind=="conversa" and s.facts.get(kind,0)<need:return "Conversas • %d / %d"%[s.facts.get(kind,0),need]
	if kind in ["produção","serviço"] and s.facts.get(kind,0)<need:return "Produza ou venda • %d / %d"%[s.facts.get(kind,0),need]
	return ""
func advance(p,opt):
	if s.end>=0 or goal()!="" or evidence():return
	if s.step%4==3:
		vote[p.id]=opt
		if g.alive==2 and vote.get(1-p.id,-1)!=opt:g.note(p,"O outro jogador precisa concordar.");return
		vote.clear();s.votes.append(opt);s.results.append(Book.OPTIONS[s.step/4][opt*2+1])
		if s.step==31:
			s.end=opt*2+int(s.votes.slice(0,7).count(0)<4)
			announce(["Os independentes puxaram a fila de barcos.","Dora garantiu o abastecimento no fiado.","Gaspar cedeu a frota à Rua Baixa."][s.side])
		var who=[1,5,6,0,9,10,11,1][s.step/4]
		for traveler in g.party:care(traveler,who,5 if opt==0 else -2)
		if opt==0:rep(3)
		else:s.cash+=30
		announce(Book.OPTIONS[s.step/4][opt*2])
		if s.step==15 and opt==0:s.cash+=35
		if s.step==27 and opt==1:s.bag[0]+=9
	s.step+=1;rep(3);s.cash+=16 if s.step>1 else 0
	show(p,"chapter")
func area(i):return int(i>=6 and i<=9)
func ground(q,m):
	var rows=Land.GRID[m]
	if q.y<0 or q.x<0 or q.y>=rows.size() or q.x>=rows[0].length():return "#"
	if m and s.cleared.has(q):return "."
	return rows[q.y][q.x]
func blocked(q,m):return ground(q,m) in ["#","b","~"]
func near(p):
	if g.tile(p.street).distance_to(GATE[p.zoneid])<=2.4:return ["gate",0]
	var k=-1;var best=42.
	for i in ST.size():
		if area(i)!=p.zoneid:continue
		var dist=g.pos(ST[i]).distance_to(p.street)
		if dist<best:k=i;best=dist
	if k>=0:return ["site",k]
	return ["npc",closest(p)]
func closest(p):
	var j=-1;var best=53.
	for i in 12:
		if npm[i]!=p.zoneid:continue
		var r=np[i].distance_to(p.street)
		if r<best:best=r;j=i
	return j
func remember(p):
	s["loc"+str(p.uid)]=p.street
	s["area"+str(p.uid)]=p.zoneid
func cross(p):
	if s.own and p.fade<=0:
		p.fade=FADE;p.moving=false;p.dig=0.;passage.erase(p.id)
func tool_name(slot):
	return CROP[season()*2+slot-Kit.FIRST] if slot in [Kit.FIRST,Kit.SECOND] else TOOLS[slot]

func select_tool(p,slot):
	if p.fade>0. or p.menu:return
	p.tool=posmod(slot,TOOLS.size())
	s["kit"+str(p.uid)]=p.tool
	g.note(p,tool_name(p.tool),.65)
	g.sound(7)

# O mesmo resultado alimenta a dica e a execução. A consulta nunca altera o solo.
func need(p):
	if not p.zoneid or not s.own:return -1
	return action_at(g.tile(p.street)+p.dir,p.tool)

func action_at(q,tool):
	var terrain=ground(q,1)
	if terrain=="b":return CLEAR_TOOL[shrub[q]]
	if terrain!=".":return -1
	if not s.tilled.has(q):return Kit.HOE
	if not s.soil.has(q):return Kit.FIRST if tool!=Kit.SECOND else Kit.SECOND
	var a=s.soil[q]
	if a[1]>=DAYS[a[0]]:return Kit.BASKET
	return -2 if a[2] else Kit.CAN

func work(p):
	if p.dig>0. or p.menu or p.fade>0. or not s.own:return
	var q=g.tile(p.street)+p.dir
	var action=need(p)
	if action<0:
		g.note(p,"Já está regado." if action==-2 else "Use as ferramentas na terra da fazenda.",1.6)
		return
	if p.tool!=action:
		g.note(p,"Escolha um pacote de sementes." if action==Kit.FIRST else "Use "+tool_name(action).to_lower()+" aqui.",1.4)
		return
	if action in [Kit.FIRST,Kit.SECOND] and s.seed[action-Kit.FIRST]<=0:
		g.note(p,"Sem sementes de "+tool_name(action).to_lower()+".",1.4)
		return
	p.stroke=action;p.reach=p.dir;p.impact=g.pos(q);p.dig=Motion.DURATION[action]
	p.moving=false;p.landed=false;p.action_day=s.day
	p.packet=action if action<5 else 5 if action==Kit.BASKET else 6+season()*2+action-Kit.FIRST
	p.fruit=s.soil[q][0] if action==Kit.BASKET else 0

# As duas câmeras apenas desenham. A simulação decide uma única vez no impacto.
func advance_work(p,dt):
	if p.dig<=0.:return
	var action=p.stroke
	var contact=Motion.DURATION[action]*(1.-Motion.CONTACT[action])
	var old=p.dig
	p.dig=maxf(0.,old-dt)
	if old<=contact or p.dig>contact:return
	var q=g.tile(p.impact)
	if not s.up or not p.zoneid or s.day!=p.action_day or g.tile(p.street)+p.reach!=q or action_at(q,action)!=action:
		p.dig=0.;return
	if action<=Kit.SICKLE:
		var k=shrub[q]
		s.cleared[q]=true
		if g.effects:breeze.scatter(g.pos(q),k,g.clock)
		paths[1].set_point_solid(q,false)
		if action==Kit.AXE:
			var wood=3 if k<=2 else 1
			s.bag[5]+=wood
			g.note(p,"Madeira +"+str(wood),1.2)
		elif action==Kit.PICK:
			g.add(p,"rock")
			g.note(p,"Pedra +1  ·  Mochila do Lume",1.5)
		else:p.nt=0.
	elif action==Kit.HOE:
		s.tilled[q]=true
		p.nt=0.
	else:
		var count=s.bag[0]
		if not plot(q,action):
			g.note(p,"Sem sementes de "+tool_name(action).to_lower()+".",1.4)
			return
		p.nt=0.
		if action==Kit.BASKET:g.note(p,"Cestas +"+str(s.bag[0]-count),1.3)
	p.landed=true
	g.sound([0,1,4,0,7,7,7,3][action])

func show(p,page,id=-1):
	p.moving=false
	if page in ["npc","favor","gift"] and id>=0 and npm[id]==p.zoneid:
		gait[id].face=p.street-np[id];gait[id].moving=false;gait[id].wave=0.
	p.menu=90;p.pageid=page;p.place=id;p.cursor=0
func close(p):
	vote.erase(p.id)
	p.menu=0;p.pageid="";beds.erase(p.id);passage.erase(p.id)
func travel(p):
	if not s.own:return
	passage[p.id]=true
	if passage.size()<g.alive:
		for a in g.party:
			if s.up:g.note(a,"Viagem em dupla • confirme no Lume ou com Tab / Y.",5)
			elif a.id==p.id:g.note(a,"Aguardando a confirmação de J"+str(2-a.id)+".",5)
			else:g.note(a,"Voltar à fazenda? Confirme no portal ou use "+("V" if g.devices[a.id]<0 else "LB + RB")+".",8)
		return
	s.up=not s.up;passage.clear();beds.clear()
	for a in g.party:
		close(a);a.ifr=3;a.act={};a.swing=0;a.line=null
		a.fade=0.;a.nt=0.;a.dig=0.;a.moving=false
		if s.up:
			a.zoneid=1;a.street=g.pos(ST[9]+Vector2i(a.id,2));a.dir=Vector2i.DOWN;remember(a)
			g.note(a,"Fazenda Volta do Rio",2)
		else:
			a.front=Vector2i.UP;a.target=g.tile(a.x)+a.front
			g.note(a,"Use o portal para voltar à fazenda. Atalho  "+("V" if g.devices[a.id]<0 else "LB + RB"),4)
	g.sound(3)
	g.save_game()
func step(p,dev,dt):
	p.nt-=dt;advance_work(p,dt)
	if p.fade>0.:
		var old=p.fade
		p.fade=maxf(0.,old-dt)
		if old>FADE*.5 and p.fade<=FADE*.5:
			p.zoneid=1-p.zoneid
			p.dir=Vector2i.LEFT if p.zoneid else Vector2i.RIGHT
			p.street=g.pos(GATE[p.zoneid]+p.dir*4)
			remember(p)
			var guide="LB/RB   Escolher     X   Usar" if dev>=0 else "1–8 ou Q/R   Escolher     F   Usar"
			g.note(p,"Volta do Rio   ·   "+guide if p.zoneid else "Porto de Cima",4)
		return
	if p.menu or p.dig>Motion.DURATION[p.stroke]*.18:
		p.moving=false;return
	var v=g.stick(dev,0) if dev>=0 else Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if dev<0:v=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
	p.moving=v.length()>.15
	if p.moving:
		var start=p.street
		p.dir=Vector2i(Vector2.from_angle(round(v.angle()/(PI/4))*PI/4).round())
		for delta in [Vector2(v.x,0),Vector2(0,v.y)]:
			var dest=p.street+delta*dt*86
			if not blocked(g.tile(dest),p.zoneid):p.street=dest
		var walked=start.distance_to(p.street)
		p.moving=walked>.001
		if p.moving:
			p.dig=0.
			p.stride=fposmod(p.stride+walked,32.)
		var offset=g.tile(p.street)-GATE[p.zoneid]
		if offset.x==0 and abs(offset.y)<=1:cross(p)
	remember(p)
func stock():
	return "Cestas %d   Ovos %d   Sopas %d   Lâminas %d   Minério %d   Madeira %d"%s.bag.slice(0,6)
func shift(i):
	return "%s • %d c/dia • %s"%[N[EMP[i]][0],COSTS[i]+int(flag(5)),WORK[i]]
func open_store(i):
	return (i==1 and s.day%7!=3 and hour() in range(8,18)) or (i==2 and hour() in range(7,22))
func line_for(p,j):
	if relation(p,j)>=18 and s.day%2==1:return N[j][3].split(". ")[0]+". "+["Cuide de quem assina com você.","Já confio em você para levar a chave.","Já apaguei seu nome do livro.","Meu violino ainda está no penhor.","Eu te levo no próximo barco.","Guardei uma coluna para você.","Hoje ponho mais um lugar na mesa.","Posso confiar em você na fundição.","Levo seu nome na próxima viagem.","Deixa eu medir tua porta um dia.","Com você eu consigo parar um minuto.","Nem sempre eu tive tanta coragem."][j]
	if j in [2,3] and s.side!=0:return "Tenho um preço de amigo para você." if s.side==j else "Trouxe a tabela do vizinho para me provocar?"
	if s.rain and season()==3:
		return ["A praça amanheceu branca. Você viu as pegadas?","Hoje o cais ficou quieto. Até os barcos parecem dormir.","Vou tirar a neve das caixas antes da próxima entrega.","A lenha está seca. Entre e se aqueça.","O rio continua correndo debaixo da névoa.","Leve a Gazeta por dentro do casaco!","Dia de caldo grosso.","O calor da forja derreteu a neve do telhado.","Cuidado com a geada na ponte.","Os flocos cobriram as minhas pegadas.","Deixei as sementes junto ao fogão.","Lá embaixo nunca nevava."][j]
	if s.rain:return ["A tinta vai borrar. Espere a chuva passar.","Barco molhado por dentro dá azar.","O frete da farinha dobrou com a chuva.","Hoje o meu telhado vale ouro.","Faz tempo que o rio não canta assim.","Salve os jornais de baixo!","Dia de caldo grosso.","Chuva no metal quente me dá arrepios.","Não vá descalço para a doca.","O assoalho da sua casa rangeu?","Hoje não vou pegar a barca tarde.","Toda chuva me devolve aquela noite."][j]
	if s.day%2==0:return N[j][3].split(". ")[0]+"."
	return N[j][4]
func tab(p):
	var id=p.place
	var a=[]
	match p.pageid:
		"paper":
			return ["Classificados   /   Porto de Cima","Vende-se a Fazenda Volta do Rio. Terra preta, casa de telha, mina d’água. 240 coroas. Tratar no Mercado das Duas Pontes. Aceita-se gente sem experiência.\n\nVocê chega com 300 coroas. Uma canoa atravessa o mercado. Todos levantam os pés ao mesmo tempo.",["Conhecer o centro comercial","Ir ao balcão de Benta"]]
		"kit":
			var hints=["Árvores, galhos e tocos","Pedras soltas","Mato alto","Abrir um canteiro na terra","Molhar as mudas em dias secos","Semear em terra preparada","Semear em terra preparada","Recolher cultivos maduros"]
			for i in TOOLS.size():
				var n="  ×"+str(s.seed[i-Kit.FIRST]) if i in [Kit.FIRST,Kit.SECOND] else ""
				a.append(tool_name(i)+n+"   ·   "+hints[i])
			var guide="LB e RB trocam a ferramenta. X usa na casa à frente. A interage." if g.devices[p.id]>=0 else "Escolha com 1–8, Q/R ou a roda. Use F à frente ou clique ao lado. E interage."
			return ["Ferramentas da fazenda",guide,a]
		"book":
			a=["História • "+status(),"Mapa e caminhos","Moradores e vínculos","Gazeta • "+s.paper,"Estoque e receitas","Equipe e diárias","Dormir até as 6h","Arquivo de decisões","Ferramentas da fazenda"]
			if not s.own:a=["Ler o anúncio","Mapa e caminhos","Moradores e vínculos"]
			if passage.size() and s.up:a.append("Aceitar viagem ao Lume")
			return ["Caderno de Porto de Cima",stock()+"\n"+goal(),a]
		"map":
			for j in ST.size():a.append(SITE[j]+"   •   "+AREA[area(j)]+"   "+str(ST[j].x)+", "+str(ST[j].y))
			return ["Destinos • "+AREA[p.zoneid]+" "+str(g.tile(p.street)),"Saída para a fazenda a oeste (3, 32). Volte a leste (80, 26). Pontes nas linhas 24 e 48. Equipe a ferramenta e use F ou X na casa à frente.",a]
		"log":return ["Gazeta das Duas Pontes",bulletin()+"\n"+s.paper+"\n"+("Casa Fio" if s.promo==1 else "Barlavento")+" oferece sementes em promoção.",s.log if s.log else ["Sem notícias ainda."]]
		"decisions":return ["Atas de Porto de Cima","Votos dos moradores  •  "+str(s.votes.slice(0,7).count(0))+" / 7",s.results if s.results else ["Nenhuma decisão registrada."]]
		"chapter":
			if s.end>=0:return [Book.ENDS[s.end][0],Book.ENDS[s.end][2]+"\nNo domingo seguinte, o jornal anuncia a casa vizinha. Você leva os ovos.",["Continuar a vida na vila"]]
			var m=s.step;var q=Book.Q[m];var o=Book.OPTIONS[m/4]
			a=[o[0],o[2]] if m%4==3 else ["Registrar episódio   •   +16 coroas"]
			if goal()!="":a=[goal()]
			elif evidence():
				var h=m/4
				a=["Entregar %d cestas • "%(h+2)+EVIDENCE[h],"Entregar %d minérios"%(h+2),"Pagar equipe • %d coroas"%(40+h*25),"Usar carta do farol • %d selos"%(h+1)]
			return [Book.ACT[m/4],status()+"\n"+q[2]+("\nCada pessoa vota. É preciso concordar." if g.alive==2 and m%4==3 else ""),a]
		"people":
			for i in 12:a.append("%s   •   %d   •   %s"%[N[i][0],relation(p,i),npcstatus(i)])
			return ["Vizinhança","Veja a ficha de um morador. Use E ou A para conversar. Perto de uma porta, use X no teclado ou B no controle.",a]
		"bio":return [N[id][0]+" • "+N[id][1],N[id][3]+"\nAgora em "+AREA[npm[id]]+" "+str(g.tile(np[id]))+"  •  Prefere "+N[id][5]+".",["Voltar à lista"]]
		"npc":
			a=["Conversar","Oferecer presente","Favor • "+N[id][2]+"   /   "+N[id][5] if id not in s.fav else "Favor entregue","Convidar para namorar • 30 de afeto","Terminar namoro"]
			return [N[id][0]+"   •   "+str(relation(p,id))+" de afeto",npcstatus(id)+"\n"+line_for(p,id)+"\n"+("Já nos falamos hoje." if s.talk.get(uid(p,id),0)==s.day else N[id][1]),a]
		"favor":
			return [N[id][2],N[id][3]+"\nPrecisa de 1 "+N[id][5]+".",["Entrega particular • 22 coroas e mais afeto","Mutirão público • 10 coroas e mais fama"]]
		"gift":
			for j in 6:a.append("%s   ×%d"%[GOODS[j],s.bag[j]])
			return ["Presente para "+N[id][0],"Um gesto por dia. A ficha da pessoa dá uma pista.",a]
		"staff":
			for j in 8:a.append(("− " if j in s.staff else "+ ")+shift(j))
			return ["Contratar ou dispensar","Cobrança ao amanhecer. Sem saldo, a pessoa folga. Insumos saem do estoque.\nEm serviço hoje • "+str(s.on.size()),a]
		"stock":return ["Despensa e oficina",stock()+"\nSementes • "+CROP[season()*2]+" ×"+str(s.seed[0])+"   "+CROP[season()*2+1]+" ×"+str(s.seed[1]),["Sopa • 1 cesta + 1 ovo","Lâmina • 2 minérios + 1 madeira","Transferir 1 minério do Lume","Transferir 1 madeira do Lume","Trocar moedas do Lume • "+str(g.quantity(p,"coin"))+" × 3 coroas","Levar sopa como ensopado ao Lume","Suco • 2 cestas   /   estoque "+str(s.bag[6]),"Broquel • 2 minérios + 2 madeiras   /   estoque "+str(s.bag[7])]]
		"sleep":return ["Descanso","O dia termina às 23h. Canteiros regados crescem à noite. Ao mudar de estação, colha antes de perder as mudas. Em dupla os dois devem confirmar.",["Confirmar descanso","Continuar o dia"]]
		"site":
			if id==0:
				if not s.own:return ["Benta   /   Escritura 14-B","“A cláusula exige conservar livre a passagem da água.” Você pergunta se há enchente. Benta sopra a tinta. “Aqui em cima, nunca.”\nO preço inclui a casa e a chave de bronze.",["Comprar a fazenda • 240 coroas","Pensar um pouco"]]
				for j in range(1,4):a.append(SITE[SHOP[j]]+("   •   adquirido" if s.shops[j] else "   •   "+str(COST[j])+" coroas"))
				return ["Cartório   /   8h–18h","Compre até três pontos no centro. Cada vitrine tem seus próprios clientes.",a]
			if not s.own:return ["Mercado das Duas Pontes","O cartório fica na fachada azul no centro, em 30, 24. Fale com Benta para comprar a fazenda.",["Fechar"]]
			if id in [1,2]:
				var h="8h–18h • fecha no 3º dia da semana" if id==1 else "7h–22h • todos os dias"
				if not open_store(id):return [SITE[id]+"   /   fechado",h,["Fechar"]]
				for l in 2:a.append("%s • %d dias • %d coroas"%[CROP[season()*2+l],DAYS[season()*2+l],price(id)+l])
				return [SITE[id]+"   /   "+h,("“Cupom não enche panela.”" if id==1 else "“Fiado também tem juros, só muda o nome.”")+"\n"+s.paper,a+["Madeira • %d coroas"%(2 if s.day%4==2 and id==1 else 4),"Minério • 14 coroas","Vender cesta • %d coroas"%(10+3*int(id==s.side)),"Vender minério • %d coroas"%(8+4*int(id==2 and s.side==2)),"Apoiar esta loja","Permanecer independente"]]
			if id==6:return ["Volta do Rio","“Se for plantar por cima, não plante árvores. A última raiz entrou pela minha janela.” Mina estende uma caixa de ovos pelo alçapão.",["Dormir","Estoque e receitas","Contratar equipe","Recolher madeira no bosque • uma vez por dia"]]
			if id==8:return ["Galinheiro • %d aves"%s.hens,"Cada cesta alimenta o bando por um dia. Cada ave alimentada produz um ovo pela manhã.",["Comprar galinha • 42 coroas","Alimentar o bando • 1 cesta","Recolher ovos • "+str(s.eggs)]]
			if id==9:return ["Descida ao Lume","Leve luz. Para subir, escolha Voltar à fazenda no portal. Atalho: V ou LB + RB. Em dupla, os dois confirmam a travessia. O tempo da vila continua passando.",["Descer ao farol","Voltar"]]
			if id==10:return ["Gazeta • "+str(s.pop)+" de fama",s.paper,["Anunciar • 18 coroas por 3 dias","Ver notícias","Trabalhar no cais • 10 coroas por dia"]]
			var t=SHOP.find(id)
			if not s.shops[t]:return [SITE[id],"Construa com seis madeiras e 20 coroas." if t==0 else "Compre este imóvel no cartório.",["Construir banca" if t==0 else "Fechar"]]
			var line=s.queues[t]
			return [SITE[id]+" • "+("Aberto" if s.opened[t] else "Fechado"),"Estoque de %s • %d    Fila • %d    Vendas hoje • %d\n%s"%[CATALOG[t][s.display[t]],s.bag[item(t)],line.size(),s.income,"Esperando • "+line[0][0] if line else "Sem clientes agora."],["Fechar expediente" if s.opened[t] else "Abrir expediente","Atender • "+str(value(t))+" coroas","Trocar preço • "+["Oferta","Normal","Alto"][s.prices[t]],"Estoque e receitas","Anunciar • 18 coroas","Limpar mesas • "+str(s.dirty) if t==1 else "Contratar funcionários","Trocar para "+CATALOG[t][1-s.display[t]]]]
	return ["","",["Voltar"]]
func sell(k,v):
	s.bag[k]-=1;s.cash+=v;s.income+=v;s.sales+=1;mark("serviço");mark("produção")
func ad(p):
	if pay(p,18):s.ads=3;rep(3);g.note(p,"Anúncio publicado.")
func choice(p):
	var i=p.cursor;var j=p.place;var k=uid(p,j)
	match p.pageid:
		"paper":
			if i==1:show(p,"site",0)
			else:close(p)
		"book":
			if passage and i==tab(p)[2].size()-1:travel(p)
			elif i==8:show(p,"kit");p.cursor=p.tool
			else:show(p,["chapter" if s.own else "paper","map","people","log","stock","staff","sleep","decisions"][i])
		"kit":close(p);select_tool(p,i)
		"people":show(p,"bio",i)
		"bio":show(p,"people")
		"map":p.route=i;close(p)
		"chapter":
			if s.end>=0:close(p)
			elif goal()=="" and evidence():contribute(p,i)
			else:advance(p,i)
		"sleep":
			if i:close(p);return
			beds[p.id]=1
			if beds.size()==g.alive:
				for b in g.party:close(b)
				dawn();g.save_game()
			else:g.note(p,"Aguardando o descanso da dupla.")
		"npc":
			if i==0:
				if s.talk.get(k,0)!=s.day:
					s.talk[k]=s.day;care(p,j,2);rep(1);mark("conversa")
				if s.step<32 and WITNESS[s.step]==j and not s.met.has("w"+str(s.step)):
					s.met["w"+str(s.step)]=true
					g.note(p,"Testemunho de "+N[j][0]+" registrado no caderno.",4)
					announce(N[j][0]+" • "+Book.Q[s.step][0])
				else:g.note(p,line_for(p,j),4)
			if i==1:show(p,"gift",j)
			if i==2 and j not in s.fav:show(p,"favor",j)
			if i==3:
				if relation(p,j)<30 or s.dates.has(j) or p.uid in s.born.values():g.note(p,"Não posso aceitar agora.")
				else:s.dates[j]=str(p.label);s.born[j]=p.uid;announce(N[j][0]+" e "+p.label+" estão namorando.")
			if i==4 and s.born.get(j,-1)==p.uid:s.dates.erase(j);s.born.erase(j);care(p,j,-12);rep(-2)
		"favor":
			if j not in s.fav and consume(p,GOODS.find(N[j][5])):
				s.fav.append(j);care(p,j,10 if not i else 5);s.cash+=22 if not i else 10
				rep(3 if not i else 8);mark("serviço");announce(N[j][0]+(" recebeu ajuda em casa." if not i else " reuniu a rua."))
				if i:
					for other in 12:
						if other!=j and npm[other]==npm[j] and np[other].distance_to(np[j])<96:
							var link=pair(j,other);s.pairs[link]=s.pairs.get(link,0)+3
				show(p,"npc",j);g.note(p,"Favor entregue!")
		"gift":
			if s.gifts.get(k,0)==s.day:g.note(p,"Já recebeu um presente hoje.");return
			if consume(p,i):
				s.gifts[k]=s.day
				var v=8 if GOODS[i]==N[j][5] else -3 if i==(j+1)%6 else 2
				care(p,j,v);rep(signi(v));g.note(p,"Adorei!" if v==8 else "Não gosto disso." if v<0 else "Obrigado!");show(p,"npc",j)
		"staff":
			if i in s.staff:s.staff.erase(i);s.on.erase(i)
			else:s.staff.append(i);g.note(p,"Primeiro turno amanhã.")
		"stock":
			if i==0:g.note(p,"Sopa pronta." if cook() else "Faltam ingredientes.")
			if i==1:g.note(p,"Lâmina pronta." if forge() else "Faltam materiais.")
			if i==2 or i==3:
				var keys=["log"] if i==3 else ["ore0","ore1","ore2","ore3","ore4","ore5","ore6","ore7","ore8"]
				for key in keys:
					if g.quantity(p,key)>0:g.add(p,key,-1);s.bag[i+2]+=1;mark("produção");return
				g.note(p,"Nada disponível na mochila.")
			if i==4:
				var n=g.quantity(p,"coin")
				if n>0:g.add(p,"coin",-n);s.cash+=n*3;mark("serviço");mark("produção")
			if i==5 and consume(p,2):g.add(p,"meat")
			if i in [6,7]:g.note(p,"Pronto!" if alt(1 if i==6 else 3) else "Faltam materiais.")
		"site":
			if j==0:
				if not s.own:
					if i==0 and pay(p,240):
						s.own=true;mark("compra");advance(p,0);p.route=6
						for other in g.party:close(other);other.route=6;g.note(other,"Siga a estrada a oeste até a fazenda • M / View.",5)
					else:close(p)
				elif hour()<8 or hour()>=18:g.note(p,"O cartório abre das 8h às 18h.")
				elif not s.shops[i+1] and pay(p,COST[i+1]):s.shops[i+1]=true;rep(4);g.note(p,"Imóvel adquirido.")
				return
			if not s.own:close(p);return
			if j in [1,2]:
				if not open_store(j):close(p);return
				if i<2 and pay(p,price(j)+i):s.seed[i]+=1;g.note(p,"Sementes • "+str(s.seed[i]))
				if i in [2,3] and pay(p,(2 if s.day%4==2 and j==1 else 4) if i==2 else 14):s.bag[7-i]+=1
				if i in [4,5]:
					var id=0 if i==4 else 4
					if s.bag[id]:sell(id,10+3*int(j==s.side) if i==4 else 8+4*int(j==2 and s.side==2))
					else:g.note(p,"Sem estoque.")
				if i>=6:
					var prev=s.side
					s.side=j if i==6 else 0
					if s.side!=prev and s.used.get("pact",0)!=s.day:
						s.used.pact=s.day
						for player in g.party:
							if s.side:care(player,s.side+1,3);care(player,4-s.side,-2)
						announce("Pacto comercial • "+(SITE[s.side] if s.side else "independente"))
					g.note(p,"Apoio • "+(SITE[s.side] if s.side else "independente"))
			elif j==6:
				if i<3:show(p,["sleep","stock","staff"][i])
				elif s.used.get("wood",0)!=s.day:s.bag[5]+=3;s.used.wood=s.day;mark("produção");g.note(p,"+3 madeiras")
				else:g.note(p,"Volte amanhã.")
			elif j==8:
				if i==0 and pay(p,42):s.hens+=1
				if i==1 and s.hens and not s.fed and consume(p,0):s.fed=true;g.note(p,"Bando alimentado.")
				if i==2 and s.eggs:s.bag[1]+=s.eggs;s.eggs=0;mark("produção")
			elif j==9:
				if i==0:travel(p)
				else:close(p)
			elif j==10:
				if i==0:ad(p)
				if i==1:show(p,"log")
				if i==2 and s.used.get("doc",0)!=s.day:s.cash+=10;s.used.doc=s.day;mark("serviço");g.note(p,"+10 coroas")
			else:
				var t=SHOP.find(j)
				if not s.shops[t]:
					if t==0 and s.bag[5]>=6 and pay(p,20):s.shops[0]=true;s.bag[5]-=6
					else:close(p)
					return
				match i:
					0:
						s.opened[t]=not s.opened[t]
						if not s.opened[t]:rep(-s.queues[t].size());s.queues[t]=[]
					1:g.note(p,serve(t))
					2:s.prices[t]=(s.prices[t]+1)%3
					3:show(p,"stock")
					4:ad(p)
					6:
						s.display[t]=1-s.display[t]
					5:
						if t==1:s.dirty=0
						else:show(p,"staff")
		_:close(p)
func input(p,key):
	if p.fade>0:return
	if p.menu:
		var n=tab(p)[2].size()
		if key in ["up","left","prev"]:p.cursor=posmod(p.cursor-1,n)
		if key in ["down","right","next"]:p.cursor=posmod(p.cursor+1,n)
		if key=="use":p.cursor=clampi(p.cursor,0,n-1);choice(p)
		if key in ["back","menu","pause","bag","map","help"]:close(p)
		return
	match key:
		"pause":g.scene="pause";g.pause_idx=0
		"menu","bag":show(p,"book")
		"help":show(p,"kit");p.cursor=p.tool
		"map":show(p,"map");p.cursor=p.route
		"talents":show(p,"people")
		"prev","eat":select_tool(p,p.tool-1)
		"next","home":select_tool(p,p.tool+1)
		"hit","light":work(p)
		"back","talk":
			var who=closest(p)
			if who>=0 and s.own:show(p,"npc",who)
		"use":
			var a=near(p)
			if not s.own:show(p,"site",0);return
			if a[0]=="site":show(p,"site",a[1])
			elif a[0]=="gate":cross(p)
			elif a[1]>=0:show(p,"npc",a[1])
			else:g.note(p,"Ferramenta  •  "+("X" if g.devices[p.id]>=0 else "F ou clique esquerdo"),1.4)
