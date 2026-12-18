/* UniTouch HMI replica for the production simulator (digital twin, branch twin-simulation).
   Built from the UniTouch configuration by build_hmi_data.py (window.HMI_DATA): main screen (mech.xml),
   PackML footer (mechsettings.xml, Type PACKML) and alarms (alarms.xml). Registers of the simulated FL1
   controller are read / written through the PLC panel (window.twinPLC -> twin_relay.py -> me_bridge_bg.py);
   registers of other controllers (FL2, MC, PDP, cappers) are shown as unavailable.
   Settings tab: parameter menu (menu.xml) with editing; only the registers of the open list are read. */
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
const T=it=>(lang==='pl'&&D.tr[it.Id])?D.tr[it.Id]:clean(it.Header||it.Name)||it.Id;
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
const $lang=h('button',{class:'hmi-lang',type:'button',onclick:()=>{ lang=lang==='pl'?'en':'pl'; localStorage.setItem(LANG_KEY,lang); built=null; render(); }});
card.append(
  h('div',{class:'hmi-cardhead'},$fold,h('h2',{onclick:()=>setFold(!card.classList.contains('folded'))},'HMI UniTouch · replika z konfiguracji'),
    h('span',{class:'hmi-src'},(D.info&&D.info.source)||'')),
  h('div',{class:'hmi-body'},
    h('div',{class:'hmi-panel'},
      h('div',{class:'hmi-header'},h('div',{class:'hmi-logo'},'UNITouch'),$lamps,$tabs,$lang),
      $screen,$footer),
    h('div',{class:'note'},'Ekran główny (mech.xml), stopka PackML (mechsettings.xml), alarmy (alarms.xml) i menu parametrów (menu.xml) z konfiguracji UniTouch. ',
      'Rejestry sterownika FL1 są czytane i zapisywane przez most ME jak przez Modbus; pozycje innych sterowników (FL2, MC, PDP, nakrętarki) są wyszarzone. Poziomy dostępu (Level) są tylko pokazywane.')));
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
  $tabs.replaceChildren(tb('main','Praca'),tb('alarms','Alarmy',n),tb('settings','Ustawienia'));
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
function writeParam(it,valStr){
  const r=it.reg; if(!avail(r)) return;
  if(it.Type==='enum'){
    const i=parseInt(valStr,10);
    if('bit' in r) return P.write({[r.e]:i?'TRUE':'FALSE'});
    return P.write({[r.e]:String(i)});
  }
  const v=parseFloat(String(valStr).replace(',','.')); if(!isFinite(v)) return alert('Niepoprawna wartość');
  const mn=parseFloat(it.ValueMin), mx=parseFloat(it.ValueMax);
  if(isFinite(mn)&&v<mn||isFinite(mx)&&v>mx) return alert('Poza zakresem '+(it.ValueMin||'')+' … '+(it.ValueMax||''));
  const d=delta(it); let raw=Math.round(d<1?v/d:v);
  if(r.e2){ const u=raw>>>0; return P.write({[r.e]:'16#'+(u&0xFFFF).toString(16).toUpperCase(),[r.e2]:'16#'+(u>>>16).toString(16).toUpperCase()}); }
  if('bit' in r) return P.write({[r.e]:raw?'TRUE':'FALSE'});
  if(r.t==='INT') return P.write({[r.e]:String(raw)});
  if(raw<0) raw+=65536;
  P.write({[r.e]:'16#'+(raw&0xFFFF).toString(16).toUpperCase()});
}
function mechRow(it){
  const m=it.mech, st=m.status, st2=m.status2;
  const $st=h('span',{class:'hmi-pst'});
  const upd=()=>{
    if(m.StatusVisu==='False'||m.StatusVisu==='false'||!st){ $st.textContent=''; return; }
    const a=rv(st), b=st2?rv(st2):null;
    if(a==null){ $st.textContent=avail(st)?'—':''; return; }
    if(typeof a!=='boolean'){ $st.textContent=String(a); return; }
    if(st2&&b!=null){ $st.textContent=clean(a&&b?m.FullStatus:a?m.OnStatus:b?m.OffStatus:m.NoneStatus); }
    else $st.textContent=clean(a?m.OnStatus:m.OffStatus);
    $st.classList.toggle('on',a===true);
  };
  const btns=[];
  const hold=m.Type==='MECH.IMMEDIATE';
  const mk=(label,cmds,cls,confirmText)=>{
    const b=h('button',{class:'hmi-btn '+cls,type:'button',disabled:!cmds,title:(cmds||[]).map(w=>w.join(' := ')).join(', ')},clean(label));
    if(hold&&cls==='on'){ b.title+=' (przytrzymaj)';
      b.addEventListener('pointerdown',()=>send(cmds)); ['pointerup','pointerleave'].forEach(ev=>b.addEventListener(ev,()=>{ if(b.dataset.down) send(m.clear); delete b.dataset.down; }));
      b.addEventListener('pointerdown',()=>{ b.dataset.down='1'; });
    } else b.addEventListener('click',()=>send(cmds,label,confirmText));
    return b;
  };
  if(m.OnButtonVisu==='True'&&m.OnButton) btns.push(mk(m.OnButton,m.set,'on',m.Confirm==='True'?(m.ConfirmText||T(it)+'?'):null));
  if(m.OffButtonVisu==='True'&&m.OffButton&&!(hold)) btns.push(mk(m.OffButton,m.clear,'off',null));
  if(m.ResetButtonVisu==='True'&&m.ResetButton) btns.push(mk(m.ResetButton,m.reset,'rst',null));
  rowUpd.push(upd);
  const ok=avail(st)||m.set||m.clear;
  return h('div',{class:'hmi-prow mech'+(ok?'':' na'),title:it.Id},h('span',{class:'hmi-lvl'},'L'+(it.Level||'0')),h('span',{class:'hmi-pn'},T(it)),$st,h('span',{class:'hmi-mb'},btns));
}
function paramRow(it){
  if(it.mech) return mechRow(it);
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
  return h('div',{class:'hmi-prow'+(ok?'':' na'),title:it.Id+(r&&r.reg?' · ['+r.node+'] '+r.reg:'')+(r&&r.e?' · '+r.e:(r?' · '+why(r):''))},
    h('span',{class:'hmi-lvl'},'L'+(it.Level||'0')),h('span',{class:'hmi-pn'},T(it)),
    h('span',{class:'hmi-pvw'},$v,h('small',null,' '+(it.Unit||''))),$in||h('span'));
}
function listSubs(n){
  const s=new Set(); const add=r=>{ if(avail(r)){ s.add(base(r)); if(r.e2) s.add(r.e2); } };
  (n.items||[]).forEach(it=>{ add(it.reg); if(it.mech){ add(it.mech.status); add(it.mech.status2); } });
  return [...s];
}
function buildSettings(){
  rowUpd=[]; const n=node();
  const crumbs=path.map((p,i)=>h('button',{class:'hmi-crumb',type:'button',onclick:()=>{ path=path.slice(0,i+1); built=null; render(); }},i?T(p):'Menu'));
  let body;
  if(isList(n)) body=h('div',{class:'hmi-plist'},(n.items||[]).map(paramRow));
  else body=h('div',{class:'hmi-mgrid'},(n.kids||[]).map(k=>h('button',{class:'hmi-mtile',type:'button',onclick:()=>{ path.push(k); built=null; render(); }},
      h('b',null,T(k)),h('small',null,isList(k)?((k.items||[]).length+' pozycji'):((k.kids||[]).length+' grup')))));
  $screen.replaceChildren(h('div',{class:'hmi-crumbs'},crumbs),body);
  built=n;
  P.setSubs('hmi',baseSubs.concat(isList(n)?listSubs(n):[]));
}
function renderSettings(){ if(built!==node()||!$screen.querySelector('.hmi-crumbs')) buildSettings(); rowUpd.forEach(f=>f()); }

function render(){
  if(card.classList.contains('folded')) return;
  renderHeader();
  if(tab==='settings') renderSettings();
  else { if(built){ built=null; P.setSubs('hmi',baseSubs); } if(tab==='alarms') renderAlarms(); else renderMain(); }
  renderFooter();
}

const baseSubs=subs().concat(['machine.state.emergencyDelayed','machine.state.active','machine.state.globalAlarm']);
P.setSubs('hmi',baseSubs);
P.onUpdate(render);
card.querySelector('.hmi-fold').addEventListener('click',render);
render();
})();
