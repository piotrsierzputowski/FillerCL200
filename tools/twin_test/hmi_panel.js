/* UniTouch HMI replica for the production simulator (digital twin, branch twin-simulation).
   Built from the UniTouch configuration by build_hmi_data.py (window.HMI_DATA): main screen (mech.xml),
   PackML footer (mechsettings.xml, Type PACKML) and alarms (alarms.xml). One panel for both fillers, as on the machine:
   every register is read / written in its own simulated controller, FL1 or FL2 (r.plc, third element of a command),
   through the PLC panel (window.twinPLCs -> twin_relay.py -> me_bridge_bg.py);
   registers of other controllers (MC, PDP, cappers) are shown as unavailable.
   Settings tab: parameter menu (menu.xml) with editing; only the registers of the open list are read. */
(function(){
'use strict';
const card=document.getElementById('hmiCard'); const D=window.HMI_DATA, P=window.twinPLC;
if(!card||!D||!P) return;

const STATES=['Undefined','Clearing','Stopped','Starting','Idle','Suspended','Execute','Stopping','Aborting','Aborted',
  'Holding','Held','Unholding','Suspending','Unsuspending','Resetting','Completing','Complete'];
const MODES={1:'Production',2:'Maintenance',3:'Manual',4:'Changeover',5:'Cleaning',6:'Venting',7:'Emptying'};
const FOOTER=['FILLER.PACKML','FILLER2.PACKML','FILLERGL.PACKML','ROTATOR.PACKML'];   // the ones FL1 and FL2 serve
const PLCS=['FL1','FL2'], PS=window.twinPLCs||{FL1:P};
const plcOf=r=>(r&&r.plc)||'FL1';
const liveOf=r=>!!PS[plcOf(r)]&&PS[plcOf(r)].live();
const anyLive=()=>PLCS.some(n=>PS[n]&&PS[n].live());
const FOLD_KEY='hmiCardFolded', LANG_KEY='hmiLang';

const h=(tag,attrs,...kids)=>{const e=document.createElement(tag); if(attrs)for(const k in attrs){ if(k==='class')e.className=attrs[k]; else if(k.startsWith('on'))e.addEventListener(k.slice(2),attrs[k]); else if(attrs[k]!=null&&attrs[k]!==false) e.setAttribute(k,attrs[k]); } kids.flat().forEach(c=>e.append(c&&c.nodeType?c:document.createTextNode(c==null?'':String(c)))); return e;};
const clean=t=>String(t||'').replace(/\{[a-z]\}/g,'').trim();
const T=it=>(lang==='pl'&&D.tr[it.Id])?D.tr[it.Id]:clean(it.Header||it.Name)||it.Id;
let lang=localStorage.getItem(LANG_KEY)||'pl', tab='main';

/* ---------- register access: bits are read through their word (one expression per word) ---------- */
const base=r=>r&&r.e?r.e.split('.')[0]:null;
function word(e,r){ const p=PS[plcOf(r)]; if(!p) return null; const n=P.num(p.val(e)); return isNaN(n)?null:n; }
function rv(r){                        // value of a resolved register: bool for bits, number for words, null if unknown
  if(!r||!r.e) return null;
  const w=word(base(r),r); if(w==null) return null;
  if('bit' in r) return ((w&0xFFFF)>>r.bit&1)===1;
  if(r.e2){ const hi=word(r.e2,r); return hi==null?null:(hi&0xFFFF)*65536+(w&0xFFFF); }
  return w;
}
const avail=r=>!!(r&&r.e);
const why=r=>!r?'brak rejestru':(r.why||'');
// variables to read, per controller
function subSets(){
  const s={}; PLCS.forEach(n=>{ s[n]=new Set(); });
  return {s,add:r=>{ if(avail(r)){ const x=s[plcOf(r)]; x.add(base(r)); if(r.e2) x.add(r.e2); } }};
}
const setSubs=extra=>PLCS.forEach(n=>{ if(PS[n]) PS[n].setSubs('hmi',[...new Set([...baseSubs[n],...((extra&&extra[n])||[])])]); });
// commands [expression, value(, plc)] -> one write per controller
function writeCmds(cmds,quiet){
  const o={}; cmds.forEach(([e,v,p])=>{ (o[p||'FL1']=o[p||'FL1']||{})[e]=v; });
  for(const n in o) if(PS[n]&&(!quiet||PS[n].live())) (quiet?PS[n].writeQuiet:PS[n].write)(o[n]);
}
const cmdText=c=>(c||[]).map(w=>(w[2]?w[2]+': ':'')+w[0]+' := '+w[1]).join(', ');
function subs(){
  const {s,add}=subSets();
  D.main.forEach(i=>add(i.status)); D.packml.forEach(i=>add(i.status)); D.alarms.forEach(a=>add(a.status));
  (D.popups||[]).forEach(p=>add(p.status)); if(D.onstart) add(D.onstart.window);
  PLCS.forEach(n=>['machine.state.emergencyDelayed','machine.state.active','machine.state.globalAlarm'].forEach(v=>s[n].add(v)));
  return s;
}
function send(cmds,label,confirmText){
  if(!cmds) return;
  if(confirmText&&!window.confirm(clean(confirmText))) return;
  writeCmds(cmds);
}

/* ---------- layout ---------- */
const $fold=h('button',{class:'hmi-fold',type:'button',title:'Zwiń / rozwiń',onclick:()=>setFold(!card.classList.contains('folded'))},'▾');
const $lamps=h('div',{class:'hmi-lamps'});
const $tabs=h('div',{class:'hmi-tabs'});
const $screen=h('div',{class:'hmi-screen'});
const $footer=h('div',{class:'hmi-footer'});
const $pop=h('div',{class:'hmi-pop'});
const $blocks=h('div',{class:'hmi-blocks'});
const $lang=h('button',{class:'hmi-lang',type:'button',onclick:()=>{ lang=lang==='pl'?'en':'pl'; localStorage.setItem(LANG_KEY,lang); built=null; render(); }});
card.append(
  h('div',{class:'hmi-cardhead'},$fold,h('h2',{onclick:()=>setFold(!card.classList.contains('folded'))},'HMI UniTouch · replika z konfiguracji'),
    h('span',{class:'hmi-src'},(D.info&&D.info.source)||'')),
  h('div',{class:'hmi-body'},
    h('div',{class:'hmi-panel'},
      h('div',{class:'hmi-header'},h('div',{class:'hmi-logo'},'UNITouch'),$lamps,$tabs,$lang),
      $blocks,h('div',{class:'hmi-scrwrap'},$screen,$pop),$footer),
    h('div',{class:'note'},'Ekran główny (mech.xml), stopka PackML (mechsettings.xml), alarmy (alarms.xml) i menu parametrów (menu.xml) z konfiguracji UniTouch. ',
      'Jeden panel dla obu fillerów, jak na maszynie: każda pozycja czyta i zapisuje swój sterownik (FL1 albo FL2) przez most ME, jak przez Modbus. Pozycje innych sterowników (MC, PDP, nakrętarki) są wyszarzone. Poziomy dostępu (Level) są tylko pokazywane.')));
function setFold(f){ card.classList.toggle('folded',f); try{ localStorage.setItem(FOLD_KEY,f?'1':'0'); }catch(e){} }
try{ setFold(localStorage.getItem(FOLD_KEY)==='1'); }catch(e){}

/* ---------- screens ---------- */
function lamp(label,on,cls){ return h('span',{class:'hmi-lamp'+(on===null?' unk':on?' on '+(cls||''):'')},h('i'),label); }
function activeOf(t){ return D.alarms.filter(a=>a.Type===t&&a.Active!=='false'&&liveOf(a.status)&&rv(a.status)===true); }
function activeAlarms(){ return activeOf('ALARM'); }
function activeWarnings(){ return activeOf('WARN'); }   // FIL-52: Type="WARN" in alarms.xml, latched, no FAULT / globalAlarm

function renderHeader(){
  $lamps.replaceChildren(...PLCS.filter(n=>PS[n]).map(n=>{ const p=PS[n], l=p.live(), st=e=>l?P.isT(p.val(e)):null;
    return h('div',{class:'hmi-lampgrp',title:l?'':'brak danych z '+n},h('b',null,n),
      lamp('Zasilanie',st('machine.state.emergencyDelayed'),'ok'),
      lamp('Praca',st('machine.state.active'),'ok'),
      lamp('Alarm',st('machine.state.globalAlarm'),'bad'),
      lamp('Ostrzeżenie',l?activeWarnings().some(a=>plcOf(a.status)===n):null,'warn')); }));
  const n=activeAlarms().length, nw=activeWarnings().length;
  const tb=(id,label,badge,wb)=>h('button',{class:'hmi-tab'+(tab===id?' sel':''),type:'button',onclick:()=>{ tab=id; render(); }},label,badge?h('b',null,String(badge)):'',wb?h('b',{class:'warn',title:'Aktywne ostrzeżenia'},String(wb)):'');
  $tabs.replaceChildren(tb('main','Praca'),tb('alarms','Alarmy',n,nw),tb('settings','Ustawienia'));
  if((D.interval||[]).some(i=>i.cmd)) $tabs.prepend(h('label',{class:'hmi-rdy',title:'fun.xml INTERVAL: '+(D.interval||[]).filter(i=>i.cmd).map(i=>cmdText(i.cmd)).join('; ')+' co 2 s'},
    h('input',{type:'checkbox',checked:hmiReady?'':null,onchange:e=>{ hmiReady=e.target.checked; localStorage.setItem(RDY_KEY,hmiReady?'1':'0'); }}),'HMI ready'));
  $lang.textContent=lang==='pl'?'PL':'EN';
}

function mechCard(it){
  const st=it.status, v=rv(st), ok=avail(st)||it.set||it.clear;
  const kids=[h('div',{class:'hmi-mh'},T(it))];
  if(it.Type==='MECH.INT'||(it.Type==='MECH.BIN'&&st&&!('bit' in st)&&st.e)){
    let txt='—';
    if(v!=null){ const dp=parseInt(it.DotPlace||'0',10)||0; txt=(dp?(v/Math.pow(10,dp)).toFixed(dp):String(v)); }
    kids.push(h('div',{class:'hmi-val'},txt,h('small',null,' '+(it.Tail||''))));
  }else if(it.StatusVisu!=='False'&&it.StatusVisu!=='false'&&st){
    kids.push(h('div',{class:'hmi-st'+(v===true?' on':'')},v==null?(avail(st)?'—':''):clean(v?it.OnStatus:it.OffStatus)));
  }
  const btns=[];
  if(it.Type==='MECH.INIT'){   // on the UniTouch the tile itself starts the initialization
    btns.push(h('button',{class:'hmi-btn on',type:'button',disabled:!it.set,title:cmdText(it.set)||why(st),
      onclick:()=>send(it.set,'',it.Confirm==='True'?plcOf(st)+': '+(it.ConfirmText||T(it)+'?'):null)},'Start '+plcOf(st)),
      h('button',{class:'hmi-btn off',type:'button',disabled:!it.clear,title:cmdText(it.clear),onclick:()=>send(it.clear)},'Stop'));
  }
  if(it.OnButtonVisu==='True'&&it.OnButton) btns.push(h('button',{class:'hmi-btn on',type:'button',disabled:!it.set,title:cmdText(it.set)||why(st),
    onclick:()=>send(it.set,it.OnButton,it.Confirm==='True'?(it.ConfirmText||T(it)+'?'):null)},clean(it.OnButton)));
  if(it.OffButtonVisu==='True'&&it.OffButton) btns.push(h('button',{class:'hmi-btn off',type:'button',disabled:!it.clear,title:cmdText(it.clear),
    onclick:()=>send(it.clear,it.OffButton,null)},clean(it.OffButton)));
  if(btns.length) kids.push(h('div',{class:'hmi-mb'},btns));
  return h('div',{class:'hmi-mech'+(ok?'':' na'),title:ok?(it.Id+(st&&st.e?' · '+plcOf(st)+' · '+st.e:'')):(it.Id+': '+why(st))},kids);
}

function renderMain(){
  const cols=parseInt(D.grid.Columns||'4',10)||4;
  // mech.xml holds two pages: the second one (Filler 2) starts where the first tile repeats
  const seen=new Set(), k=D.main.findIndex(i=>{ const r=seen.has(i.Id); seen.add(i.Id); return r; });
  const pages=k<0?[D.main]:[D.main.slice(0,k),D.main.slice(k)];
  $screen.replaceChildren(...pages.map((p,i)=>h('section',{class:'hmi-page'},pages.length>1?h('div',{class:'hmi-pagehd'},'Filler '+(i+1)):'',
    h('div',{class:'hmi-grid',style:'grid-template-columns:repeat('+cols+',minmax(0,1fr))'},p.map(mechCard)))));
}

const clearAll=list=>writeCmds(list.flatMap(a=>a.clear));
function renderAlarms(){
  const act=activeAlarms(), warn=activeWarnings(), all=D.alarms.find(a=>a.Type==='AUTOCLEAR');
  const two=act.filter(a=>plcOf(a.status)==='FL2'&&a.clear);
  const row=(a,w)=>h('div',{class:'hmi-al'+(w?' warn':'')},h('span',{class:'hmi-aid'},a.Id),h('span',null,clean(a.Header).replace(a.Id,'').trim()),
    h('button',{class:'hmi-btn',type:'button',disabled:!a.clear,title:cmdText(a.clear),onclick:()=>send(a.clear)},'Kasuj'));
  const rows=act.map(a=>row(a,false)), wrows=warn.map(a=>row(a,true));
  const nW=D.alarms.filter(a=>a.Type==='WARN'&&a.Active!=='false').length;
  $screen.replaceChildren(h('div',{class:'hmi-alhead'},h('span',null,act.length?('Aktywne alarmy: '+act.length):'Brak aktywnych alarmów'),
      all&&all.clearRaw&&all.clearRaw[0]?h('button',{class:'hmi-btn on',type:'button',title:all.clearRaw[0]+' := '+all.clearRaw[1],
        onclick:()=>P.write({[all.clearRaw[0]]:'16#'+(parseInt(all.clearRaw[1],10)&0xFFFF).toString(16).toUpperCase()})},'Kasuj wszystkie FL1'):'',
      two.length?h('button',{class:'hmi-btn on',type:'button',title:'ClearReg każdego aktywnego alarmu FL2 (konfiguracja HMI ma wspólne kasowanie tylko dla FL1)',onclick:()=>clearAll(two)},'Kasuj wszystkie FL2'):''),
    h('div',{class:'hmi-allist'},rows),
    nW?h('div',{class:'hmi-alhead warn'},h('span',null,warn.length?('Aktywne ostrzeżenia: '+warn.length):'Brak aktywnych ostrzeżeń'),
      h('small',null,'maszyna pracuje dalej (bez FAULT / globalAlarm)')):'',
    nW?h('div',{class:'hmi-allist'},wrows):'',
    h('div',{class:'hmi-alnote'},'Alarmy i ostrzeżenia obu fillerów i zbiorników ('+D.alarms.filter(a=>avail(a.status)).length+' z '+D.alarms.length+'); pozostałe dotyczą innych sterowników.'));
}

function renderFooter(){
  $footer.replaceChildren(...FOOTER.map(id=>D.packml.find(p=>p.Id===id)).filter(Boolean).map(it=>{
    const v=rv(it.status); const s=v==null?null:(v&0xFF), m=v==null?null:((v>>8)&0xFF);
    const name=s==null?'—':(STATES[s]||('stan '+s));
    const cls=s===6?'go':(s===9||s===8)?'bad':(s===4||s===2)?'idle':'';
    const lbl={'FILLER.PACKML':'Nalewak FL1','FILLER2.PACKML':'Nalewak FL2','FILLERGL.PACKML':'Globalnie','ROTATOR.PACKML':'Rotator'}[it.Id]||T(it);
    return h('div',{class:'hmi-pk'},h('div',{class:'hmi-pkl'},lbl),
      h('div',{class:'hmi-pks '+cls},name,h('small',null,m==null?'':' · '+(MODES[m]||('tryb '+m)))),
      h('div',{class:'hmi-mb'},
        h('button',{class:'hmi-btn on',type:'button',disabled:!it.set,onclick:()=>send(it.set)},it.OnButton||'START'),
        h('button',{class:'hmi-btn off',type:'button',disabled:!it.clear,onclick:()=>send(it.clear)},it.OffButton||'STOP'),
        h('button',{class:'hmi-btn rst',type:'button',disabled:!it.reset,onclick:()=>send(it.reset)},it.ResetButton||'RESET')));
  }));
}

/* ---------- popups (fun.xml) ---------- */
// DIRECT: window while its Value equals WindowStatus; Yes / No buttons write their registers. A window without buttons
// can be hidden here until its condition clears (the real panel keeps it while the condition holds).
// ONSTART / ONSTARTINIT: when the PLC reports a start request (ONSTARTFUN Window bit), the HMI acknowledges it and shows
// the start conditions that are not met. BLOCK: reasons the line is blocked, shown as a strip.
const PU=D.popups||[], hiddenPop=new Set();
let popIdx=0, startList=null, startSeen=false, popMin=sessionStorage.getItem('hmiPopMin')==='1';
const setPopMin=v=>{ popMin=v; sessionStorage.setItem('hmiPopMin',v?'1':'0'); render(); };
const popOn=p=>avail(p.status)&&liveOf(p.status)&&rv(p.status)===p.show;
const popTitle=p=>(plcOf(p.status)==='FL1'?'':'FL2 · ')+(clean(p.Header)||p.Id.replace('FUN.WINDOW.',''));
function renderPopups(){
  if(!anyLive()){ $pop.replaceChildren(); $blocks.replaceChildren(); return; }
  // start request from the PLC: acknowledge and remember the unmet start conditions
  if(D.onstart&&avail(D.onstart.window)){
    const w=rv(D.onstart.window)===true;
    if(w&&!startSeen){ const l=PU.filter(p=>(p.Type==='ONSTART'||p.Type==='ONSTARTINIT')&&popOn(p)); startList=l.length?l:null; if(D.onstart.ack) send(D.onstart.ack); }
    startSeen=w;
  }
  const act=PU.filter(p=>p.Type==='DIRECT'&&popOn(p)&&!hiddenPop.has(p.Id));
  PU.forEach(p=>{ if(hiddenPop.has(p.Id)&&!popOn(p)) hiddenPop.delete(p.Id); });
  const bl=PU.filter(p=>p.Type==='BLOCK'&&popOn(p));
  $blocks.replaceChildren(...bl.map(p=>h('span',{class:'hmi-block',title:p.Id+' · '+plcOf(p.status)+' · '+p.status.e},(plcOf(p.status)==='FL1'?'':'FL2 · ')+clean(p.Message)||popTitle(p))));
  const boxes=act.map(p=>({p,title:popTitle(p),msg:clean(p.Message),btns:[
      ...['yes','no'].filter(k=>p[k]).map(k=>h('button',{class:'hmi-btn '+(k==='yes'?'on':'off'),type:'button',disabled:!p[k].cmd,
        title:cmdText(p[k].cmd)||'rejestr innego sterownika',onclick:()=>send(p[k].cmd)},clean(p[k].name)||k)),
      ...(p.yes||p.no?[]:[h('button',{class:'hmi-btn',type:'button',title:'Ukryj do zniknięcia warunku',onclick:()=>{ hiddenPop.add(p.Id); render(); }},'Ukryj')])]}));
  if(startList) boxes.unshift({p:null,title:'Start niemożliwy',msg:'',list:startList.map(p=>(clean(p.Header).replace(/^Info\s+F\d+\s*-?\s*/,'')?popTitle(p)+': ':'')+clean(p.Message)),
    btns:[h('button',{class:'hmi-btn',type:'button',onclick:()=>{ startList=null; render(); }},'Zamknij')]});
  if(!boxes.length){ $pop.replaceChildren(); $pop.classList.remove('min'); return; }
  // minimized: a small chip in the corner, the screen stays usable (e.g. e-stop / door windows that cannot be closed)
  $pop.classList.toggle('min',popMin);
  if(popMin){ $pop.replaceChildren(h('button',{class:'hmi-popchip',type:'button',title:'Pokaż okna',onclick:()=>setPopMin(false)},
    '▴ Okna: '+boxes.length+(boxes.some(b=>b.p&&(b.p.yes||b.p.no))?' (wymagają potwierdzenia)':''))); return; }
  popIdx=Math.min(popIdx,boxes.length-1);
  const b=boxes[popIdx];
  $pop.replaceChildren(h('div',{class:'hmi-popbox',title:b.p?(b.p.Id+' · '+b.p.status.e+' = '+(b.p.show?'1':'0')):''},
    h('div',{class:'hmi-pophead'},h('span',null,b.title),h('span',{class:'hmi-popnav'},
      ...(boxes.length>1?[h('button',{type:'button',disabled:popIdx===0,onclick:()=>{ popIdx--; render(); }},'‹'),(popIdx+1)+' / '+boxes.length,
      h('button',{type:'button',disabled:popIdx>=boxes.length-1,onclick:()=>{ popIdx++; render(); }},'›')]:[]),
      h('button',{type:'button',title:'Minimalizuj okna (ekran HMI pozostaje dostępny)',onclick:()=>setPopMin(true)},'▾'))),
    b.msg?h('div',{class:'hmi-popmsg'},b.msg):'',
    b.list?h('ul',{class:'hmi-poplist'},b.list.map(t=>h('li',null,t))):'',
    h('div',{class:'hmi-mb hmi-popbtns'},b.btns)));
}
// HMI ready (fun.xml INTERVAL): the panel writes it periodically; the PLC enables RUN with it
const RDY_KEY='hmiReady';
let hmiReady=localStorage.getItem(RDY_KEY)!=='0';
setInterval(()=>{ if(hmiReady&&!card.classList.contains('folded')) (D.interval||[]).forEach(i=>{ if(i.cmd) writeCmds(i.cmd,true); }); },2000);

/* ---------- settings: parameter menu ---------- */
let path=[D.menu], built=null, rowUpd=[];
const node=()=>path[path.length-1];
const isList=n=>n.Type==='MENU.LIST'||(n.items&&n.items.length&&!(n.kids&&n.kids.length));
const SIGNED=it=>it.Type==='signed int'||it.Type==='int';
const RO=it=>['COUNTER','STATUS','INFO'].includes(it.Specials);
function delta(it){ const d=parseFloat(it.ValueDelta||'1'); return isFinite(d)&&d>0?d:1; }
function decs(d){ return d<1?Math.round(-Math.log10(d)):0; }
function rawOf(it){
  const r=it.reg; let v=rv(r); if(v==null||typeof v==='boolean') return v;
  if(SIGNED(it)&&!r.e2&&v>32767) v-=65536;
  return v;
}
function shown(it){
  const r=it.reg, v=rawOf(it); if(v==null) return null;
  if(it.Type==='enum'){ const vals=(it.Values||'').split(';'); const i=typeof v==='boolean'?(v?1:0):v; return vals[i]!=null?vals[i]:String(i); }
  if(typeof v==='boolean') return v?'1':'0';
  const d=delta(it); return d<1?(v*d).toFixed(decs(d)):String(v);
}
/* PLC writes for a parameter value as shown on the HMI (scaled number or enum index); throws a message if invalid */
function paramWrites(it,valStr){
  const r=it.reg; if(!avail(r)) throw 'brak zmiennej w PLC';
  if(it.Type==='enum'){
    const i=parseInt(valStr,10); if(!isFinite(i)) throw 'niepoprawna wartość '+valStr;
    return 'bit' in r?{[r.e]:i?'TRUE':'FALSE'}:{[r.e]:String(i)};
  }
  const v=parseFloat(String(valStr).replace(',','.')); if(!isFinite(v)) throw 'niepoprawna wartość '+valStr;
  const mn=parseFloat(it.ValueMin), mx=parseFloat(it.ValueMax);
  if(isFinite(mn)&&v<mn||isFinite(mx)&&v>mx) throw 'poza zakresem '+(it.ValueMin||'')+' … '+(it.ValueMax||'');
  const d=delta(it); let raw=Math.round(d<1?v/d:v);
  if(r.e2){ const u=raw>>>0; return {[r.e]:'16#'+(u&0xFFFF).toString(16).toUpperCase(),[r.e2]:'16#'+(u>>>16).toString(16).toUpperCase()}; }
  if('bit' in r) return {[r.e]:raw?'TRUE':'FALSE'};
  if(r.t==='INT') return {[r.e]:String(raw)};
  if(raw<0) raw+=65536;
  return {[r.e]:'16#'+(raw&0xFFFF).toString(16).toUpperCase()};
}
/* writes of a raw register value (as read from the PLC) to the parameter register */
function rawWrites(it,raw){
  const r=it.reg; if(!avail(r)) throw 'brak zmiennej w PLC';
  if(r.e2){ const u=raw>>>0; return {[r.e]:'16#'+(u&0xFFFF).toString(16).toUpperCase(),[r.e2]:'16#'+(u>>>16).toString(16).toUpperCase()}; }
  if('bit' in r) return {[r.e]:raw?'TRUE':'FALSE'};
  if(r.t==='INT') return {[r.e]:String(raw)};
  if(raw<0) raw+=65536;
  return {[r.e]:'16#'+(raw&0xFFFF).toString(16).toUpperCase()};
}
function writeParam(it,valStr){
  try{ PS[plcOf(it.reg)].write(paramWrites(it,valStr)); }catch(msg){ alert(T(it)+': '+msg); }
}
function mechRow(it){
  const m=it.mech, st=m.status, st2=m.status2;
  const $st=h('span',{class:'hmi-pst'});
  const upd=()=>{
    if(m.StatusVisu==='False'||m.StatusVisu==='false'||!st){ $st.textContent=''; return; }
    const a=rv(st), b=st2?rv(st2):null;
    if(a==null){ $st.textContent=avail(st)?'—':''; return; }
    if(typeof a!=='boolean'){ const d=delta(it); $st.textContent=(m.Type==='MECH.POS'&&d<1?(a*d).toFixed(decs(d)):String(a))+(m.Type==='MECH.POS'&&it.Unit?' '+it.Unit:''); return; }
    if(st2&&b!=null){ $st.textContent=clean(a&&b?m.FullStatus:a?m.OnStatus:b?m.OffStatus:m.NoneStatus); }
    else $st.textContent=clean(a?m.OnStatus:m.OffStatus);
    $st.classList.toggle('on',a===true);
  };
  const btns=[];
  const hold=m.Type==='MECH.IMMEDIATE';
  const mk=(label,cmds,cls,confirmText)=>{
    const b=h('button',{class:'hmi-btn '+cls,type:'button',disabled:!cmds,title:cmdText(cmds)},clean(label));
    if(hold&&cls==='on'){ b.title+=' (przytrzymaj)';
      b.addEventListener('pointerdown',()=>send(cmds)); ['pointerup','pointerleave'].forEach(ev=>b.addEventListener(ev,()=>{ if(b.dataset.down) send(m.clear); delete b.dataset.down; }));
      b.addEventListener('pointerdown',()=>{ b.dataset.down='1'; });
    } else b.addEventListener('click',()=>send(cmds,label,confirmText));
    return b;
  };
  if(m.OnButtonVisu==='True'&&m.OnButton) btns.push(mk(m.OnButton,m.set,'on',m.Confirm==='True'?(m.ConfirmText||T(it)+'?'):null));
  if(m.OffButtonVisu==='True'&&m.OffButton&&!(hold)){
    if(/^copy$/i.test(m.OffButton)&&!m.clear&&it.reg&&st){   // Copy: actual value (StatusReg) -> parameter (Address)
      const b=h('button',{class:'hmi-btn off',type:'button',disabled:!(avail(it.reg)&&avail(st)),title:'aktualna wartość → nastawa'},clean(m.OffButton));
      b.addEventListener('click',()=>{ const a=rv(st); if(a==null||typeof a==='boolean') return;
        try{ PS[plcOf(it.reg)].write(rawWrites(it,a)); }catch(msg){ alert(T(it)+': '+msg); } });
      btns.push(b);
    } else btns.push(mk(m.OffButton,m.clear,'off',null));
  }
  if(m.ResetButtonVisu==='True'&&m.ResetButton) btns.push(mk(m.ResetButton,m.reset,'rst',null));
  rowUpd.push(upd);
  const ok=avail(st)||m.set||m.clear||avail(it.reg);
  const c=it.reg?valueCells(it):null;   // the parameter itself (Address in menu.xml): value and input
  return h('div',{class:'hmi-prow mech'+(c?' val':'')+(ok?'':' na'),title:c?c.title:it.Id},h('span',{class:'hmi-lvl'},'L'+(it.Level||'0')),h('span',{class:'hmi-pn'},T(it)),
    ...(c?[c.$val,c.$in]:[]),$st,h('span',{class:'hmi-mb'},btns));
}
function valueCells(it){
  const r=it.reg, ok=avail(r), ro=RO(it)||!ok;
  const $v=h('span',{class:'hmi-pv'},'—');
  let $in=null;
  if(!ro){
    if(it.Type==='enum'){
      $in=h('select',{class:'hmi-in'},(it.Values||'').split(';').map((t,i)=>h('option',{value:String(i)},t)));
      $in.addEventListener('change',()=>writeParam(it,$in.value));
    }else{
      const inp=h('input',{class:'hmi-in',type:'text',inputmode:'decimal',placeholder:it.ValueDef||'',title:'zakres '+(it.ValueMin||'?')+' … '+(it.ValueMax||'?')+(it.ValueDef?' · domyślnie '+it.ValueDef:'')});
      const go=()=>{ if(inp.value.trim()!==''){ writeParam(it,inp.value.trim()); inp.value=''; } };
      inp.addEventListener('keydown',e=>{ if(e.key==='Enter') go(); if(e.key==='Escape') inp.value=''; });
      $in=h('span',{class:'hmi-edit'},inp,h('button',{class:'hmi-btn',type:'button',onclick:go},'Zapisz'));
    }
  }
  rowUpd.push(()=>{ const s=shown(it); $v.textContent=s==null?(ok?'—':''):s;
    if($in&&$in.tagName==='SELECT'&&document.activeElement!==$in){ const v=rawOf(it); if(v!=null) $in.value=String(typeof v==='boolean'?(v?1:0):v); } });
  return {ok,$val:h('span',{class:'hmi-pvw'},$v,h('small',null,' '+(it.Unit||''))),$in:$in||h('span'),
    title:it.Id+(r&&r.reg?' · ['+r.node+'] '+r.reg:'')+(r&&r.e?' · '+plcOf(r)+' · '+r.e:(r?' · '+why(r):''))};
}
function paramRow(it){
  if(it.mech) return mechRow(it);
  const c=valueCells(it);
  return h('div',{class:'hmi-prow'+(c.ok?'':' na'),title:c.title},
    h('span',{class:'hmi-lvl'},'L'+(it.Level||'0')),h('span',{class:'hmi-pn'},T(it)),c.$val,c.$in);
}
function listSubs(n){
  const {s,add}=subSets();
  (n.items||[]).forEach(it=>{ add(it.reg); if(it.mech){ add(it.mech.status); add(it.mech.status2); } });
  return s;
}
/* ---------- recipe from a UniTouch database (def.sqlite, read by the relay) ---------- */
const RECIPE={Id:'RECIPE',Name:'Receptura z pliku SQLite',recipe:true};
const REC_KEY='hmiRecipe';                       // {path, id, auto}
const recCfg=()=>{ try{ return JSON.parse(localStorage.getItem(REC_KEY))||{}; }catch(e){ return {}; } };
const saveRec=o=>localStorage.setItem(REC_KEY,JSON.stringify(Object.assign(recCfg(),o)));
let recDb=null, recErr='', onlyDiff=true;
const autoDone=new Set();
const PARAMS=(()=>{                              // parameter Id -> {it, group} (first occurrence in the menu)
  const m={};
  let i=0;
  (function walk(n,grp){ (n.items||[]).forEach(it=>{ if(!m[it.Id]) m[it.Id]={it,group:grp,ord:i++}; }); (n.kids||[]).forEach(k=>walk(k,grp?grp+' › '+T(k):T(k))); })(D.menu,'');
  (D.hidden||[]).forEach(it=>{ if(!m[it.Id]) m[it.Id]={it,group:'ukryte w menu HMI',ord:i++}; });
  return m;
})();
const editable=it=>avail(it.reg)&&!RO(it);
function recRows(){
  const rec=recDb&&recDb.recipes.find(r=>String(r.id)===String(recCfg().id)); if(!rec) return [];
  return Object.keys(rec.values).filter(id=>PARAMS[id]&&editable(PARAMS[id].it)).map(id=>{
    const {it,group,ord}=PARAMS[id]; return {id,it,group,ord,file:String(rec.values[id])};
  }).sort((a,b)=>a.ord-b.ord);
}
function same(it,file){
  const v=rawOf(it); if(v==null) return null;
  if(it.Type==='enum') return parseInt(file,10)===(typeof v==='boolean'?(v?1:0):v);
  const d=delta(it), f=parseFloat(String(file).replace(',','.'));
  return isFinite(f)&&Math.abs((d<1?v*d:v)-f)<(d<1?d/2:0.5);
}
function recFileText(it,file){
  if(it.Type==='enum'){ const t=(it.Values||'').split(';')[parseInt(file,10)]; return t!=null?t:file; }
  return file+(it.Unit?' '+it.Unit:'');
}
async function loadRecipes(path){
  recErr=''; recDb=null; built=null; render();
  try{
    const r=await fetch(P.relay+'/recipes?path='+encodeURIComponent(path||''));
    const j=await r.json(); if(j.error) throw (j.error==='unknown path'?'pośrednik twin_relay.py jest w starej wersji - zatrzymaj go (Ctrl+C) i uruchom ponownie':j.error);
    recDb=j; const c=recCfg();
    if(!j.recipes.some(x=>String(x.id)===String(c.id))) saveRec({id:j.current!=null?j.current:(j.recipes[0]||{}).id});
    saveRec({path:path||''});
  }catch(e){ recErr=String(e&&e.message||e); if(/fetch/i.test(recErr)) recErr='brak połączenia z pośrednikiem ('+P.relay+') - uruchom twin_relay.py'; }
  built=null; render();
}
function applyRecipe(rows,why){
  const by={}, bad=[];
  rows.forEach(x=>{ const n=plcOf(x.it.reg); try{ by[n]=Object.assign(by[n]||{},paramWrites(x.it,x.file)); }catch(msg){ bad.push(T(x.it)+': '+msg); } });
  let n=0; for(const k in by){ n+=Object.keys(by[k]).length; PS[k].write(by[k]); }
  const rec=recDb.recipes.find(r=>String(r.id)===String(recCfg().id));
  if(P.log) P.log('Receptura „'+(rec?rec.name:'?')+'”'+(why?' ('+why+')':'')+': zapis '+n+' zmiennych'+(bad.length?', pominięte '+bad.length:''),bad.length>0);
  if(bad.length) console.warn('Receptura - pominięte:',bad);
  return bad;
}
function buildRecipe(){
  const c=recCfg();
  const $path=h('input',{class:'hmi-in',type:'text',value:c.path||'',placeholder:'pusta = def.sqlite w katalogu repozytorium, np. E:\\...\\def.sqlite'});
  $path.addEventListener('keydown',e=>{ if(e.key==='Enter') loadRecipes($path.value.trim()); });
  const top=h('div',{class:'hmi-rtop'},h('span',null,'Plik bazy UniTouch'),$path,h('button',{class:'hmi-btn on',type:'button',onclick:()=>loadRecipes($path.value.trim())},'Wczytaj plik'));
  const kids=[top];
  if(recErr) kids.push(h('div',{class:'hmi-rerr'},'⚠ '+recErr));
  if(!recDb){ kids.push(h('div',{class:'note'},'Baza parametrów z panelu UniTouch (def.sqlite, tabela PARAMETERS: wiersz = receptura, kolumna = Id parametru z menu.xml). Plik czyta pośrednik twin_relay.py, tylko do odczytu.')); return kids; }
  const $sel=h('select',{class:'hmi-in'},recDb.recipes.map(r=>h('option',{value:String(r.id)},r.name+(String(r.id)===String(recDb.current)?'  (aktywna na HMI)':''))));
  $sel.value=String(c.id);
  $sel.addEventListener('change',()=>{ saveRec({id:$sel.value}); built=null; render(); });
  const $auto=h('input',{type:'checkbox'}); $auto.checked=!!c.auto;
  $auto.addEventListener('change',()=>saveRec({auto:$auto.checked}));
  const $diff=h('input',{type:'checkbox'}); $diff.checked=onlyDiff;
  $diff.addEventListener('change',()=>{ onlyDiff=$diff.checked; built=null; render(); });
  const rows=recRows();
  const $cnt=h('span',{class:'hmi-rcnt'});
  const $list=h('div',{class:'hmi-plist'});
  const checks=new Map();
  rows.forEach(x=>{
    const $chk=h('input',{type:'checkbox'}); $chk.checked=true; checks.set(x,$chk);
    const $plc=h('span',{class:'hmi-pv'},'—');
    const row=h('div',{class:'hmi-prow rec',title:x.id+' · '+plcOf(x.it.reg)+' · '+x.it.reg.e},$chk,h('span',{class:'hmi-pn'},T(x.it),h('small',null,x.group)),
      h('span',{class:'hmi-pvw'},$plc),h('span',{class:'hmi-pvw file'},recFileText(x.it,x.file)));
    $list.append(row);
    rowUpd.push(()=>{
      const s=shown(x.it); $plc.textContent=s==null?'—':s+(x.it.Unit&&x.it.Type!=='enum'?' '+x.it.Unit:'');
      const eq=same(x.it,x.file);
      row.classList.toggle('diff',eq===false); row.hidden=onlyDiff&&eq===true;
      if(eq===true&&!row.dataset.touched) $chk.checked=false;
    });
    $chk.addEventListener('change',()=>{ row.dataset.touched='1'; });
  });
  rowUpd.push(()=>{ const vis=rows.filter(x=>!$list.children[rows.indexOf(x)].hidden);
    const d=rows.filter(x=>same(x.it,x.file)===false).length, u=rows.filter(x=>same(x.it,x.file)==null).length;
    $cnt.textContent=rows.length+' parametrów FL1 i FL2 w recepturze · różnice: '+d+(u?' · bez odczytu: '+u:'')+' · pokazane: '+vis.length; });
  const go=()=>{
    const sel=rows.filter(x=>checks.get(x).checked);
    if(!sel.length) return alert('Nic nie zaznaczono');
    const ok=sel.filter(x=>liveOf(x.it.reg)), off=PLCS.filter(n=>sel.some(x=>plcOf(x.it.reg)===n&&!liveOf(x.it.reg)));
    if(!ok.length) return alert('Brak danych z PLC '+off.join(' i '));
    if(off.length&&!confirm('Brak danych z PLC '+off.join(' i ')+'. Zapisać tylko parametry drugiego sterownika?')) return;
    const bad=applyRecipe(ok,'');
    if(bad.length) alert('Pominięte ('+bad.length+'):\n'+bad.slice(0,15).join('\n'));
  };
  kids.push(h('div',{class:'hmi-rtop'},h('span',null,'Receptura'),$sel,h('button',{class:'hmi-btn on',type:'button',onclick:go},'Zapisz zaznaczone do PLC')),
    h('div',{class:'hmi-ropts'},h('label',null,$diff,' tylko różnice'),h('label',{title:'Po otwarciu symulatora, gdy most ME połączy się z PLC, wybrana receptura zapisze się sama (raz na otwarcie strony).'},$auto,' zapisz automatycznie po połączeniu z PLC'),$cnt),
    $list);
  return kids;
}
function recipeSubs(){
  const {s,add}=subSets(); recRows().forEach(x=>add(x.it.reg)); return s;
}
// automatic load at start: once per page load and controller, when its bridge is live
(function autoRecipe(){
  const c=recCfg(); if(!c.auto) return;
  let loading=false;
  PLCS.filter(n=>PS[n]).forEach(n=>PS[n].onUpdate(()=>{
    if(autoDone.has(n)||loading||!PS[n].live()) return;
    loading=true;
    (recDb?Promise.resolve():loadRecipes(c.path||'')).then(()=>{
      loading=false; if(autoDone.has(n)||!recDb) return;
      autoDone.add(n); const rows=recRows().filter(x=>plcOf(x.it.reg)===n);
      if(rows.length) applyRecipe(rows,n+', automatycznie po połączeniu');
    });
  }));
})();

// change of the open menu. Entering / leaving "Nastawy FL1 / FL2" switches the manual mode of this filler, as UniTouch does.
// The mode stays on while another tab (main screen, alarms) is shown: the menu stays open underneath.
function go(p){
  const a=path.find(x=>x.enter), b=p.find(x=>x.enter);
  if(a!==b){
    if(a&&a.exit&&!window.confirm(clean(a.exit.ConfirmText))) return;
    if(b&&!window.confirm(clean(b.enter.ConfirmText))){ if(!a) return; p=[D.menu]; }
    else if(b) writeCmds(b.enter.cmd);
    if(a&&a.exit) writeCmds(a.exit.cmd);
  }
  path=p; built=null; render();
}

function buildSettings(){
  rowUpd=[]; const n=node();
  if(n.recipe){
    const crumbs=[h('button',{class:'hmi-crumb',type:'button',onclick:()=>go([D.menu])},'Menu'),h('button',{class:'hmi-crumb',type:'button'},RECIPE.Name)];
    $screen.replaceChildren(h('div',{class:'hmi-crumbs'},crumbs),...buildRecipe());
    built=n; setSubs(recipeSubs());
    return;
  }
  const crumbs=path.map((p,i)=>h('button',{class:'hmi-crumb',type:'button',onclick:()=>go(path.slice(0,i+1))},i?T(p):'Menu'));
  let body;
  if(isList(n)) body=h('div',{class:'hmi-plist'},(n.items||[]).map(paramRow));
  else body=h('div',{class:'hmi-mgrid'},(path.length===1?[h('button',{class:'hmi-mtile rec',type:'button',onclick:()=>{ path.push(RECIPE); built=null; render(); if(!recDb&&!recErr) loadRecipes(recCfg().path||''); }},
      h('b',null,'⤓ '+RECIPE.Name),h('small',null,recDb?recDb.recipes.length+' receptur · '+recDb.path.split(/[\\/]/).pop():'def.sqlite z panelu UniTouch'))]:[]).concat(
    (n.kids||[]).map(k=>h('button',{class:'hmi-mtile',type:'button',onclick:()=>go([...path,k])},
      h('b',null,T(k)),h('small',null,isList(k)?((k.items||[]).length+' pozycji'):((k.kids||[]).length+' grup'))))));
  $screen.replaceChildren(h('div',{class:'hmi-crumbs'},crumbs),body);
  built=n;
  setSubs(isList(n)?listSubs(n):null);
}
function renderSettings(){ if(built!==node()||!$screen.querySelector('.hmi-crumbs')) buildSettings(); rowUpd.forEach(f=>f()); }

function render(){
  if(card.classList.contains('folded')) return;
  renderHeader();
  if(tab==='settings') renderSettings();
  else { if(built){ built=null; setSubs(null); } if(tab==='alarms') renderAlarms(); else renderMain(); }
  renderFooter();
  renderPopups();
}

const baseSubs=subs();
setSubs(null);
PLCS.forEach(n=>{ if(PS[n]) PS[n].onUpdate(render); });
card.querySelector('.hmi-fold').addEventListener('click',render);
render();
})();
