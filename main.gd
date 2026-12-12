extends Node3D
class Pl:
	var t=0;var i=0;var gk=false;var x=0.0;var z=0.0;var vx=0.0;var vz=0.0;var face=0.0;var ph=0.0;var vs=0.0
	var sl=-1.0;var kt=-1.0;var ce=0.0;var cool=0.0;var dr=0.0;var tk=0.0;var thk=0.0;var hold=0.0;var hx=0.0;var hz=0.0
	var root:Node3D;var rig:Node3D;var tor:Node3D;var hd:Node3D;var th=[];var kn=[];var ar=[];var el=[];var cur={};var lx=0.0;var lz=0.0
const KC=[[Color(.12,.37,.84),Color(.12,.72,.36)],[Color(.84,.16,.16),Color(.96,.64,.1)]]
const SK=[Color(.94,.79,.65),Color(.85,.64,.49),Color(.72,.49,.33),Color(.54,.35,.23),Color(.37,.23,.15)]
const HR=[Color(.1,.1,.12),Color(.23,.14,.08),Color(.42,.29,.17),Color(.79,.64,.29),Color(.16,.16,.18)]
const BT=[Color(.16,.36,.84),Color(.08,.09,.1),Color(.95,.95,.95),Color(.95,.64,.11),Color(.13,.66,.4)]
const HOME=[[.02,0],[.2,-18],[.2,0],[.2,18],[.4,-12],[.4,12],[.58,0]]
const BTN={"PASSE":[Vector2(-250,-70),50],"REMATE":[Vector2(-110,-90),62],"DRIBLE":[Vector2(-90,-230),48],"CARRINHO":[Vector2(-230,-195),48],"SPRINT":[Vector2(-360,-110),48]}
var SPH:SphereMesh;var CYL:CylinderMesh;var BOX:BoxMesh;var mats={}
var P=[];var b={};var ctrl:Pl;var cam:Camera3D;var hud:Control;var ballnode:Node3D
var ix=0.0;var iz=0.0;var spr=false;var act={};var paused=false;var state="play";var T=0.0;var gt=0.0;var sc=0;var score=[0,0];var clk=0.0
var cx=0.0;var cz=0.0;var evtxt="";var evt=0.0;var cin=0.0;var sway=0.0;var nets=[]
var stick_i=-1;var sbase=Vector2.ZERO;var spos=Vector2.ZERO;var bidx={}

func h(a,bb): return sqrt(a*a+bb*bb)
func sm(a,bb,v):
	var x=clampf((v-a)/(bb-a),0.0,1.0)
	return x*x*(3-2*x)
func mat(c:Color,a:float=1.0)->StandardMaterial3D:
	var k=c.to_html()+str(a)
	if not mats.has(k):
		var m=StandardMaterial3D.new();m.albedo_color=Color(c.r,c.g,c.b,a);m.roughness=.8
		if a<1.0: m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mats[k]=m
	return mats[k]
func mi(par:Node,mesh:Mesh,c:Color,pos:Vector3,sc3:Vector3,a:float=1.0)->MeshInstance3D:
	var m=MeshInstance3D.new();m.mesh=mesh;m.material_override=mat(c,a);m.position=pos;m.scale=sc3;par.add_child(m);return m
func sp(par,c,pos,rx,ry,rz): return mi(par,SPH,c,pos,Vector3(rx*2,ry*2,rz*2))
func cy(par,c,pos,r,l): return mi(par,CYL,c,pos,Vector3(r*2,l,r*2))
func bx(par,c,pos,sx,sy,sz,a:float=1.0): return mi(par,BOX,c,pos,Vector3(sx,sy,sz),a)
func line(x1,z1,x2,z2,w=.14):
	var m=bx(self,Color.WHITE,Vector3((x1+x2)/2,.015,(z1+z2)/2),h(x2-x1,z2-z1)+w,.03,w);m.rotation.y=-atan2(z2-z1,x2-x1);m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _ready():
	SPH=SphereMesh.new();SPH.radial_segments=8;SPH.rings=5;CYL=CylinderMesh.new();CYL.height=1.0;CYL.radial_segments=8;BOX=BoxMesh.new()
	world()
	for t in 2:
		for i in 7: P.append(build(t,i))
	ballnode=Node3D.new();add_child(ballnode);sp(ballnode,Color(.96,.96,.96),Vector3.ZERO,.22,.22,.22)
	for k in 12:
		var a=k*2.4;var y=1-2*(k+.5)/12.0;var r=sqrt(1-y*y);sp(ballnode,Color(.08,.08,.1),Vector3(r*cos(a),y,r*sin(a))*.21,.08,.08,.08)
	cam=Camera3D.new();cam.fov=36;cam.far=500;add_child(cam)
	hud=Control.new();hud.set_anchors_preset(Control.PRESET_FULL_RECT);hud.mouse_filter=Control.MOUSE_FILTER_IGNORE;hud.draw.connect(draw_hud)
	var cl=CanvasLayer.new();add_child(cl);cl.add_child(hud)
	b={"x":0.0,"y":.22,"z":0.0,"vx":0.0,"vy":0.0,"vz":0.0,"own":null,"last":0,"lock":0.0,"lp":null}
	kickoff(0)
func world():
	var e=WorldEnvironment.new();var en=Environment.new();en.background_mode=Environment.BG_COLOR;en.background_color=Color(.04,.08,.13)
	en.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;en.ambient_light_color=Color(.75,.8,.9);en.ambient_light_energy=.55;e.environment=en;add_child(e)
	var l=DirectionalLight3D.new();l.rotation_degrees=Vector3(-58,30,0);l.shadow_enabled=true;l.light_energy=1.1;l.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL;l.directional_shadow_max_distance=140;add_child(l)
	bx(self,Color(.1,.17,.1),Vector3(0,-.06,0),500,.1,500)
	for i in 14: bx(self,Color(.18,.56,.22) if i%2==1 else Color(.22,.63,.26),Vector3(-52.5+7.5*(i+.5),-.01,0),7.5,.02,68)
	for a in [[-52.5,-34,52.5,-34],[-52.5,34,52.5,34],[-52.5,-34,-52.5,34],[52.5,-34,52.5,34],[0,-34,0,34]]: line(a[0],a[1],a[2],a[3])
	for sg in [-1,1]:
		var X=sg*52.5
		for d in [[16.5,20.15],[5.5,9.16]]:
			line(X,-d[1],X-sg*d[0],-d[1]);line(X,d[1],X-sg*d[0],d[1]);line(X-sg*d[0],-d[1],X-sg*d[0],d[1])
		for z in [-3.66,3.66]: cy(self,Color.WHITE,Vector3(X,1.22,z),.06,2.44)
		bx(self,Color.WHITE,Vector3(X,2.44,0),.12,.12,7.44)
		for z in [-34,34]: cy(self,Color(1,.8,.1),Vector3(X,.75,z),.03,1.5)
		var n=Node3D.new();n.position=Vector3(sg*53.5,1.22,0);add_child(n);bx(n,Color.WHITE,Vector3.ZERO,2,2.44,7.32,.28);nets.append(n)
	for i in 36:
		var a=TAU*i/36.0;var a2=TAU*(i+1)/36.0;line(9.15*cos(a),9.15*sin(a),9.15*cos(a2),9.15*sin(a2))
	var cols=[Color(.75,.2,.2),Color(.15,.4,.8),Color(.9,.65,.1),Color(.1,.6,.4),Color(.5,.25,.7)]
	for i in 15:
		bx(self,cols[i%5],Vector3(-56+i*8,.5,38),8,1,.18);bx(self,cols[i%5],Vector3(-56+i*8,.5,-38),8,1,.18)
	for i in 10:
		bx(self,cols[i%5],Vector3(58,.5,-36+i*8),.18,1,8);bx(self,cols[i%5],Vector3(-58,.5,-36+i*8),.18,1,8)
	var dk=Color(.16,.17,.2)
	for sg in [-1,1]:
		bx(self,dk,Vector3(0,.75,sg*48),150,1.5,.3);bx(self,dk,Vector3(sg*72,.75,0),.3,1.5,96)
		for r in 8:
			bx(self,Color(.2,.21,.26),Vector3(0,1+r*1.2,sg*(55+r*1.6)),150,1.2,1.6);bx(self,Color(.2,.21,.26),Vector3(sg*(78+r*1.6),1+r*1.2,0),1.6,1.2,100)
	var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=BOX;mm.instance_count=1400
	for i in 1400:
		var sg=1 if i%2==0 else -1;var r=randi_range(0,7);var pos=Vector3(randf_range(-70,70),2+r*1.2,sg*(55+r*1.6))
		if i%4>=2: pos=Vector3(sg*(78+r*1.6),2+r*1.2,randf_range(-46,46))
		mm.set_instance_transform(i,Transform3D(Basis().scaled(Vector3(.6,.9,.5)),pos));mm.set_instance_color(i,Color.from_hsv(randf(),randf_range(.3,.8),randf_range(.4,.9)))
	var mmi=MultiMeshInstance3D.new();mmi.multimesh=mm;var cm=StandardMaterial3D.new();cm.vertex_color_use_as_albedo=true;mmi.material_override=cm;add_child(mmi)

func build(t,i)->Pl:
	var p=Pl.new();p.t=t;p.i=i;p.gk=i==0;var x=-52.5+HOME[i][0]*105;p.hx=x if t==0 else -x;p.hz=HOME[i][1]*(1 if t==0 else -1);p.x=p.hx;p.z=p.hz;p.ph=randf()*6
	p.face=PI/2 if t==0 else -PI/2
	var kit=KC[t][1 if p.gk else 0];var sh=kit*.72;sh.a=1;var sk=SK[(i*3+t*2)%5];var hr=HR[(i+t)%5];var bt=BT[(i*2+t)%5];var wh=Color(.95,.95,.95)
	p.root=Node3D.new();p.root.scale=Vector3.ONE*1.35;add_child(p.root)
	p.rig=Node3D.new();p.rig.position.y=.92;p.root.add_child(p.rig);cy(p.rig,sh,Vector3(0,-.06,0),.19,.2)
	for sg in [-1,1]:
		var th=Node3D.new();th.position=Vector3(sg*.1,0,0);p.rig.add_child(th);p.th.append(th)
		cy(th,sk,Vector3(0,-.23,0),.085,.46);cy(th,sh,Vector3(0,-.13,0),.12,.27)
		var kn=Node3D.new();kn.position.y=-.46;th.add_child(kn);p.kn.append(kn)
		sp(kn,sk,Vector3.ZERO,.07,.07,.07);cy(kn,sk,Vector3(0,-.22,0),.055,.44);cy(kn,kit,Vector3(0,-.2,0),.064,.34)
		sp(kn,bt,Vector3(0,-.43,.07),.075,.055,.16);bx(kn,wh,Vector3(0,-.455,.08),.1,.025,.27)
	p.tor=Node3D.new();p.rig.add_child(p.tor);sp(p.tor,kit,Vector3(0,.3,0),.27,.34,.17);cy(p.tor,kit,Vector3(0,.02,0),.2,.24)
	var nm=Label3D.new();nm.text=str([1,4,5,3,2,8,6,10,7,9,11][i]);nm.font_size=64;nm.pixel_size=.0035;nm.modulate=Color.WHITE if not p.gk else Color(.1,.1,.1);nm.position=Vector3(0,.34,-.175);nm.rotation.y=PI;p.tor.add_child(nm)
	for sg in [-1,1]:
		var ar=Node3D.new();ar.position=Vector3(sg*.31,.54,0);p.tor.add_child(ar);p.ar.append(ar)
		sp(ar,kit,Vector3.ZERO,.095,.095,.095);cy(ar,kit,Vector3(0,-.08,0),.075,.17);cy(ar,sk,Vector3(0,-.15,0),.05,.3)
		var el=Node3D.new();el.position.y=-.3;ar.add_child(el);p.el.append(el)
		cy(el,sk,Vector3(0,-.135,0),.04,.27);cy(el,wh,Vector3(0,-.23,0),.046,.05);sp(el,wh if p.gk else sk,Vector3(0,-.3,0),.045,.055,.04)
	p.hd=Node3D.new();p.hd.position.y=.64;p.tor.add_child(p.hd)
	cy(p.hd,sk,Vector3(0,.04,0),.05,.12);sp(p.hd,sk,Vector3(0,.18,0),.11,.135,.12);sp(p.hd,hr,Vector3(0,.215,-.015),.125,.115,.13);sp(p.hd,sk,Vector3(0,.16,.115),.025,.025,.025)
	sp(p.hd,Color(.07,.07,.08),Vector3(.04,.2,.108),.014,.014,.014);sp(p.hd,Color(.07,.07,.08),Vector3(-.04,.2,.108),.014,.014,.014)
	if (i+t)%3==1: bx(p.hd,hr,Vector3(0,.31,.06),.18,.05,.1)
	if (i+t)%3==2: bx(p.hd,hr,Vector3(0,.35,-.02),.06,.1,.18)
	return p
func pose(p:Pl,dt:float):
	var dd=h(p.x-p.lx,p.z-p.lz);p.lx=p.x;p.lz=p.z;var iv=0.0 if dd>5 else dd/maxf(dt,.001);p.vs+=(minf(iv,26.0)-p.vs)*(1-exp(-dt*14));var v=p.vs
	var rw=sm(.5,2.5,v);var A=minf(1.15,.3+v*.06)
	if v>.4: p.ph+=minf(30.0,v/(.9*A))*dt
	var a=sin(p.ph)*A*rw;var c=cos(p.ph);var sn=sin(T*1.6+p.i)
	var V={"tl":-a,"tr":a,"kl":.12+maxf(0,c)*1.5*rw*A,"kr":.12+maxf(0,-c)*1.5*rw*A,"al":a*1.35+sn*.04*(1-rw),"ar":-a*1.35,"el":-(.4+.9*rw),"er":-(.4+.9*rw),"az":.08,"lean":.05+.3*minf(1.0,v/14),"oy":(absf(c)-.5)*.16*A*rw,"tw":sin(p.ph)*.32*A*rw,"rx":0.0,"sz":sin(p.ph)*.07*rw,"hd":0.0,"br":sin(T*2.2+p.i)*.012}
	var rate=34.0
	if p.kt>=0:
		var k=p.kt/.38
		if k<1:
			var th;var kn
			if k<.3: th=.9*k/.3;kn=1.3*k/.3
			elif k<.5: var u=(k-.3)/.2;th=.9-2.4*u;kn=1.3-u
			else: var r=(k-.5)/.5;th=-1.5*(1-sm(0,1,r));kn=.3*(1-r)+.1
			V.tr=th;V.kr=kn;V.tl=.1;V.kl=.15;V.lean=.16+(.2 if k>.3 else 0.0);V.al=-.9;V.ar=.7;V.az=.4
	if p.sl>=0:
		var r=p.sl/.7;var k=sm(0,.18,r)*(1-sm(.78,1,r))
		V.rx=-1.2*k;V.oy=-.6*k;V.sz=.3*k;V.tr=-.15*k;V.kr=.1;V.tl=.3*k;V.kl=1.9*k+.1;V.lean=.3*k+.04;V.al=-.6*k;V.ar=-.6*k;V.az=.9*k;V.hd=.7*k;V.tw=0.0;rate=28.0
	if p.ce>0:
		var e=p.ce
		if e<.7: V.al=-2.9;V.ar=-2.9;V.az=.2;V.oy=sin(e/.7*PI)*.6;V.el=-.2;V.er=-.2
		elif e<2.2: V.al=-2.8+sin(T*9)*.5;V.ar=-2.8-sin(T*9)*.5;V.oy=absf(sin(T*7+p.i))*.3
		else: V.al=0.0;V.ar=0.0;V.az=1.5;V.lean=.2;V.oy=absf(sin(T*5+p.i))*.12
	var cr=p.cur;var k2=1-exp(-rate*dt)
	for k in V: cr[k]=V[k] if not cr.has(k) else cr[k]+(V[k]-cr[k])*k2
	p.th[0].rotation.x=cr.tl;p.th[1].rotation.x=cr.tr;p.kn[0].rotation.x=cr.kl;p.kn[1].rotation.x=cr.kr
	p.ar[0].rotation.x=cr.al;p.ar[1].rotation.x=cr.ar;p.el[0].rotation.x=cr.el;p.el[1].rotation.x=cr.er
	p.ar[0].rotation.z=-cr.az;p.ar[1].rotation.z=cr.az;p.tor.rotation.x=cr.lean;p.tor.rotation.y=-cr.tw*1.3;p.hd.rotation.x=-cr.lean*.85+cr.hd
	p.rig.rotation.x=cr.rx;p.rig.rotation.z=cr.sz;p.rig.scale.y=1+cr.br;p.root.position=Vector3(p.x,cr.oy,p.z);p.root.rotation.y=p.face
# ---------- jogo ----------
func kickoff(rt):
	for p in P:
		p.x=p.hx*.97;p.z=p.hz;p.vx=0.0;p.vz=0.0;p.sl=-1.0;p.kt=-1.0;p.ce=0.0;p.thk=1.0;p.face=PI/2 if p.t==0 else -PI/2
	b.x=0.0;b.z=0.0;b.y=.22;b.vx=0.0;b.vy=0.0;b.vz=0.0;b.own=null;b.lock=0.0;b.lp=null;state="play";ctrl=P[6];P[6+7*rt].x=-.6 if rt==0 else .6
func text(s):
	evtxt=s;evt=1.4
func take(p):
	b.own=p;b.last=p.t;p.hold=0.0
func kick(p,dx,dz,pw,lift):
	var l=maxf(h(dx,dz),.001);b.own=null;b.vx=dx/l*pw;b.vz=dz/l*pw;b.vy=lift;b.lock=.35;b.lp=p;b.last=p.t;p.cool=.4;p.kt=0.0
	b.x=p.x+dx/l*.6;b.z=p.z+dz/l*.6;b.y=maxf(b.y,.27)
func passto(p,fx,fz):
	var best=null;var bs=-9.0
	for m in P:
		if m.t!=p.t or m==p: continue
		var dx=m.x-p.x;var dz=m.z-p.z;var d=h(dx,dz)
		if d<4: continue
		var cs=(dx*fx+dz*fz)/d;var s=cs*3-d/35
		if cs>.35 and s>bs: bs=s;best=m
	if best==null: kick(p,fx,fz,14,0);return
	var d=h(best.x-p.x,best.z-p.z);var pw=clampf(d*1.15+6,10,26)
	kick(p,best.x+best.vx*d/pw*.5-p.x,best.z+best.vz*d/pw*.5-p.z,pw,0)
func shoot(p):
	var gx=52.5 if p.t==0 else -52.5;var fx=sin(p.face);var fz=cos(p.face);var dg=h(gx-p.x,p.z);var tx=gx-p.x;var tz=randf_range(-3,3)-p.z
	if (tx*fx+tz*fz)/h(tx,tz)<.3: kick(p,fx,fz,20,2)
	else: kick(p,tx,tz,minf(31.0,18+dg*.55),5.0 if dg>24 else 2.5+randf()*2.5)
func mv(p,dx,dz,s,dt):
	var ax=dx*s-p.vx;var az=dz*s-p.vz;var m=h(ax,az);var mx=32*dt;var f=mx/m if m>mx else 1.0;p.vx+=ax*f;p.vz+=az*f
func mvto(p,tx,tz,s,dt):
	var dx=tx-p.x;var dz=tz-p.z;var d=h(dx,dz)
	if d<.5: mv(p,0,0,0,dt)
	else: mv(p,dx/d,dz/d,minf(s,d*2.5),dt)
func ai(p,dt,ch):
	var sg=1 if p.t==0 else -1
	if p.gk:
		if b.own==p:
			p.hold+=dt;mv(p,0,0,0,dt)
			if p.hold>1.2:
				var m=P[p.t*7+randi_range(4,6)];kick(p,m.x-p.x,m.z-p.z,22,6)
			return
		var tz=clampf(b.z*.55,-3.4,3.4)
		if b.vx*sg<-4 and absf(b.x-p.hx)<28: tz=clampf(b.z+b.vz*absf((p.hx-b.x)/b.vx),-3.5,3.5)
		mvto(p,p.hx,tz,6.8,dt)
		if b.own==null and h(b.x-p.x,b.z-p.z)<1.5 and b.y<2.5 and h(b.vx,b.vz)>3 and b.lp!=p:
			if randf()<.55: take(p)
			else: b.vx*=-.5;b.vz+=randf_range(-5,5);b.vy=3.0;b.lock=.3;b.lp=p
		return
	if b.own==p:
		var gx=52.5*sg;p.thk-=dt;var dg=h(gx-p.x,p.z)
		if p.thk<=0 and dg<24: shoot(p);p.thk=1.0;return
		if p.thk<=0 and randf()<.05:
			for q in P:
				if q.t!=p.t and h(q.x-p.x-sg*2.5,q.z-p.z)<2.2: passto(p,sin(p.face),cos(p.face));p.thk=.8;return
		mv(p,sg,-p.z*.03,5.2,dt);return
	var o=b.own
	if p==ch and not (o!=null and o.t==p.t): mvto(p,b.x+b.vx*.25,b.z+b.vz*.25,6.4,dt)
	else: mvto(p,clampf(p.hx+b.x*.4+(sg*12 if (o!=null and o.t==p.t) else 0),-50,50),p.hz*.85+b.z*.25,5.3,dt)
func near(c): return b.own==c or (b.own==null and h(c.x-b.x,c.z-b.z)<1.5)
func nearest(t,excl):
	var best=null;var bd=1e9
	for p in P:
		if p.t!=t or p.gk or p==excl: continue
		var d=h(p.x-b.x,p.z-b.z)
		if d<bd: bd=d;best=p
	return best
func sim(dt,live):
	if live:
		var best=nearest(0,null)
		if b.own!=null and b.own.t==0 and not b.own.gk: ctrl=b.own
		elif ctrl.sl<0 and best!=ctrl and h(best.x-b.x,best.z-b.z)<h(ctrl.x-b.x,ctrl.z-b.z)-1.5: ctrl=best
	var c=ctrl;var ch=[nearest(0,c),nearest(1,null)]
	if live:
		if act.has("PASSE") and near(c): passto(c,sin(c.face),cos(c.face));text("Passe!")
		if act.has("REMATE") and near(c): shoot(c)
		if act.has("DRIBLE") and c.dr<=0: c.dr=.5
		if act.has("CARRINHO") and c.sl<0 and c.cool<=0: c.sl=0.0
	act={}
	for p in P:
		p.cool-=dt
		if p.kt>=0:
			p.kt+=dt
			if p.kt>.42: p.kt=-1.0
		if p.sl>=0:
			p.sl+=dt;var v=10*pow(maxf(0,1-p.sl/.6),1.4) if p.sl<.6 else 4.5;p.vx=sin(p.face)*v;p.vz=cos(p.face)*v
			if p.sl>.7: p.sl=-1.0;p.cool=.5;p.vx=sin(p.face)*5;p.vz=cos(p.face)*5
		elif live:
			if p==c:
				var m=h(ix,iz);var s=(8.2 if spr else 6.0)*minf(1.0,m*1.15)*(.93 if b.own==p else 1.0);var dx=ix/maxf(m,.001);var dz=iz/maxf(m,.001)
				if p.dr>0:
					p.dr-=dt;s*=1.12;var an=sin(T*22)*.45;var nx=dx*cos(an)-dz*sin(an);dz=dx*sin(an)+dz*cos(an);dx=nx
				if m>.08: mv(p,dx,dz,s,dt)
				else: mv(p,0,0,0,dt)
			else: ai(p,dt,ch[p.t])
		else: mv(p,0,0,0,dt)
		if not live and p.t==sc and not p.gk: p.ce+=dt
	for i in 14:
		for j in range(i+1,14):
			var a=P[i];var q=P[j]
			if a.sl>=0 or q.sl>=0: continue
			var dx=q.x-a.x;var dz=q.z-a.z;var d=h(dx,dz)
			if d<.8 and d>.001:
				var f=(.8-d)*.5;a.x-=dx/d*f;a.z-=dz/d*f;q.x+=dx/d*f;q.z+=dz/d*f
	for p in P:
		p.x=clampf(p.x+p.vx*dt,-56,56);p.z=clampf(p.z+p.vz*dt,-37,37)
		if h(p.vx,p.vz)>.6 and p.sl<0: p.face+=wrapf(atan2(p.vx,p.vz)-p.face,-PI,PI)*(1-exp(-12*dt))
	ball(dt)
	if not live: return
	if b.own==null and b.y<1.2:
		var bs=null;var bd=.85
		for p in P:
			if p==b.lp and b.lock>0: continue
			var d=h(p.x-b.x,p.z-b.z)
			if d<bd and p.sl<0: bd=d;bs=p
		if bs!=null and (bs.gk or h(b.vx,b.vz)<17): take(bs)
	for p in P:
		if p.sl>=.08 and p.sl<.6 and h(p.x-b.x,p.z-b.z)<1.4 and b.y<.8 and b.lock<=0:
			kick(p,sin(p.face),cos(p.face),13,1.5);text("Desarme!")
	if b.own!=null:
		var w=b.own
		for q in P:
			if q.t==w.t or q.sl>=0: continue
			if h(q.x-w.x,q.z-w.z)<.95:
				q.tk+=dt
				if q.tk>.3 and randf()<dt*1.7: b.lp=w;b.lock=.5;take(q);break
			else: q.tk=0.0
	checks()
func ball(dt):
	b.lock-=dt
	if b.own!=null:
		var o=b.own;var f=.55+.3*maxf(0,sin(o.ph));var k=1-exp(-16*dt)
		b.x+=(o.x+sin(o.face)*f-b.x)*k;b.z+=(o.z+cos(o.face)*f-b.z)*k;b.vx=o.vx;b.vz=o.vz;b.y=.22;b.vy=0.0
		if o.sl>=0: b.own=null
	else:
		b.vy-=16*dt;b.x+=b.vx*dt;b.y+=b.vy*dt;b.z+=b.vz*dt
		if b.y<.22:
			b.y=.22;b.vy=-b.vy*.58 if b.vy<-1.5 else 0.0
		var fr=exp(-(.75 if b.y<=.24 else .12)*dt);b.vx*=fr;b.vz*=fr
		if b.y<=.24 and h(b.vx,b.vz)<.15: b.vx=0.0;b.vz=0.0
	if state=="goal":
		if absf(b.x)>54.3: b.x=signf(b.x)*54.3;b.vx*=-.15
		if b.y>2.4: b.y=2.4;b.vy=-1.0
	var spd=h(b.vx,b.vz)
	if spd>.05: ballnode.global_rotate(Vector3(b.vz,0,-b.vx).normalized(),spd*dt/.22)
func checks():
	if absf(b.x)>52.72 and absf(b.z)<3.66 and b.y<2.44:
		sc=0 if b.x>0 else 1;score[sc]+=1;state="goal";gt=0.0;b.own=null;text("GOL! "+("AZUL" if sc==0 else "VERMELHO"));sway=1.0;return
	if absf(b.z)>34.2 or absf(b.x)>52.7:
		var rt=1-b.last;var sx=clampf(b.x,-50,50);var sz=signf(b.z)*34;var tx="Lateral!"
		if absf(b.z)<=34.2:
			var sd=1 if b.x>0 else -1;var dT=1 if sd>0 else 0
			if b.last==dT: sx=sd*52;sz=33.0*(signf(b.z) if b.z!=0 else 1.0);rt=1-dT;tx="Escanteio!";cin=2.4
			else: sx=sd*47;sz=0.0;rt=dT;tx="Tiro de meta!"
		var n=null;var bd=1e9
		for p in P:
			if p.t!=rt or p.gk!=(tx=="Tiro de meta!"): continue
			var d=h(p.x-sx,p.z-sz)
			if d<bd: bd=d;n=p
		text(tx);n.x=sx;n.z=sz;n.vx=0.0;n.vz=0.0;n.thk=1.2;b.x=sx;b.z=sz;b.vx=0.0;b.vz=0.0;b.y=.22;b.lock=0.0;b.lp=null;take(n)
func _process(dt):
	dt=minf(dt,.05)
	if stick_i==-1:
		var kv=Input.get_vector("ui_left","ui_right","ui_up","ui_down");ix=kv.x;iz=kv.y
	if not paused:
		T+=dt
		if state=="play": sim(dt,true);clk+=dt
		else:
			sim(dt,false);gt+=dt
			if gt>3.2: kickoff(1-sc)
		for p in P: pose(p,dt)
		ballnode.position=Vector3(b.x,b.y,b.z);sway*=exp(-dt*2.6)
		for n in nets: n.scale.x=1+sin(T*20)*sway*.3
		var tx=b.x+clampf(b.vx*.55,-11,11);var tz=b.z+clampf(b.vz*.55,-6,6);var dx=tx-cx;var dz=tz-cz;var d=h(dx,dz);var k=1-exp(-3.2*dt)
		if d>.6: var e=(1-.6/d)*k*1.2;cx+=dx*e;cz+=dz*e
		var asp=get_viewport().get_visible_rect().size;var z=(1.0-.4*sm(18,46,absf(cx)))*maxf(1.0,1.7/(asp.x/asp.y))
		if cin>0: cin-=dt;z*=.5
		var tp=Vector3(cx*.96,19*z,cz*.5+32*z);cam.position=cam.position.lerp(tp,1-exp(-2.6*dt));cam.look_at(Vector3(cx,0,cz*.5-2))
		evt-=dt
	hud.queue_redraw()
# ---------- interface ----------
func sz2(): return get_viewport().get_visible_rect().size
func btn_at(pos):
	var s=sz2()
	for k in BTN:
		if pos.distance_to(s+BTN[k][0])<BTN[k][1]: return k
	if pos.x>s.x-80 and pos.y<80: return "PAUSA"
	if paused: return "CONT"
	return ""
func press(k):
	if k=="SPRINT": spr=true
	elif k=="PAUSA" or k=="CONT": paused=not paused
	else: act[k]=1
func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			var k=btn_at(e.position)
			if k!="": bidx[e.index]=k;press(k)
			elif e.position.x<sz2().x*.5 and stick_i==-1: stick_i=e.index;sbase=e.position;spos=e.position
		else:
			if bidx.has(e.index):
				if bidx[e.index]=="SPRINT": spr=false
				bidx.erase(e.index)
			if e.index==stick_i: stick_i=-1;ix=0.0;iz=0.0
	elif e is InputEventScreenDrag and e.index==stick_i:
		var d=(e.position-sbase).limit_length(90.0);spos=sbase+d;ix=d.x/90.0;iz=d.y/90.0
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_J: act["PASSE"]=1
			KEY_K: act["REMATE"]=1
			KEY_L: act["DRIBLE"]=1
			KEY_SPACE: act["CARRINHO"]=1
			KEY_P: paused=not paused
	if e is InputEventKey: spr=Input.is_key_pressed(KEY_SHIFT)
func draw_hud():
	var s=sz2();var f=ThemeDB.fallback_font
	var tx="AZUL %d x %d VERMELHO | TREINO %02d:%02d"%[score[0],score[1],int(clk/60),int(clk)%60]
	hud.draw_rect(Rect2(s.x/2-230,8,460,40),Color(0,0,0,.6));hud.draw_string(f,Vector2(s.x/2-220,36),tx,HORIZONTAL_ALIGNMENT_CENTER,440,22,Color.WHITE)
	var bc=sbase if stick_i!=-1 else Vector2(150,s.y-150)
	hud.draw_circle(bc,90,Color(1,1,1,.15));hud.draw_circle(spos if stick_i!=-1 else bc,34,Color(1,1,1,.55))
	for k in BTN:
		var c=s+BTN[k][0];hud.draw_circle(c,BTN[k][1],Color(0,0,0,.55));hud.draw_arc(c,BTN[k][1],0,TAU,32,Color(1,1,1,.7),3)
		hud.draw_string(f,c+Vector2(-BTN[k][1],6),k,HORIZONTAL_ALIGNMENT_CENTER,BTN[k][1]*2,15,Color.WHITE)
	hud.draw_rect(Rect2(s.x-70,10,56,56),Color(0,0,0,.6));hud.draw_string(f,Vector2(s.x-70,48),"II",HORIZONTAL_ALIGNMENT_CENTER,56,26,Color.WHITE)
	if evt>0: hud.draw_string(f,Vector2(0,s.y*.3),evtxt,HORIZONTAL_ALIGNMENT_CENTER,s.x,54,Color(1,.9,.3,clampf(evt,0,1)))
	if paused:
		hud.draw_rect(Rect2(0,0,s.x,s.y),Color(0,0,0,.7));hud.draw_string(f,Vector2(0,s.y/2),"PAUSADO - toque para continuar",HORIZONTAL_ALIGNMENT_CENTER,s.x,40,Color.WHITE)
