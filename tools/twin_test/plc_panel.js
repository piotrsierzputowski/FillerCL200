/* PLC live panel for the production simulator (digital twin, branch twin-simulation).
   Talks to tools/twin_test/twin_relay.py (http://127.0.0.1:8766), which talks to
   me_bridge_bg.py running inside Machine Expert (simulation, application online).
   HMI buttons write the same Modbus command bits as the real HMI; Safety writes the
   PDP safety NVL (ETH_PDPToFl1_safetyStatus), which nobody else writes in the simulator. */
(function(){
'use strict';
const RELAY='http://127.0.0.1:8766';
const card=document.getElementById('plcCard'); if(!card) return;

const PACK=['idle','starting','execute','completing','stopping','stopped','aborting','aborted','clearing','resetting','held','suspended'];
const FLAGS=['initializationRunning','initializationStatus','manualMode','active','ready','globalAlarm','emergencyDelayed','produces','startProduction','finishProduction','firstCycle'];
const WORDS=['wMB_StateMachine','wMB_StateSafety','wMB_StateManual1','wMB_StateHoldUp','wMB_StateProduction','wMB_StateValves','wMB_StateDoorsEstop'];
const SAF='ETH_PDPToFl1_safetyStatus.';
const SAF_BOOL=['fillerRDY','multicarrierRDY','bottleSorterRDY','capperRDY','capsSorterRDY','outfeedRDY','estopComplete','doorsComplete','globalReset','globalStop'];
const SAF_WORD=['estopStatus','doorsStatus','traplockStatus','stopStatus','resetStatus'];
// "everything OK" for the simulator: all RDY, e-stops and doors complete, no stop buttons pressed
const SAF_OK={fillerRDY:'TRUE',multicarrierRDY:'TRUE',bottleSorterRDY:'TRUE',capperRDY:'TRUE',capsSorterRDY:'TRUE',outfeedRDY:'TRUE',
  estopComplete:'TRUE',doorsComplete:'TRUE',globalReset:'FALSE',globalStop:'FALSE',
  estopStatus:'16#FFFFFFFF',doorsStatus:'16#FFFFFFFF',traplockStatus:'16#FFFF',stopStatus:'16#0',resetStatus:'16#0'};
const VALUES=[
  ['fillerMachine.fillerModule.drive.distep','Krok napełniacza (FB_FILLER)'],
  ['MOTIONS_DOSING.distep_WorkDosing','Krok dozowania'],
  ['N1_Axis.Axis.lrPosition','Oś belki N1 – pozycja'],
  ['N1_Axis.Axis.etAxisState','Oś belki N1 – stan'],
  ['machine.io.in.PowerOn','Wejście PowerOn'],
  ['machine.io.in.Estop_OK','Wejście Estop_OK'],
  ['machine.io.in.Guard_OK','Wejście Guard_OK'],
];
const HMI=[
  ['Nalewak',[['Start','wMBRun_StartReset.0'],['Stop','wMBStop_StartReset.0'],['Reset','wMBRun_StartReset.1'],['Abort','wMBStop_StartReset.1']]],
  ['Globalnie (FL1+FL2)',[['Start','wMBRun_StartReset.5'],['Stop','wMBStop_StartReset.5'],['Reset','wMBRun_StartReset.6'],['Abort','wMBStop_StartReset.6']]],
  ['Tryb',[['Inicjalizacja','wMBRun_Manual.15'],['Ręczny wł.','wMBRun_Manual.0'],['Ręczny wył.','wMBStop_Manual.0']]],
  ['Produkcja',[['Start produkcji','wMBStr_Production.6'],['Koniec produkcji','wMBStr_Production.7'],['Anuluj zlecenie','wMBStr_Production.12']]],
  ['Multicarrier',[['Symulacja MC wł.','wMBRun_StartReset.8'],['Symulacja MC wył.','wMBStop_StartReset.8']]],
];

let subs=[].concat(
  FLAGS.map(f=>'machine.state.'+f),
  PACK.map(p=>'machine.packML_u2.state.workState.'+p),
  ['machine.packML_u2.state.workMode.auto','machine.packML_u2.state.workMode.cleaning'],
  WORDS, VALUES.map(v=>v[0]),
  SAF_BOOL.map(b=>SAF+b), SAF_WORD.map(w=>SAF+w));
const missing=new Set();
let last=null, lastAt=0, es=null, logLines=[];

const h=(tag,attrs,...kids)=>{const e=document.createElement(tag); if(attrs)for(const k in attrs){ if(k==='class')e.className=attrs[k]; else if(k.startsWith('on'))e.addEventListener(k.slice(2),attrs[k]); else e.setAttribute(k,attrs[k]); } kids.flat().forEach(c=>e.append(c&&c.nodeType?c:document.createTextNode(c==null?'':String(c)))); return e;};
const val=e=>last&&last.vars?last.vars[e]:undefined;
const isT=v=>v==='TRUE';
const num=v=>{ if(v==null) return NaN; const s=String(v).split('#').pop(); return /^[0-9A-Fa-f_]+$/.test(s)&&String(v).includes('16#')?parseInt(s.replace(/_/g,''),16):parseFloat(s); };

function log(msg,err){ const t=new Date().toLocaleTimeString(); logLines.unshift((err?'⚠ ':'')+t+'  '+msg); logLines=logLines.slice(0,8); $log.textContent=logLines.join('\n'); }
async function post(path,body){
  try{ const r=await fetch(RELAY+path,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)}); if(!r.ok) throw new Error('HTTP '+r.status); return true; }
  catch(e){ log('Brak pośrednika twin_relay.py ('+e.message+')',true); return false; }
}
const write=obj=>post('/write',obj).then(ok=>{ if(ok) log('Zapis: '+Object.entries(obj).map(([k,v])=>k+' = '+v).join(', ')); });
const subscribe=()=>post('/subscribe',{vars:subs.filter(s=>!missing.has(s))});

/* ---------- layout ---------- */
const $stat=h('span',{class:'plc-pill'},'rozłączony');
const $info=h('span',{class:'mono plc-info'},'');
const $log=h('pre',{class:'plc-log'},'');
const $pack=h('div',{class:'plc-chips'});
const $flags=h('div',{class:'plc-chips'});
const $vals=h('div',{class:'plc-kv'});
const $words=h('div',{class:'plc-words'});
const $saf=h('div',{class:'plc-saf'});
const safInputs={};

const hmi=h('div',{class:'plc-hmi'}, HMI.map(([g,btns])=>h('div',{class:'plc-grp'},h('div',{class:'plc-gl'},g),
  h('div',{class:'plc-btns'}, btns.map(([l,e])=>h('button',{class:'btn',type:'button',title:e+' := TRUE',onclick:()=>write({[e]:'TRUE'})},l))))));

SAF_BOOL.forEach(b=>{ const i=h('input',{type:'checkbox'}); safInputs[b]=i; $saf.append(h('label',{class:'chk',title:SAF+b},i,b,h('span',{class:'plc-rb','data-e':SAF+b}))); });
SAF_WORD.forEach(w=>{ const i=h('input',{type:'text',class:'mono plc-hex',value:SAF_OK[w].replace('16#','')}); safInputs[w]=i; $saf.append(h('label',{class:'plc-wl',title:SAF+w},h('span',{class:'plc-wlt'},w),'16#',i,h('span',{class:'plc-rb','data-e':SAF+w}))); });
function safFill(o){ for(const k in o){ const i=safInputs[k]; if(!i) continue; if(i.type==='checkbox') i.checked=o[k]==='TRUE'; else i.value=o[k].replace('16#',''); } }
function safForm(){ const o={}; SAF_BOOL.forEach(b=>o[SAF+b]=safInputs[b].checked?'TRUE':'FALSE'); SAF_WORD.forEach(w=>o[SAF+w]='16#'+(safInputs[w].value.trim()||'0')); return o; }
safFill(SAF_OK);

card.append(
  h('div',{class:'plc-head'},h('h2',null,'PLC na żywo · symulator Machine Expert'),$stat,$info),
  h('div',{class:'note'},'Wymaga: symulacji w ME z zalogowaną aplikacją, skryptu me_bridge_bg.py uruchomionego w ME i pośrednika ',h('code',null,'python tools/twin_test/twin_relay.py'),'. Odczyt co ok. 0,4 s.'),
  h('div',{class:'plc-cols'},
    h('div',null,h('h3',null,'HMI'),hmi,
      h('h3',null,'Safety (PDP → FL1, zmienne sieciowe NVL)'),$saf,
      h('div',{class:'plc-btns'},
        h('button',{class:'btn primary',type:'button',onclick:()=>{safFill(SAF_OK);write(safForm());}},'Safety: wszystko OK'),
        h('button',{class:'btn',type:'button',onclick:()=>write(safForm())},'Zapisz formularz'),
        h('button',{class:'btn',type:'button',onclick:()=>{safFill({estopComplete:'FALSE',fillerRDY:'FALSE'});write(safForm());}},'E-stop'))),
    h('div',null,h('h3',null,'PackML'),$pack,h('h3',null,'machine.state'),$flags,h('h3',null,'Wartości'),$vals,h('h3',null,'Słowa stanu HMI'),$words)),
  h('h3',null,'Komunikaty'),$log);

/* ---------- render ---------- */
function chip(label,on,cls){ return h('span',{class:'plc-chip'+(on?' on':'')+(cls?' '+cls:'')},label); }
function render(){
  const age=lastAt?(Date.now()-lastAt)/1000:null;
  const live=age!=null&&age<3;
  $stat.textContent=live?'połączony':(es&&es.readyState===1?'pośrednik OK, brak danych z ME':'rozłączony');
  $stat.className='plc-pill'+(live?' ok':'');
  $info.textContent=last?`cykl #${last.seq} · ${Math.round(last.dt_ms)} ms`+(age!=null?` · ${age.toFixed(1)} s temu`:''):'';
  if(!last) return;
  $pack.replaceChildren(...PACK.map(p=>chip(p,isT(val('machine.packML_u2.state.workState.'+p)),p==='execute'?'go':(p==='aborted'||p==='stopped')?'bad':'')),
    chip('AUTO',isT(val('machine.packML_u2.state.workMode.auto')),'mode'),chip('CLEANING',isT(val('machine.packML_u2.state.workMode.cleaning')),'mode'));
  $flags.replaceChildren(...FLAGS.map(f=>chip(f,isT(val('machine.state.'+f)),f==='globalAlarm'?'bad':'')));
  $vals.replaceChildren(...VALUES.map(([e,l])=>[h('span',{title:e},l),h('span',{class:'mono'},missing.has(e)?'niedostępne':(val(e)??'—'))]).flat());
  $words.replaceChildren(...WORDS.map(w=>{ const n=num(val(w)); const bits=isNaN(n)?[]:Array.from({length:16},(_,i)=>(n>>i)&1);
    return h('div',{class:'plc-word'},h('span',{class:'mono plc-wn'},w),h('span',{class:'mono'},isNaN(n)?(missing.has(w)?'niedostępne':'—'):'16#'+n.toString(16).toUpperCase().padStart(4,'0')),
      h('span',{class:'plc-bits'},bits.map((b,i)=>h('i',{class:b?'on':'',title:w+'.'+i},String(i)))));}));
  card.querySelectorAll('.plc-rb').forEach(s=>{ const v=val(s.dataset.e); s.textContent=v==null?'':' ['+String(v).replace(/^(DWORD|WORD)#/,'')+']'; });
}

/* ---------- connection ---------- */
function connect(){
  if(es) es.close();
  es=new EventSource(RELAY+'/events');
  es.onopen=()=>{ log('Połączono z pośrednikiem, subskrypcja '+subs.length+' zmiennych'); subscribe(); };
  es.onerror=()=>{ render(); };
  es.onmessage=ev=>{
    let m; try{ m=JSON.parse(ev.data); }catch(e){ return; }
    if(m.error){
      log(m.error,true);
      const k=/cannot read '([^']+)'/.exec(m.error);
      if(k&&subs.includes(k[1])&&!missing.has(k[1])){ missing.add(k[1]); log('Pomijam niedostępną zmienną '+k[1]); subscribe(); }
      return;
    }
    last=m; lastAt=Date.now(); render();
  };
}
setInterval(render,1000);
connect();
})();
