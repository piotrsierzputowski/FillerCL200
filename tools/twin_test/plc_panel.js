/* PLC live panel for the production simulator (digital twin, branch twin-simulation).
   Talks to tools/twin_test/twin_relay.py (http://127.0.0.1:8766), which talks to
   me_bridge_bg.py running inside Machine Expert (simulation, application online).
   HMI buttons write the same Modbus command bits as the real HMI; Safety writes the
   PDP safety NVL (ETH_PDPToFl1_ / ETH_PDPToFl2_safetyStatus), which nobody else writes in the simulator.
   Two controllers: the FL1 / FL2 buttons choose the one shown in this panel. FL1 stays connected all the time, because
   the HMI replica and the 3D view read it through window.twinPLC; window.twinPLCs holds both. */
(function(){
'use strict';
const RELAY=new URLSearchParams(location.search).get('relay')||'http://127.0.0.1:8766';   // ?relay=... for tests
const card=document.getElementById('plcCard'); if(!card) return;

const PACK=['idle','starting','execute','completing','stopping','stopped','aborting','aborted','clearing','resetting','held','suspended'];
const FLAGS=['initializationRunning','initializationStatus','manualMode','active','ready','globalAlarm','emergencyDelayed','produces','startProduction','finishProduction','firstCycle'];
const WORDS=['wMB_StateMachine','wMB_StateSafety','wMB_StateManual1','wMB_StateHoldUp','wMB_StateProduction','wMB_StateValves','wMB_StateDoorsEstop'];
const PLCS=['FL1','FL2'], PLC_KEY='plcCardPlc';
let sel=(()=>{ try{ const s=localStorage.getItem(PLC_KEY); return PLCS.includes(s)?s:'FL1'; }catch(e){ return 'FL1'; } })();
const safOf=plc=>'ETH_PDPToFl'+plc.slice(2)+'_safetyStatus.';
const SAF=()=>safOf(sel);
const SAF_BOOL=['fillerRDY','multicarrierRDY','bottleSorterRDY','capperRDY','capsSorterRDY','outfeedRDY','estopComplete','doorsComplete','globalReset','globalStop'];
const SAF_WORD=['estopStatus','doorsStatus','traplockStatus','stopStatus','resetStatus'];
// "everything OK" for the simulator: all RDY, e-stops and doors complete, no stop buttons pressed
const SAF_OK={fillerRDY:'TRUE',multicarrierRDY:'TRUE',bottleSorterRDY:'TRUE',capperRDY:'TRUE',capsSorterRDY:'TRUE',outfeedRDY:'TRUE',
  estopComplete:'TRUE',doorsComplete:'TRUE',globalReset:'FALSE',globalStop:'FALSE',
  estopStatus:'16#FFFFFFFF',doorsStatus:'16#FFFFFFFF',traplockStatus:'16#FFFF',stopStatus:'16#0',resetStatus:'16#0'};
const VALUES=[
  ['fillerMachine.fillerModule.drive.distep','Krok napełniacza (FB_FILLER)'],
  ['MOTIONS_DOSING.distep_WorkDosing','Krok dozowania'],
  ['rActPosNozzle','Oś belki N1 – pozycja'],
  ['twin_aAx[1].etState','Oś belki N1 – stan (model twin)'],
  ['twin_rTankLevel','Zbiornik – poziom symulowany [%] (woda; napływ: A i pompa zewnętrzna; odpływ: F, N z O/P/R/S lub z dyszami)'],
  ['twin_rTankQin','Zbiornik – napływ [l/s] (model twin)'],
  ['twin_rTankQout','Zbiornik – odpływ [l/s] (model twin)'],
  ['twin_rNozFlow','Dysza – średni przepływ [ml/s] (model twin: ciśnienie i pozycja Bürkerta; 0 przy zamkniętym N)'],
  ['rVolumeMeasureBuffertank_L','Zbiornik – poziom w PLC [%]'],
  ['machine.state.HH_TankLevSensor','Zbiornik – czujnik HH z PDP (TRUE = niezapełniony; symulowany: FALSE od twin_rLevelHH = 99,5 %)'],
  ['machine.tankPressure.state.xStart','Zbiornik – regulacja ciśnienia aktywna'],
  ['machine.tankPressure.state.rPressureValue','Zbiornik – ciśnienie w PLC [bar] (symulowane = zadane)'],
  ['fillerMachine.nozzleDosing[1].state.rDosingActValue','Dysza 1 – impulsy przepływomierza (model twin: 0,1 g/imp.)'],
  ['fillerMachine.nozzleDosing[1].state.valve','Dysza 1 – zawór otwarty'],
  ['machine.io.in.PowerOn','Wejście PowerOn'],
  ['machine.io.in.Estop_OK','Wejście Estop_OK'],
  ['machine.io.in.Guard_OK','Wejście Guard_OK'],
];
const HMI=[
  ['Nalewak',[['Start','wMBRun_StartReset.0'],['Stop','wMBStop_StartReset.0'],['Reset','wMBRun_StartReset.1'],['Abort','wMBStop_StartReset.1']]],
  ['Globalnie (FL1+FL2)',[['Start','wMBRun_StartReset.5'],['Stop','wMBStop_StartReset.5'],['Reset','wMBRun_StartReset.6'],['Abort','wMBStop_StartReset.6']]],
  ['Tryb',[['Inicjalizacja','wMBRun_Manual.15'],['Ręczny wł.','wMBRun_Manual.0'],['Ręczny wył.','wMBStop_Manual.0']]],
  ['Produkcja',[['Start produkcji','wMBStr_Production.6'],['Koniec produkcji','wMBStr_Production.7'],['Anuluj zlecenie','wMBStr_Production.12']]],
  ['Multicarrier (HMI)',[['Symulacja MC wł. (napełniarka pomijana)','wMBRun_StartReset.8'],['Symulacja MC wył.','wMBStop_StartReset.8'],['Interfejs MC wł.','wMBRun_StartReset.9'],['Interfejs MC wył.','wMBStop_StartReset.9']]],
];

// Alarm words (MB_StateAlarm_MFill / MB_StateAlarmTank bit order); PLC side: TWIN_TEST/GVL_Twin + worker_twinAlarmMask
const ALN={"E":[["FAULT","PLC","NozzleAxis","NozzlePositioning","PumpPositioning","ExternalPump","TampTime","LightCurtain","FillerDoor","TankFL1_AirPressure","AirPressure","TankFL2_AirPressure","EMRG_STOP","HMI_No_RDY","","Ext_Err"],["Fal_Trn","DripTray","TankOverfill","ModDoz_NOT_Rdy","ModDoz_Err","PozCentr","Centr","CollCentrNozzle","CollCentrNozzle_Pos","NoLiquid","DosingCycle","LiquidSpill","CentrLightCurtain","MainAirValveFault","TankFL1AirValveFault","TankFL2AirValveFault"],["SlideVacuumPumpFault","RotatorVacuumPumpFault","BreakValveAirPressureFL1","BreakValveAirPressureFL2","FestoCPXCommError","RotatorAxisError","RotatorTimeoutError","RotatorTorqueError","NoCommCPU","NoLiquid_AutoClean","PaxApproachSensor","pseFillerCentr_L","pseFillerCentr_M","pseFillerCentr_R","pseFillerCentr_MissingPwr","pseFillerCentr_PosDifference"],["PushMotorTimeout","PushMotorSafety","AxisPaxFeeder","PushMotorBadPos","OverloadPaxFeeder","OutSensPaxFeeder","OutfeedOverflow","ServoDV2","SensNotFoundPaxFeeder","CapperActive","CapperPush","ToMatchPaxes","BadPosPaxFeeder","Vacum","TimeoutPaxFeeder","PaxBreak"],["Nozzle01_Burkert","Nozzle02_Burkert","Nozzle03_Burkert","Nozzle04_Burkert","Nozzle05_Burkert","Nozzle06_Burkert","Nozzle07_Burkert","Nozzle08_Burkert","Nozzle09_Burkert","Nozzle10_Burkert","Nozzle11_Burkert","Nozzle12_Burkert","Nozzle13_Burkert","Nozzle14_Burkert","Nozzle15_Burkert","Nozzle16_Burkert"],["Nozzle17_Burkert","Nozzle18_Burkert","Nozzle19_Burkert","Nozzle20_Burkert","Nozzle21_Burkert","Nozzle22_Burkert","Nozzle23_Burkert","Nozzle24_Burkert","Nozzle25_Burkert","Nozzle26_Burkert","Nozzle27_Burkert","Nozzle28_Burkert","Nozzle29_Burkert","Nozzle30_Burkert","Nozzle31_Burkert","Nozzle32_Burkert"],["Nozzle01_Extended","Nozzle02_Extended","Nozzle03_Extended","Nozzle04_Extended","Nozzle05_Extended","Nozzle06_Extended","Nozzle07_Extended","Nozzle08_Extended","Nozzle09_Extended","Nozzle10_Extended","Nozzle11_Extended","Nozzle12_Extended","Nozzle13_Extended","Nozzle14_Extended","Nozzle15_Extended","Nozzle16_Extended"],["Nozzle17_Extended","Nozzle18_Extended","Nozzle19_Extended","Nozzle20_Extended","Nozzle21_Extended","Nozzle22_Extended","Nozzle23_Extended","Nozzle24_Extended","Nozzle25_Extended","Nozzle26_Extended","Nozzle27_Extended","Nozzle28_Extended","Nozzle29_Extended","Nozzle30_Extended","Nozzle31_Extended","Nozzle32_Extended"],["HNozzleDriveAxis","HNozzleDriveTimeOut","HNozzleDriveTorque","HNozzleDriveSafetySensor","HNozzleDriveCollision","CommErrorFL1","CommErrorPDP","CommErrorMC","DosingTimeVenting","NoFlowDuringVenting","","","OtherFillerInWrongPos","BurkerInitFault","WorkModeSetFault","PSERotatorCamera"],["CenterDeviceOpenSensor","CenterDeviceCloseSensor","LeakDetection","FestoCPX","FestoCPX_Burkert1","FestoCPX_Burkert2","OilFlushingTmeOut","","","","","","","","","Tank_HHLevelSesnor"]],"T":[["FAULT","PLC","TempOvr","HeatingTime","CycleTime","TankFull","PressureNoControl","TimeOut_AirpressurePump","LeakDetectioMinorPumpAL25MG06","Mixing_Failure_BMS_AL25MG01","Mixing_BKC1_AA02_BMS_BKC1_AA02","","EMRG_STOP","HMI_No_RDY","","Ext_Err"],["TankLevelSensorOFF","","MAX_LEVEL_RINSE_WATERTANK","Alcohol_Over","RinseValveX_O","RinseValveX_C","RinseValveY_O","RinseValveY_C","ProductFeedingBuffertank_O","ProductFeedingBuffertank_C","DrainValveBuffertank_O","DrainValveBuffertank_C","SafetyValveCleaning_O","SafetyValveCleaning_C","RinsewaterPressureControlBuffertank_O","RinsewaterPressureControlBuffertank_C"],["TankDrainValve_I_O","TankDrainValve_I_C","CIPValve_T_O","CIPValve_T_C","CleaningValve_O_O","CleaningValve_O_C","CleaningValve_P_O","CleaningValve_P_C","CleaningValve_R_O","CleaningValve_R_C","CleaningValve_S_O","CleaningValve_S_C","CollectorDrainValve_J1_O","CollectorDrainValve_J1_C","ProductFeedingValve_A_O","ProductFeedingValve_A_C"],["ProductFeedingValve_L_O","ProductFeedingValve_L_C","InletDrainValve_D_O","InletDrainValve_D_C","CollectorDrainValve_J2_O","CollectorDrainValve_J2_C","ManifoldValve_N_O","ManifoldValve_N_C","CollectorDrainValve_H_O","CollectorDrainValve_H_C","CollectorDrainValve_I_O","CollectorDrainValve_I_C","RinseValveZ_O","RinseValveZ_C","",""],["g_b_Tank_MBErr_Nozzle1_Valve_O","g_b_Tank_MBErr_Nozzle1_Valve_C","g_b_Tank_MBErr_Nozzle2_Valve_O","g_b_Tank_MBErr_Nozzle2_Valve_C","g_b_Tank_MBErr_Nozzle3_Valve_O","g_b_Tank_MBErr_Nozzle3_Valve_C","g_b_Tank_MBErr_Nozzle4_Valve_O","g_b_Tank_MBErr_Nozzle4_Valve_C","g_b_Tank_MBErr_Nozzle5_Valve_O","g_b_Tank_MBErr_Nozzle5_Valve_C","g_b_Tank_MBErr_Nozzle6_Valve_O","g_b_Tank_MBErr_Nozzle6_Valve_C","g_b_Tank_MBErr_Nozzle7_Valve_O","g_b_Tank_MBErr_Nozzle7_Valve_C","g_b_Tank_MBErr_Nozzle8_Valve_O","g_b_Tank_MBErr_Nozzle8_Valve_C"]]};
// in the simulator these come only from missing communication partners (PSE, PDP, FL2, MC, CPX, other CPU, HMI)
const COMM_MASK={E:{0:0x2002,2:0xF910,8:0x80E0,9:0x0038},T:{0:0x2002}};
const ALW=[].concat([...Array(10).keys()].map(i=>['E',i,'twin_wErrRaw'+i,'twin_wErrMask'+i,'wMBErr'+i]),
                    [...Array(5).keys()].map(i=>['T',i,'twin_wTankRaw'+i,'twin_wTankMask'+i,'g_W_Tank_MBErr'+i]));
// simulated feedback (PLC: TWIN_TEST/worker_twinInputs); index = bit in twin_dw*; [name, active end, idle end]; null = free bit (FIL-63)
const ELM=[['Zawór A (V1)','otwarty','zamknięty'],['Zawór D (V6)','otwarty','zamknięty'],['Zawór T (V2)','otwarty','zamknięty'],['Zawór Y (V31)','otwarty','zamknięty'],
  ['Zawór Z (V32)','otwarty','zamknięty'],['Zawór N (V25)','otwarty','zamknięty'],['Zawór O (V26)','otwarty','zamknięty'],['Zawór P (V27)','otwarty','zamknięty'],
  ['Zawór R (V28)','otwarty','zamknięty'],['Zawór S (V29)','otwarty','zamknięty'],['Zawór J1 (V10)','otwarty','zamknięty'],['Zawór J2 (V11)','otwarty','zamknięty'],
  null,null,['Centrownik','zamknięty','otwarty'],['Rynienka','wysunięta','schowana'],
  ['Powietrze FL1 (fillerRDY)','ciśnienie','zawór zamkn. (Confirm)'],['Powietrze zbiornik 1','ciśnienie','zawór zamkn. (Confirm)'],['Powietrze zbiornik 2','ciśnienie','zawór zamkn. (Confirm)']];
const SIMV=['twin_xSimInputs','twin_dwCmd','twin_dwFbActive','twin_dwFbIdle','twin_dwNoFbActive','twin_dwNoFbIdle','twin_xKeyReset','twin_xKeyUnlock'];
const AXES=[['N1','N1_Axis','oś pionowa dysz','mm'],['P1','P1_Axis','napęd poziomy','mm'],['R1','Rotator1_Axis','rotator 1','°/10'],
  ['R2','Rotator2_Axis','rotator 2','°/10'],['R3','Rotator3_Axis','rotator 3','°/10'],['R4','Rotator4_Axis','rotator 4','°/10']];
const AXM=i=>'twin_aAx['+(i+1)+']';
const AXV=['twin_xSimAxes','MOTIONS_INIT.distep_DRV_Init','MAN_INIT.distep_Work_MAN_INIT',
  'machine.state.nozzleSafetyPos','machine.state.axisYhomed','machine.state.axisPhomed','machine.state.initializationRunning']
  .concat(...AXES.slice(0,2).map((a,i)=>[AXM(i)+'.etState',AXM(i)+'.lrPos',AXM(i)+'.lrVel',AXM(i)+'.iHomeStep']));
const AXV_ROT=[].concat(...AXES.slice(2).map((a,i)=>[AXM(i+2)+'.etState',AXM(i+2)+'.lrPos',AXM(i+2)+'.lrVel',AXM(i+2)+'.iHomeStep']));   // rotators: FL1 only
const axesOf=plc=>plc==='FL1'?AXES:AXES.slice(0,2);
const ELM_FL1=14;   // from this bit on (centring, tray, air): sensors connected to FL1 only
const MCV=['twin_xSimMC','twin_iMcStep','ETH_PackMLToFl_FirstCarrierNr','ETH_PackMLToFl_LastCarrierNr','machine.state.pickPlaceMCInterface','machine.state.pickPlaceMCSimulation','worker_mcMode.distep_Work_mcMode',
  'ETH_MCToFl_SDI_In.Start[0]','ETH_MCToFl_SDI_In.Start[1]','ETH_MCToFl_SDI_In.Start[2]',
  'machine.filler_data_station.StationOut.Done[0]','machine.filler_data_station.StationOut.Done[1]','machine.filler_data_station.StationOut.Done[2]','ETH_FLToMC_SDI_Out.xSafeToMoveCarriers'];
const TWIN_SUBS=['twin_xAlarmMask'].concat(ALW.map(a=>a[2]),ALW.map(a=>a[3]),SIMV,AXV,MCV);

const subsOf=plc=>[].concat(
  TWIN_SUBS,plc==='FL1'?AXV_ROT:[],['xMBErr_FAULT','xTank_MBErr_FAULT'],
  FLAGS.map(f=>'machine.state.'+f),
  PACK.map(p=>'machine.packML_u2.state.workState.'+p),
  ['machine.packML_u2.state.workMode.auto','machine.packML_u2.state.workMode.cleaning','machine.packML_u2.state.workMode.venting','machine.packML_u2.state.workMode.emptying'],
  WORDS, VALUES.map(v=>v[0]),
  SAF_BOOL.map(b=>safOf(plc)+b), SAF_WORD.map(w=>safOf(plc)+w));
// one connection per controller
const conns={}; PLCS.forEach(n=>{ conns[n]={plc:n,last:null,lastAt:0,es:null,missing:new Set(),extra:{},listeners:[],subTimer:null}; });
const cur=()=>conns[sel];
const missing={has:e=>cur().missing.has(e)};
let logLines=[];

const h=(tag,attrs,...kids)=>{const e=document.createElement(tag); if(attrs)for(const k in attrs){ if(k==='class')e.className=attrs[k]; else if(k.startsWith('on'))e.addEventListener(k.slice(2),attrs[k]); else e.setAttribute(k,attrs[k]); } kids.flat().forEach(c=>e.append(c&&c.nodeType?c:document.createTextNode(c==null?'':String(c)))); return e;};
const valOf=(c,e)=>c.last&&c.last.vars?c.last.vars[e]:undefined;
const val=e=>valOf(cur(),e);
const isT=v=>v==='TRUE';
const num=v=>{ if(v==null) return NaN; const s=String(v).split('#').pop(); return /^[0-9A-Fa-f_]+$/.test(s)&&String(v).includes('16#')?parseInt(s.replace(/_/g,''),16):parseFloat(s); };

function log(msg,err){ const t=new Date().toLocaleTimeString(); logLines.unshift((err?'⚠ ':'')+t+'  '+msg); logLines=logLines.slice(0,8); $log.textContent=logLines.join('\n'); }
async function post(path,body){
  try{ const r=await fetch(RELAY+path,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)}); if(!r.ok) throw new Error('HTTP '+r.status); return true; }
  catch(e){ log('Brak pośrednika twin_relay.py ('+e.message+')',true); return false; }
}
const writeTo=(plc,obj)=>post('/write?plc='+plc,obj).then(ok=>{ if(ok) log('Zapis '+plc+': '+Object.entries(obj).map(([k,v])=>k+' = '+v).join(', ')); });
const write=obj=>writeTo(sel,obj);
// FL1: the list of this panel is always read; FL2: only while the panel shows FL2 (the HMI replica adds its own)
const allSubs=c=>[...new Set((c.plc==='FL1'||c.plc===sel?subsOf(c.plc):[]).concat(...Object.values(c.extra)))];
const subscribe=c=>post('/subscribe?plc='+c.plc,{vars:allSubs(c).filter(s=>!c.missing.has(s))});
// shared access for other panels of the simulator (e.g. the HMI replica, hmi_panel.js)
const api=c=>({
  plc:c.plc, val:e=>valOf(c,e), write:obj=>writeTo(c.plc,obj), isT, num, relay:RELAY,
  writeQuiet:obj=>post('/write?quiet=1&plc='+c.plc,obj),          // no log line (periodic writes, e.g. HMI ready)
  log:(msg,err)=>log(msg,err),
  missing:e=>c.missing.has(e),
  live:()=>c.lastAt&&(Date.now()-c.lastAt)<3000,
  setSubs(owner,list){ c.extra[owner]=list.slice(); clearTimeout(c.subTimer); c.subTimer=setTimeout(()=>c.es?subscribe(c):connect(c),150); },
  onUpdate(cb){ c.listeners.push(cb); },
});
window.twinPLCs={}; PLCS.forEach(n=>{ window.twinPLCs[n]=api(conns[n]); });
window.twinPLC=window.twinPLCs.FL1;

/* ---------- layout ---------- */
const $stat=h('span',{class:'plc-pill bad'},'● rozłączony');
// FIL-64: the same state in the sticky top bar of the simulator, always visible
const $top=h('button',{class:'plc-top bad',type:'button',title:'Status połączenia z symulacją PLC wybranego w panelu (pośrednik twin_relay.py + most me_bridge_bg.py w ME). Klik: przewiń do panelu PLC.',
  onclick:()=>{ setFold(false); card.scrollIntoView({behavior:'smooth',block:'start'}); }},'PLC '+sel+': rozłączony');
{ const bar=document.querySelector('header.top'); if(bar) bar.append($top); }
const STATE={ok:['połączony','połączony'],mid:['pośrednik OK, brak danych z ME','brak danych z ME'],bad:['rozłączony','rozłączony']};
const $info=h('span',{class:'mono plc-info'},'');
const $sel=h('div',{class:'plc-sel',role:'group','aria-label':'Sterownik'});
const $exch=h('span',{class:'plc-exch'},'');
let exch=null;   // state of the FL1 <-> FL2 exchange in the relay
function renderSel(){
  $sel.replaceChildren(...PLCS.map(n=>h('button',{type:'button',class:n===sel?'on':'','aria-pressed':String(n===sel),onclick:()=>choose(n)},n)));
  $exch.replaceChildren(...(!exch?[]:[h('button',{class:'btn'+(exch.on?' on':''),type:'button','aria-pressed':String(!!exch.on),
    title:'Pośrednik kopiuje zmienne sieciowe między dwoma symulowanymi sterownikami. Klik: włącz / wyłącz.',
    onclick:()=>post('/exchange',{on:!exch.on}).then(pollStatus)},'Wymiana FL1–FL2: '+(!exch.on?'wyłączona':exch.running?'działa':'czeka na oba sterowniki'))]));
}
async function pollStatus(){ let e=null; try{ const s=await (await fetch(RELAY+'/status')).json(); e=s.exchange||null; }catch(x){} 
  if(JSON.stringify([e&&e.on,e&&e.running])!==JSON.stringify([exch&&exch.on,exch&&exch.running])||!e!==!exch){ exch=e; renderSel(); } }
function choose(n){
  if(n===sel) return;
  const old=cur(); sel=n; try{ localStorage.setItem(PLC_KEY,n); }catch(e){}
  if(old.plc!=='FL1'&&!old.listeners.length){ old.es&&old.es.close(); old.es=null; old.last=null; old.lastAt=0; post('/subscribe?plc='+old.plc,{vars:[]}); }
  else if(old.plc!=='FL1') subscribe(old);
  safLabels(); renderSel(); cleared=false; if(!cur().es) connect(cur()); else subscribe(cur()); render();
}
let cleared=true;
const $log=h('pre',{class:'plc-log'},'');
const $pack=h('div',{class:'plc-chips'});
const $flags=h('div',{class:'plc-chips'});
const $vals=h('div',{class:'plc-kv'});
const $words=h('div',{class:'plc-words'});
const $saf=h('div',{class:'plc-saf'});
const safInputs={};
const $alm=h('div',{class:'plc-alm'});
const $almHead=h('div',{class:'plc-almhead'});
const hex4=n=>'16#'+(n>>>0).toString(16).toUpperCase().padStart(4,'0');
function maskOf(a){ const n=num(val(a[3])); return isNaN(n)?0:n; }
function rawOf(a){ const n=num(val(a[2])); return isNaN(n)?0:n; }
function almWrite(fn,enable){ const o={}; ALW.forEach(a=>{ const m=fn(a)&0xFFFF; if(m!==maskOf(a)) o[a[3]]=hex4(m); }); if(enable!=null) o.twin_xAlarmMask=enable?'TRUE':'FALSE'; if(Object.keys(o).length) write(o); }
const twinOk=()=>!missing.has('twin_xAlarmMask');
const $sim=h('div',{class:'plc-sim'});
const $simHead=h('div',{class:'plc-almhead'});
const hex8=n=>'16#'+(n>>>0).toString(16).toUpperCase().padStart(8,'0');
const dw=e=>{ const n=num(val(e)); return isNaN(n)?0:n>>>0; };
const $axHead=h('div',{class:'plc-almhead'});
const $ax=h('div',{class:'plc-sim'});
const HOME_STEP={0:'—',10:'ustawienie pozycji startowej',20:'przejazd do czujnika zera',30:'zakończony',99:'błąd'};
function renderAxes(){
  if(missing.has('twin_xSimAxes')){ $axHead.textContent='Brak twin_xSimAxes w PLC: skompiluj i wgraj '+sel+' z gałęzi twin-simulation.'; $ax.replaceChildren(); return; }
  const on=isT(val('twin_xSimAxes'));
  $axHead.textContent=(on?'Osie symulowane: TAK (model w PLC)':'Osie symulowane: NIE (napędy Sercos)')+
    ' · krok MOTIONS_INIT '+(val('MOTIONS_INIT.distep_DRV_Init')??'—')+
    ' · krok MAN_INIT '+(val('MAN_INIT.distep_Work_MAN_INIT')??'—')+' · N1 zbazowana '+(isT(val('machine.state.axisYhomed'))?'tak':'nie')+
    ' · P1 zbazowana '+(isT(val('machine.state.axisPhomed'))?'tak':'nie')+' · czujnik bezp. dysz '+(isT(val('machine.state.nozzleSafetyPos'))?'tak':'nie');
  const hs=i=>{ const v=num(val(AXM(i)+'.iHomeStep')); return isNaN(v)?'—':(HOME_STEP[v]||String(v)); };
  $ax.replaceChildren(h('div',{class:'plc-simrow plc-simhd'},h('span',null,'Oś'),h('span',null,'Stan (model)'),h('span',null,'Pozycja · prędkość'),h('span',null,'Homing')),
    ...axesOf(sel).map(([k,ax,lbl,u],i)=>{ const p=num(val(AXM(i)+'.lrPos')), v=num(val(AXM(i)+'.lrVel'));
      return h('div',{class:'plc-simrow'},h('span',null,k+' · '+lbl),h('span',{class:'mono'},String(val(AXM(i)+'.etState')??'—').replace(/^.*\./,'')),
        h('span',{class:'mono'},isNaN(p)?'—':p.toFixed(1)+' '+u+(isNaN(v)||v===0?'':' · '+v.toFixed(0)+'/s')),h('span',null,i<2?hs(i):'')); }));
}
const $mcHead=h('div',{class:'plc-almhead'});
const MC_STEP={0:'czeka (maszyna aktywna + interfejs MC)',4:'czeka na xSafeToMoveCarriers',5:'transport partii',10:'Start[0] → czeka na Done[0]',20:'Start[0..1] → czeka na Done[1]',30:'Start[0..2] → czeka na Done[2]'};
function renderMC(){
  if(missing.has('twin_xSimMC')){ $mcHead.textContent='Brak twin_xSimMC w PLC: skompiluj i wgraj '+sel+' z gałęzi twin-simulation.'; return; }
  const b=e=>isT(val(e))?'1':'0', st=num(val('twin_iMcStep'));
  $mcHead.textContent='Model MC: '+(isT(val('twin_xSimMC'))?'TAK':'NIE')+' · interfejs MC '+(isT(val('machine.state.pickPlaceMCInterface'))?'wł.':'WYŁ.')+
    (isT(val('machine.state.pickPlaceMCSimulation'))?' · symulacja MC (napełniarka pomijana) wł.':'')+
    ' · krok modelu '+(isNaN(st)?'—':(MC_STEP[st]||st))+' · worker_McMode '+(val('worker_mcMode.distep_Work_mcMode')??'—')+
    ' · nośniki '+(val('ETH_PackMLToFl_FirstCarrierNr')??'—')+'..'+(val('ETH_PackMLToFl_LastCarrierNr')??'—')+' · SafeToMove '+b('ETH_FLToMC_SDI_Out.xSafeToMoveCarriers')+' · Start '+[0,1,2].map(i=>b('ETH_MCToFl_SDI_In.Start['+i+']')).join('')+' · Done '+[0,1,2].map(i=>b('machine.filler_data_station.StationOut.Done['+i+']')).join('');
}
function renderSim(){
  if(!twinOk()){ $simHead.textContent='Brak GVL_Twin w PLC: skompiluj i wgraj '+sel+' z gałęzi twin-simulation.'; $sim.replaceChildren(); return; }
  const on=isT(val('twin_xSimInputs')), cmd=dw('twin_dwCmd'), fa=dw('twin_dwFbActive'), fi=dw('twin_dwFbIdle'), na=dw('twin_dwNoFbActive'), ni=dw('twin_dwNoFbIdle');
  $simHead.replaceChildren(chip(on?'wejścia z MODELU':'wejścia z modułów I/O',on,'mode'),
    chip('klucz Reset',isT(val('twin_xKeyReset'))),chip('klucz Unlock',isT(val('twin_xKeyUnlock'))));
  $sim.replaceChildren(h('div',{class:'plc-simrow plc-simhd'},h('span',null,'Element'),h('span',null,'Wysterowanie'),h('span',null,'Potwierdzenie'),h('span',null,'Usterka (brak potwierdzenia)')),
    ...ELM.map((e,i)=>{ if(!e||(sel!=='FL1'&&i>=ELM_FL1)) return ''; const [n,an,inn]=e, b=(1<<i)>>>0, c=!!(cmd&b), A=!!(fa&b), I=!!(fi&b);
      const st=A?an:(I&&inn?inn:'w ruchu / brak');
      const fb=(mask,name,label)=>h('button',{class:'btn'+((mask&b)?' on':''),type:'button',title:name+' bit '+i,
        onclick:()=>write({[name]:hex8(((mask&b)?(mask&~b):(mask|b))>>>0)})},label);
      return h('div',{class:'plc-simrow'+((c&&!A)||(!c&&inn&&!I)?' act':'')},h('span',null,n),h('span',{class:'mono'},c?'TAK':'nie'),h('span',null,st),
        h('span',{class:'plc-btns'},fb(na,'twin_dwNoFbActive',an),inn?fb(ni,'twin_dwNoFbIdle',inn):''));}));
}

const hmi=h('div',{class:'plc-hmi'}, HMI.map(([g,btns])=>h('div',{class:'plc-grp'},h('div',{class:'plc-gl'},g),
  h('div',{class:'plc-btns'}, btns.map(([l,e])=>h('button',{class:'btn',type:'button',title:e+' := TRUE',onclick:()=>write({[e]:'TRUE'})},l))))));

SAF_BOOL.forEach(b=>{ const i=h('input',{type:'checkbox'}); safInputs[b]=i; $saf.append(h('label',{class:'chk','data-s':b},i,b,h('span',{class:'plc-rb','data-e':b}))); });
SAF_WORD.forEach(w=>{ const i=h('input',{type:'text',class:'mono plc-hex',value:SAF_OK[w].replace('16#','')}); safInputs[w]=i; $saf.append(h('label',{class:'plc-wl','data-s':w},h('span',{class:'plc-wlt'},w),'16#',i,h('span',{class:'plc-rb','data-e':w}))); });
const $safTitle=document.createTextNode('');
function safLabels(){ $saf.querySelectorAll('[data-s]').forEach(l=>{ l.title=SAF()+l.dataset.s; }); $safTitle.data='Safety (PDP → '+sel+', zmienne sieciowe NVL)'; }
safLabels();
function safFill(o){ for(const k in o){ const i=safInputs[k]; if(!i) continue; if(i.type==='checkbox') i.checked=o[k]==='TRUE'; else i.value=o[k].replace('16#',''); } }
function safForm(){ const o={}; SAF_BOOL.forEach(b=>o[SAF()+b]=safInputs[b].checked?'TRUE':'FALSE'); SAF_WORD.forEach(w=>o[SAF()+w]='16#'+(safInputs[w].value.trim()||'0')); return o; }
safFill(SAF_OK);

const FOLD_KEY='plcCardFolded', SEC_KEY='plcCardSections';
// FIL-64: collapsible sections (open state per title, remembered in the browser)
const secState=(()=>{ try{ return JSON.parse(localStorage.getItem(SEC_KEY))||{}; }catch(e){ return {}; } })();
function sec(title,...kids){
  let label=title; if(Array.isArray(title)) [title,label]=title;   // [key, text node]: title that changes
  const d=h('details',{class:'plc-sec'},h('summary',null,label),...kids);
  d.open=secState[title]!==false;
  d.addEventListener('toggle',()=>{ secState[title]=d.open; try{ localStorage.setItem(SEC_KEY,JSON.stringify(secState)); }catch(e){} });
  return d;
}
const $body=h('div',{class:'plc-body'});
const $fold=h('button',{class:'plc-fold',type:'button',title:'Zwiń / rozwiń','aria-expanded':'true',onclick:()=>setFold(!card.classList.contains('folded'))},'▾');
function setFold(f){ card.classList.toggle('folded',f); $fold.setAttribute('aria-expanded',String(!f)); try{ localStorage.setItem(FOLD_KEY,f?'1':'0'); }catch(e){} }
card.append(h('div',{class:'plc-head'},$fold,h('h2',{onclick:()=>setFold(!card.classList.contains('folded'))},'PLC na żywo · symulator Machine Expert'),$sel,$stat,$info,$exch),$body);
$body.append(
  h('div',{class:'note'},'Wymaga: symulacji w ME z zalogowaną aplikacją, skryptu me_bridge_bg.py uruchomionego w ME i pośrednika ',h('code',null,'python tools/twin_test/twin_relay.py'),'. Odczyt co ok. 0,4 s.'),
  h('div',{class:'plc-cols'},
    h('div',null,sec('HMI',hmi),
      sec(['Safety (PDP → FL1, zmienne sieciowe NVL)',$safTitle],$saf,
      h('div',{class:'plc-btns'},
        h('button',{class:'btn primary',type:'button',onclick:()=>{safFill(SAF_OK);write(safForm());}},'Safety: wszystko OK'),
        h('button',{class:'btn',type:'button',onclick:()=>write(safForm())},'Zapisz formularz'),
        h('button',{class:'btn',type:'button',onclick:()=>{safFill({estopComplete:'FALSE',fillerRDY:'FALSE'});write(safForm());}},'E-stop'))),
      sec('Wejścia: potwierdzenia z modelu w PLC',$simHead,
      h('div',{class:'plc-btns'},
        h('button',{class:'btn primary',type:'button',onclick:()=>write({twin_xSimInputs:'TRUE'})},'Wejścia z modelu'),
        h('button',{class:'btn',type:'button',onclick:()=>write({twin_xSimInputs:'FALSE'})},'Wejścia z modułów'),
        h('button',{class:'btn',type:'button',onclick:()=>write({twin_dwNoFbActive:'16#0',twin_dwNoFbIdle:'16#0'})},'Usuń usterki'),
        h('button',{class:'btn',type:'button',title:'twin_xKeyReset, trzymaj min. 2 s dla auto-inicjalizacji',onclick:()=>write({twin_xKeyReset:isT(val('twin_xKeyReset'))?'FALSE':'TRUE'})},'Klucz Reset wł./wył.'),
        h('button',{class:'btn',type:'button',onclick:()=>write({twin_xKeyUnlock:isT(val('twin_xKeyUnlock'))?'FALSE':'TRUE'})},'Klucz Unlock wł./wył.')),
      $sim),
      sec('Osie (serwa Sercos, Lexium 32S)',$axHead,
      h('div',{class:'plc-btns'},
        h('button',{class:'btn primary',type:'button',title:'Symulator M262 nie podnosi Sercos: bloki TW_MC_* liczą ruch osi N1, P1 (FL1 także R1..R4) w modelu w PLC (worker_twinAxes), homing to przejazd do czujnika zera, czujnik bezpiecznej pozycji dysz z pozycji N1.',onclick:()=>write({twin_xSimAxes:'TRUE'})},'Osie symulowane'),
        h('button',{class:'btn',type:'button',onclick:()=>write({twin_xSimAxes:'FALSE'})},'Napędy Sercos')),
      $ax),
      sec('Multicarrier (model w PLC: worker_twinMC)',$mcHead,
      h('div',{class:'plc-btns'},
        h('button',{class:'btn primary',type:'button',title:'twin_xSimMC := TRUE i interfejs MC wł. (wMBRun_StartReset.9): model podaje Start[0..2] po kolei na Done stacji, watchdog MC przełącza się',
          onclick:()=>write({twin_xSimMC:'TRUE','wMBRun_StartReset.9':'TRUE'})},'Model MC + interfejs MC'),
        h('button',{class:'btn',type:'button',onclick:()=>write({twin_xSimMC:'FALSE'})},'Model MC wył.'),
        h('button',{class:'btn',type:'button',onclick:()=>write({'wMBRun_StartReset.9':'TRUE'})},'Interfejs MC wł.'),
        h('button',{class:'btn',type:'button',onclick:()=>write({'wMBStop_StartReset.9':'TRUE'})},'Interfejs MC wył.'))),
      sec('Alarmy w symulacji (maska, tylko gałąź twin-simulation)',$almHead,
      h('div',{class:'plc-btns'},
        h('button',{class:'btn primary',type:'button',title:'PSE, PDP, FL2, MC, CPX, inne CPU, HMI',onclick:()=>almWrite(a=>maskOf(a)|((COMM_MASK[a[0]]||{})[a[1]]||0),true)},'Maskuj komunikację'),
        h('button',{class:'btn',type:'button',onclick:()=>almWrite(a=>maskOf(a)|(rawOf(a)&(a[1]===0?0xFFFE:0xFFFF)),true)},'Maskuj wszystkie aktywne'),
        h('button',{class:'btn',type:'button',onclick:()=>almWrite(()=>0,false)},'Wyłącz maskę')),
      $alm)),
    h('div',null,sec('PackML',$pack),sec('machine.state',$flags),sec('Wartości',$vals),sec('Słowa stanu HMI',$words))),
  sec('Komunikaty',$log));

/* ---------- render ---------- */
function chip(label,on,cls){ return h('span',{class:'plc-chip'+(on?' on':'')+(cls?' '+cls:'')},label); }
function render(){
  const {last,lastAt,es}=cur();
  const age=lastAt?(Date.now()-lastAt)/1000:null;
  const live=age!=null&&age<3;
  const st=live?'ok':(es&&es.readyState===1?'mid':'bad');
  $stat.textContent='● '+STATE[st][0]; $stat.className='plc-pill '+st;
  $top.textContent='PLC '+sel+': '+STATE[st][1]; $top.className='plc-top '+st;
  card.dataset.conn=st;
  $info.textContent=last?`cykl #${last.seq} · ${Math.round(last.dt_ms)} ms`+(age!=null?` · ${age.toFixed(1)} s temu`:''):'';
  if(!last){ if(!cleared){ cleared=true; [$pack,$flags,$vals,$words,$sim,$ax,$alm,$simHead,$axHead,$mcHead,$almHead].forEach(e=>e.replaceChildren()); card.querySelectorAll('.plc-rb').forEach(s=>{ s.textContent=''; }); } return; }
  $pack.replaceChildren(...PACK.map(p=>chip(p,isT(val('machine.packML_u2.state.workState.'+p)),p==='execute'?'go':(p==='aborted'||p==='stopped')?'bad':'')),
    chip('AUTO',isT(val('machine.packML_u2.state.workMode.auto')),'mode'),chip('CLEANING',isT(val('machine.packML_u2.state.workMode.cleaning')),'mode'),
    chip('VENTING',isT(val('machine.packML_u2.state.workMode.venting')),'mode'),chip('EMPTYING',isT(val('machine.packML_u2.state.workMode.emptying')),'mode'));
  $flags.replaceChildren(...FLAGS.map(f=>chip(f,isT(val('machine.state.'+f)),f==='globalAlarm'?'bad':'')));
  $vals.replaceChildren(...VALUES.map(([e,l])=>[h('span',{title:e},l),h('span',{class:'mono'},missing.has(e)?'niedostępne':(val(e)??'—'))]).flat());
  $words.replaceChildren(...WORDS.map(w=>{ const n=num(val(w)); const bits=isNaN(n)?[]:Array.from({length:16},(_,i)=>(n>>i)&1);
    return h('div',{class:'plc-word'},h('span',{class:'mono plc-wn'},w),h('span',{class:'mono'},isNaN(n)?(missing.has(w)?'niedostępne':'—'):'16#'+n.toString(16).toUpperCase().padStart(4,'0')),
      h('span',{class:'plc-bits'},bits.map((b,i)=>h('i',{class:b?'on':'',title:w+'.'+i},String(i)))));}));
  renderAlarms();
  renderSim(); renderAxes(); renderMC();
  card.querySelectorAll('.plc-rb').forEach(s=>{ const v=val(SAF()+s.dataset.e); s.textContent=v==null?'':' ['+String(v).replace(/^(DWORD|WORD)#/,'')+']'; });
}

function renderAlarms(){
  if(!twinOk()){ $almHead.textContent='Brak GVL_Twin w PLC: skompiluj i wgraj '+sel+' z gałęzi twin-simulation.'; $alm.replaceChildren(); return; }
  const on=isT(val('twin_xAlarmMask'));
  $almHead.replaceChildren(chip(on?'maska WŁĄCZONA':'maska wyłączona',on,'mode'),
    chip('xMBErr_FAULT',isT(val('xMBErr_FAULT')),'bad'),chip('xTank_MBErr_FAULT',isT(val('xTank_MBErr_FAULT')),'bad'));
  const rows=[];
  ALW.forEach(a=>{ const raw=rawOf(a), m=maskOf(a);
    for(let bit=(a[1]===0?1:0);bit<16;bit++){ const bm=1<<bit; if(!((raw|m)&bm)) continue;
      const name=ALN[a[0]][a[1]][bit]||('bit '+bit), act=!!(raw&bm), msk=!!(m&bm);
      rows.push(h('div',{class:'plc-almrow'+(act&&!(msk&&on)?' act':'')},
        h('span',{class:'mono plc-wn'},a[4]+'.'+bit),h('span',{title:name},name),
        h('span',{class:'plc-almst'},act?(msk&&on?'maskowany':'AKTYWNY'):'nieaktywny'),
        h('button',{class:'btn',type:'button',title:a[3]+' bit '+bit,onclick:()=>write({[a[3]]:hex4(m^bm)})},msk?'Odmaskuj':'Maskuj'))); } });
  $alm.replaceChildren(...(rows.length?rows:[h('div',{class:'plc-wn'},'Brak aktywnych alarmów.')]));
}

/* ---------- connection ---------- */
function connect(c){
  if(c.es) c.es.close();
  const es=c.es=new EventSource(RELAY+'/events?plc='+c.plc);
  es.onopen=()=>{ log('Połączono z pośrednikiem ('+c.plc+'), subskrypcja '+allSubs(c).length+' zmiennych'); subscribe(c); };
  es.onerror=()=>{ render(); };
  es.onmessage=ev=>{
    if(c.es!==es) return;
    let m; try{ m=JSON.parse(ev.data); }catch(e){ return; }
    if(m.error){
      log(c.plc+': '+m.error,true);
      const k=/cannot read '([^']+)'/.exec(m.error);
      if(k&&allSubs(c).includes(k[1])&&!c.missing.has(k[1])){
        if(k[1]==='twin_xAlarmMask'){ TWIN_SUBS.concat(AXV_ROT).forEach(s=>c.missing.add(s)); log('Brak GVL_Twin w PLC '+c.plc+', pomijam zmienne twin_*'); }
        else { c.missing.add(k[1]); log(c.plc+': pomijam niedostępną zmienną '+k[1]); }
        subscribe(c); }
      return;
    }
    c.last=m; c.lastAt=Date.now(); if(c===cur()) render(); c.listeners.forEach(cb=>{ try{ cb(); }catch(e){ console.error(e); } });
  };
}
try{ setFold(localStorage.getItem(FOLD_KEY)==='1'); }catch(e){}
renderSel();
setInterval(render,1000);
setInterval(pollStatus,3000); pollStatus();
connect(conns.FL1); if(sel!=='FL1') connect(cur());
})();
