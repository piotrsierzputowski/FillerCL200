__METADATA__
{
  "v3Meta": {
    "objectGuid": "381a1530-2133-46bd-98e2-a677a966d672",
    "objectTypeGuid": "6f9dac99-8de1-4efc-8465-68ac443b7d08",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
PROGRAM worker_safety
(*
	Purpose     : Decodes PDP safety status (E-stops, main air valves, unlock keys, traplocks) and drives ES12-ES14 reset/unlock key lamps.
	Called from : worker_machine
*)
VAR
	a0: BOOL;
	a8: BOOL;
	a15: BOOL;
	a16: BOOL;
	a31: BOOL;
	
	wEstopStatus1		: WORD;
	wEstopStatus2		: WORD;
	
END_VAR
__IMPLEMENTATION__
(* ################################################################################## *)
wEstopStatus1:= DWORD_TO_WORD ( ETH_PDPToFl1_safetyStatus.estopStatus );
wEstopStatus2:= DWORD_TO_WORD (SHR( ETH_PDPToFl1_safetyStatus.estopStatus,16));


machine.state.mainAirValve_pdp			:= wEstopStatus2.6;
machine.state.mainAirValve_fl			:= wEstopStatus2.7;
machine.state.mainAirValve_tank1		:= wEstopStatus2.8;
machine.state.mainAirValve_tank2		:= wEstopStatus2.9;
machine.state.mainAirValve_cap			:= wEstopStatus2.10;
machine.state.mainAirValve_tm			:= wEstopStatus2.11;
machine.state.mainAirValve_outfeeed		:= wEstopStatus2.12;
machine.state.mainAirValve_cdp			:= wEstopStatus2.13;
machine.state.mainAirValve_bunkerCdp	:= wEstopStatus2.14;
machine.state.fillerPSE_safetyOK		:= wEstopStatus2.15;
		

(* ################################################################################## *)
ETH_FL1ToPDP_KeyResetES12		:= machine.io.in.KeyResetES12;
ETH_FL1ToPDP_KeyUnlockCoverES12	:= machine.io.in.KeyUnlockCoverES12;
ETH_FL1ToPDP_KeyResetES13		:= machine.io.in.KeyResetES13;
ETH_FL1ToPDP_KeyUnlockCoverES13	:= machine.io.in.KeyUnlockCoverES13;
ETH_FL1ToPDP_KeyResetES14		:= machine.io.in.KeyResetES14;
ETH_FL1ToPDP_KeyUnlockCoverES14	:= machine.io.in.KeyUnlockCoverES14;

a0:= machine.safetyStatus.estopStatus.0;
a8:= machine.safetyStatus.estopStatus.8;
a15:= machine.safetyStatus.estopStatus.15;
a16:= machine.safetyStatus.estopStatus.16;
a31:= machine.safetyStatus.estopStatus.31;


machine.io.in.KeyUnlockCoverES01:= machine.safetyStatus.stopStatus.0;
machine.io.in.KeyUnlockCoverES02:= machine.safetyStatus.stopStatus.1;
machine.io.in.KeyUnlockCoverES03:= machine.safetyStatus.stopStatus.2;
machine.io.in.KeyUnlockCoverES04:= machine.safetyStatus.stopStatus.3;
machine.io.in.KeyUnlockCoverES05:= machine.safetyStatus.stopStatus.4;
machine.io.in.KeyUnlockCoverES06:= machine.safetyStatus.stopStatus.5;
machine.io.in.KeyUnlockCoverES07:= machine.safetyStatus.stopStatus.6;
machine.io.in.KeyUnlockCoverES08:= machine.safetyStatus.stopStatus.7;
machine.io.in.KeyUnlockCoverES09:= machine.safetyStatus.stopStatus.8;
machine.io.in.KeyUnlockCoverES10:= machine.safetyStatus.stopStatus.9;
machine.io.in.KeyUnlockCoverES11:= machine.safetyStatus.stopStatus.10;

machine.io.in.KeyUnlockCoverES15:= machine.safetyStatus.stopStatus.14;
machine.io.in.KeyUnlockCoverES16:= machine.safetyStatus.stopStatus.15;
machine.io.in.KeyUnlockCoverES17:= machine.safetyStatus.stopStatus.16;

xStopButton:= machine.io.in.KeyUnlockCoverES02 OR machine.io.in.KeyUnlockCoverES03 OR machine.io.in.KeyUnlockCoverES12 OR machine.io.in.KeyUnlockCoverES13 OR machine.io.in.KeyUnlockCoverES14;


xStopRotatorButton:= machine.io.in.KeyUnlockCoverES01 OR machine.io.in.KeyUnlockCoverES02 OR machine.io.in.KeyUnlockCoverES04 OR  
						machine.io.in.KeyUnlockCoverES05 OR machine.io.in.KeyUnlockCoverES06 OR machine.io.in.KeyUnlockCoverES07 OR
							machine.io.in.KeyUnlockCoverES08 OR machine.io.in.KeyUnlockCoverES11 OR machine.io.in.KeyUnlockCoverES12 OR machine.io.in.KeyUnlockCoverES14 OR
								machine.io.in.KeyUnlockCoverES17;

(* ######################################################################################################################### *)
machine.state.traplockStatus			:= machine.safetyStatus.traplockStatus.0 AND machine.safetyStatus.traplockStatus.1 AND
											machine.safetyStatus.traplockStatus.2 AND machine.safetyStatus.traplockStatus.3 AND
												machine.safetyStatus.traplockStatus.4 AND machine.safetyStatus.traplockStatus.5; 



(* ################################################################################## *)
machine.es12_keysLamp(
	es_Active:= machine.safetyStatus.estopStatus.12, 
	stoping:= machine.packML_u2.state.workState.stopping OR machine.MCpackMLState.stopping OR machine.FL2packMLState.stopping, 
	unlockReq:= , 
	unlocked:= (machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.idle) AND
				(machine.FL2packMLState.stopped OR machine.FL2packMLState.aborted OR machine.FL2packMLState.idle) AND
					(machine.MCpackMLState.stopped OR machine.MCpackMLState.aborted OR machine.MCpackMLState.idle),
	active:= machine.packML_u2.state.workState.starting OR machine.packML_u2.state.workState.execute OR
 				machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.suspended OR
					machine.FL2packMLState.starting OR machine.FL2packMLState.execute OR
						machine.FL2packMLState.held OR machine.FL2packMLState.suspended, 
	xEstopOK:= machine.safetyStatus.estopComplete AND machine.state.fillerPSE_safetyOK, 
	xGuardOK:= machine.safetyStatus.fillerRDY AND machine.state.fillerPSE_safetyOK AND machine.state.traplockStatus,
	xOut_ResetLed=> machine.io.out.ES12_ResetLamp, 
	xOut_StopLed=> machine.io.out.ES12_UnlockLamp);
	
(* ################################################################################## *)
machine.es13_keysLamp(
	es_Active:= machine.safetyStatus.estopStatus.13, 
	stoping:= machine.packML_u2.state.workState.stopping OR machine.MCpackMLState.stopping OR machine.FL2packMLState.stopping, 
	unlockReq:= , 
	unlocked:= (machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.idle) AND
				(machine.FL2packMLState.stopped OR machine.FL2packMLState.aborted OR machine.FL2packMLState.idle) AND
					(machine.MCpackMLState.stopped OR machine.MCpackMLState.aborted OR machine.MCpackMLState.idle),
	active:= machine.packML_u2.state.workState.starting OR machine.packML_u2.state.workState.execute OR
 				machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.suspended OR
					machine.FL2packMLState.starting OR machine.FL2packMLState.execute OR
						machine.FL2packMLState.held OR machine.FL2packMLState.suspended, 
	xEstopOK:= machine.safetyStatus.estopComplete, 
	xGuardOK:= machine.safetyStatus.fillerRDY AND machine.state.fillerPSE_safetyOK AND machine.state.traplockStatus,
	xOut_ResetLed=> machine.io.out.ES13_ResetLamp, 
	xOut_StopLed=> machine.io.out.ES13_UnlockLamp);
	
(* ################################################################################## *)
machine.es14_keysLamp(
	es_Active:= machine.safetyStatus.estopStatus.14, 
	stoping:= machine.packML_u2.state.workState.stopping OR machine.MCpackMLState.stopping OR machine.FL2packMLState.stopping, 
	unlockReq:= , 
	unlocked:= (machine.packML_u2.state.workState.stopped OR machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.idle) AND
				(machine.FL2packMLState.stopped OR machine.FL2packMLState.aborted OR machine.FL2packMLState.idle) AND
					(machine.MCpackMLState.stopped OR machine.MCpackMLState.aborted OR machine.MCpackMLState.idle),
	active:= machine.packML_u2.state.workState.starting OR machine.packML_u2.state.workState.execute OR
 				machine.packML_u2.state.workState.held OR machine.packML_u2.state.workState.suspended OR
					machine.FL2packMLState.starting OR machine.FL2packMLState.execute OR
						machine.FL2packMLState.held OR machine.FL2packMLState.suspended, 
	xEstopOK:= machine.safetyStatus.estopComplete, 
	xGuardOK:= machine.safetyStatus.fillerRDY AND machine.state.fillerPSE_safetyOK AND machine.state.traplockStatus,
	xOut_ResetLed=> machine.io.out.ES14_ResetLamp, 
	xOut_StopLed=> machine.io.out.ES14_UnlockLamp);
	
(* ################################################################################## *)
(* ################################################################################## *)

	
