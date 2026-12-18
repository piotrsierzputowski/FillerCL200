/* UniTouch HMI replica for the production simulator (digital twin, branch twin-simulation).
   Built from the UniTouch configuration by build_hmi_data.py (window.HMI_DATA): main screen (mech.xml),
   PackML footer (mechsettings.xml, Type PACKML) and alarms (alarms.xml). Registers of the simulated FL1
   controller are read / written through the PLC panel (window.twinPLC -> twin_relay.py -> me_bridge_bg.py);
   registers of other controllers (FL2, MC, PDP, cappers) are shown as unavailable.
   Stage 1: no parameter menu (menu.xml) yet. */
(function(){
'use strict';
const card=document.getElementById('hmiCard'); const D=window.HMI_DATA, P=window.twinPLC;
if(!card||!D||!P) return;

const STATES=['Undefined','Clearing','Stopped','Starting','Idle','Suspended','Execute','Stopping','Aborting','Aborted',
  'Holding','Held','Unholding','Suspending','Unsuspending','Resetting','Completing','Complete'];
const MODES={1:'Production',2:'Maintenance',3:'Manual'};
const FOOTER=['FILLER.PACKML','FILLERGL.PACKML','ROTATOR.PACKML'];   // the ones the FL1 controller serves
const FOLD_KEY='hmiCardFolded', LANG_KEY='hmiLang';

const h=(tag,attrs,...kids)=>{const e=document.createElement(tag); if(attrs)for(const k in attrs){ if(k==='class')e.className=attrs[k]; else if(k.startsWith('on'))e.addEventListener(k.slice(2),attrs[k]); else if(attrs[k]!=null&&attrs[k]!==false) e.setAttribute(k,attrs[k]); } kids.flat().forEach(c=>e.append(c&&c.nodeType?c:document.createTextNode(c==null?'':String(c)))); return e;};
const clean=t=>String(t||'').replace(/\{[a-z]\}/g,'').trim();
const T=it=>(lang==='pl'&&D.tr[it.Id])?D.tr[it.Id]:clean(it.Header)||it.Id;
let lang=localStorage.getItem(LANG_KEY)||'pl', tab='main';

/* ---------- register access: bits are read through their word (one expression per word) ---------- */
const base=r=>r&&r.e?r.e.split('.')[0]:null;
function word(e){ const n=P.num(P.val(e)); return isNaN(n)?null:n; }
function rv(r){                        // value of a resolved register: bool for bits, number for words, null if unknown
  if(!r||!r.e) return null;
  const w=word(base(r)); if(w==null) return null;
  if('bit' in r) return ((w&0xFFFF)>>r.bit&1)===1;
  if(r.e2){ const hi=word(r.e2); return hi==null?null:(hi&0xFFFF)*65536+(w&0xFFFF); }
  return w;
}
const avail=r=>!!(r&&r.e);
const why=r=>!r?'brak rejestru':(r.why||'');
function subs(){
  const s=new Set();
  const add=r=>{ if(avail(r)){ s.add(base(r)); if(r.e2) s.add(r.e2); } };
  D.main.forEach(i=>add(i.status)); D.packml.forEach(i=>add(i.status)); D.alarms.forEach(a=>add(a.status));
  return [...s];
}
function send(cmds,label,confirmText){
  if(!cmds) return;
  if(confirmText&&!window.confirm(clean(confirmText))) return;
  const o={}; cmds.forEach(([e,v])=>o[e]=v); P.write(o);
}

/* ---------- layout ---------- */
const $fold=h('button',{class:'hmi-fold',type:'button',title:'Zwiń / rozwiń',onclick:()=>setFold(!card.classList.contains('folded'))},'▾');
const $lamps=h('div',{class:'hmi-lamps'});
const $tabs=h('div',{class:'hmi-tabs'});
const $screen=h('div',{class:'hmi-screen'});
const $footer=h('div',{class:'hmi-footer'});
const $lang=h('button',{class:'hmi-lang',type:'button',onclick:()=>{ lang=lang==='pl'?'en':'pl'; localStorage.setItem(LANG_KEY,lang); render(); }});
card.append(
  h('div',{class:'hmi-cardhead'},$fold,h('h2',{onclick:()=>setFold(!card.classList.contains('folded'))},'HMI UniTouch · replika z konfiguracji'),
    h('span',{class:'hmi-src'},(D.info&&D.info.source)||'')),
  h('div',{class:'hmi-body'},
    h('div',{class:'hmi-panel'},
      h('div',{class:'hmi-header'},h('div',{class:'hmi-logo'},'UNITouch'),$lamps,$tabs,$lang),
      $screen,$footer),
    h('div',{class:'note'},'Ekran główny (mech.xml), stopka PackML (mechsettings.xml) i alarmy (alarms.xml) z konfiguracji UniTouch. ',
      'Rejestry sterownika FL1 są czytane i zapisywane przez most ME jak przez Modbus; pozycje innych sterowników (FL2, MC, PDP, nakrętarki) są wyszarzone. Menu parametrów: następny etap.')));
function setFold(f){ card.classList.toggle('folded',f); try{ localStorage.setItem(FOLD_KEY,f?'1':'0'); }catch(e){} }
try{ setFold(localStorage.getItem(FOLD_KEY)==='1'); }catch(e){}

/* ---------- screens ---------- */
function lamp(label,on,cls){ return h('span',{class:'hmi-lamp'+(on===null?' unk':on?' on '+(cls||''):'')},h('i'),label); }
function activeAlarms(){ return D.alarms.filter(a=>a.Type==='ALARM'&&a.Active!=='false'&&rv(a.status)===true); }

function renderHeader(){
  const isT=e=>P.isT(P.val(e));
  $lamps.replaceChildren(
    lamp('Zasilanie',P.live()?isT('machine.state.emergencyDelayed'):null,'ok'),
    lamp('Praca',P.live()?isT('machine.state.active'):null,'ok'),
    lamp('Alarm',P.live()?isT('machine.state.globalAlarm'):null,'bad'));
  const n=activeAlarms().length;
  const tb=(id,label,badge)=>h('button',{class:'hmi-tab'+(tab===id?' sel':''),type:'button',onclick:()=>{ tab=id; render(); }},label,badge?h('b',null,String(badge)):'');
  $tabs.replaceChildren(tb('main','Praca'),tb('alarms','Alarmy',n),h('button',{class:'hmi-tab dis',type:'button',title:'Menu parametrów (menu.xml) - następny etap',disabled:true},'Ustawienia'));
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
  if(it.OnButtonVisu==='True'&&it.OnButton) btns.push(h('button',{class:'hmi-btn on',type:'button',disabled:!it.set,title:(it.set||[]).map(w=>w.join(' := ')).join(', ')||why(st),
    onclick:()=>send(it.set,it.OnButton,it.Confirm==='True'?(it.ConfirmText||T(it)+'?'):null)},clean(it.OnButton)));
  if(it.OffButtonVisu==='True'&&it.OffButton) btns.push(h('button',{class:'hmi-btn off',type:'button',disabled:!it.clear,title:(it.clear||[]).map(w=>w.join(' := ')).join(', '),
    onclick:()=>send(it.clear,it.OffButton,null)},clean(it.OffButton)));
  if(btns.length) kids.push(h('div',{class:'hmi-mb'},btns));
  return h('div',{class:'hmi-mech'+(ok?'':' na'),title:ok?(it.Id+(st&&st.e?' · '+st.e:'')):(it.Id+': '+why(st))},kids);
}

function renderMain(){
  const cols=parseInt(D.grid.Columns||'4',10)||4;
  $screen.replaceChildren(h('div',{class:'hmi-grid',style:'grid-template-columns:repeat('+cols+',minmax(0,1fr))'},D.main.map(mechCard)));
}

function renderAlarms(){
  const act=activeAlarms(), all=D.alarms.find(a=>a.Type==='AUTOCLEAR');
  const rows=act.map(a=>h('div',{class:'hmi-al'},h('span',{class:'hmi-aid'},a.Id),h('span',null,clean(a.Header).replace(a.Id,'').trim()),
    h('button',{class:'hmi-btn',type:'button',disabled:!a.clear,title:(a.clear||[]).map(w=>w.join(' := ')).join(', '),onclick:()=>send(a.clear)},'Kasuj')));
  $screen.replaceChildren(h('div',{class:'hmi-alhead'},h('span',null,act.length?('Aktywne alarmy: '+act.length):'Brak aktywnych alarmów'),
      all&&all.clearRaw&&all.clearRaw[0]?h('button',{class:'hmi-btn on',type:'button',title:all.clearRaw[0]+' := '+all.clearRaw[1],
        onclick:()=>P.write({[all.clearRaw[0]]:'16#'+(parseInt(all.clearRaw[1],10)&0xFFFF).toString(16).toUpperCase()})},'Kasuj wszystkie'):''),
    h('div',{class:'hmi-allist'},rows),
    h('div',{class:'hmi-alnote'},'Alarmy FL1 i zbiornika 1 ('+D.alarms.filter(a=>avail(a.status)).length+' z '+D.alarms.length+'); pozostałe dotyczą FL2, zbiornika 2 i modułu dozowania.'));
}

function renderFooter(){
  $footer.replaceChildren(...FOOTER.map(id=>D.packml.find(p=>p.Id===id)).filter(Boolean).map(it=>{
    const v=rv(it.status); const s=v==null?null:(v&0xFF), m=v==null?null:((v>>8)&0xFF);
    const name=s==null?'—':(STATES[s]||('stan '+s));
    const cls=s===6?'go':(s===9||s===8)?'bad':(s===4||s===2)?'idle':'';
    const lbl={'FILLER.PACKML':'Nalewak FL1','FILLERGL.PACKML':'Globalnie','ROTATOR.PACKML':'Rotator'}[it.Id]||T(it);
    return h('div',{class:'hmi-pk'},h('div',{class:'hmi-pkl'},lbl),
      h('div',{class:'hmi-pks '+cls},name,h('small',null,m==null?'':' · '+(MODES[m]||('tryb '+m)))),
      h('div',{class:'hmi-mb'},
        h('button',{class:'hmi-btn on',type:'button',disabled:!it.set,onclick:()=>send(it.set)},it.OnButton||'START'),
        h('button',{class:'hmi-btn off',type:'button',disabled:!it.clear,onclick:()=>send(it.clear)},it.OffButton||'STOP'),
        h('button',{class:'hmi-btn rst',type:'button',disabled:!it.reset,onclick:()=>send(it.reset)},it.ResetButton||'RESET')));
  }));
}

function render(){
  if(card.classList.contains('folded')) return;
  renderHeader();
  if(tab==='alarms') renderAlarms(); else renderMain();
  renderFooter();
}

P.setSubs('hmi',subs().concat(['machine.state.emergencyDelayed','machine.state.active','machine.state.globalAlarm']));
P.onUpdate(render);
card.querySelector('.hmi-fold').addEventListener('click',render);
render();
})();
