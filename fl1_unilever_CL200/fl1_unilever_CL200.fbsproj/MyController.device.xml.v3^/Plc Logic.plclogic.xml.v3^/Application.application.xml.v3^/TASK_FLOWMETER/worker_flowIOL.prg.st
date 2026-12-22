__METADATA__
{
  "v3Meta": {
    "objectGuid": "bec3b7d2-1a86-4822-860c-c5e7309b1012",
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
PROGRAM worker_flowIOL
(*
	Purpose     : FIL-69: reads mass flow, density, temperature and totalizer of the 32 Dosimass flowmeters (IO-Link, Turck FEN20-8IOL),
	              warning "possible air in the product" when the density is below the HMI limit while dosing.
	Task        : MAST (called from POU_Main)
	Note        : dosing does not use these values, it still counts the pulses (worker_flowmeter).
*)
VAR
	inx				: INT;
	iModule			: INT;
	iPort			: INT;		// 0..7
	pbyPort			: POINTER TO BYTE;
	dwRaw			: ARRAY[0..3] OF DWORD;
	prRaw			: POINTER TO ARRAY[0..3] OF REAL;
	iVal			: INT;
	timNow			: TIME;
	timLast			: TIME;
	timCycle		: TIME;
	rDensityLimit	: REAL;
	xEnable			: BOOL;
	xDosing			: BOOL;
END_VAR
__IMPLEMENTATION__
(* ###################################################################################################################### *)
// Hardware: after adding the 4 modules in ME fill in here the first input byte (%IB) and the connection status of each module.
// Module: input assembly 103 (344 bytes, with status word), IO-Link mapping PDIN = "Direct", inputs reset on a communication error.
// Example (address from the I/O mapping of the module):
//   pbyFlowIOL[1]:= ADR(%IB1000);	xFlowIOL_ModuleOk[1]:= TRUE;	// 315A1, nozzles 1-8
//   pbyFlowIOL[2]:= ADR(%IB1344);	xFlowIOL_ModuleOk[2]:= TRUE;	// 325A1, nozzles 9-16
//   pbyFlowIOL[3]:= ADR(%IB1688);	xFlowIOL_ModuleOk[3]:= TRUE;	// 335A1, nozzles 17-24
//   pbyFlowIOL[4]:= ADR(%IB2032);	xFlowIOL_ModuleOk[4]:= TRUE;	// 345A1, nozzles 25-32

(* ###################################################################################################################### *)
timNow:= TIME();
timCycle:= timNow - timLast;
timLast:= timNow;
IF timCycle > T#1S THEN
	timCycle:= T#0S;	// first cycle, stop of the PLC
END_IF

(* ###################################################################################################################### *)
// Read: assembly 103 = status word (2 bytes), digital inputs (2), data valid DVS (2), then 32 bytes per IO-Link port
prRaw:= ADR(dwRaw);
FOR inx:= 1 TO UINT_TO_INT(MAX_NR_NOZZLES) DO
	iModule:= (inx - 1) / 8 + 1;
	iPort:= (inx - 1) MOD 8;
	flowIOL[inx].xComm:= FALSE;
	flowIOL[inx].xDensityOk:= FALSE;
	IF (iModule <= 4) THEN
		IF (pbyFlowIOL[iModule] <> 0) AND xFlowIOL_ModuleOk[iModule] THEN
			pbyPort:= pbyFlowIOL[iModule] + 4;
			flowIOL[inx].xComm:= (SHR(pbyPort^, iPort) AND 16#01) = 16#01;
			IF flowIOL[inx].xComm THEN
				// Dosimass: 4 x REAL, most significant byte first (mass flow, density, temperature, totalizer), then the device status
				pbyPort:= pbyFlowIOL[iModule] + 6 + iPort * 32;
				FOR iVal:= 0 TO 3 DO
					dwRaw[iVal]:= SHL(BYTE_TO_DWORD(pbyPort[iVal * 4]), 24) OR SHL(BYTE_TO_DWORD(pbyPort[iVal * 4 + 1]), 16) OR
						SHL(BYTE_TO_DWORD(pbyPort[iVal * 4 + 2]), 8) OR BYTE_TO_DWORD(pbyPort[iVal * 4 + 3]);
				END_FOR
				flowIOL[inx].rMassFlow:= prRaw^[0] * 1000.0;	// kg/s -> g/s
				flowIOL[inx].rDensity:= prRaw^[1];
				flowIOL[inx].rTemperature:= prRaw^[2];
				flowIOL[inx].rTotalizer:= prRaw^[3];
				flowIOL[inx].byStatus:= pbyPort[16];
				// 3.3e38 = no measurement, +-2.65e38 = out of range
				flowIOL[inx].xDensityOk:= (flowIOL[inx].rDensity >= 0.0) AND (flowIOL[inx].rDensity < 5000.0) AND
					(flowIOL[inx].byStatus <> 36) AND (flowIOL[inx].byStatus <> 37) AND (flowIOL[inx].byStatus <> 60) AND (flowIOL[inx].byStatus <> 61);
			END_IF
		END_IF
	END_IF
	IF twin_xSimInputs THEN	// digital twin: no Turck modules in the simulator
		flowIOL[inx].xComm:= NOT twin_xFlowIOL_NoComm;
		flowIOL[inx].xDensityOk:= flowIOL[inx].xComm;
		flowIOL[inx].rDensity:= SEL(inx = twin_iAirNozzle, twin_rDensity, twin_rDensityAir);
		flowIOL[inx].rTemperature:= 20.0;
		flowIOL[inx].rMassFlow:= SEL(machine.io.out.Nozzle[inx], 0.0, twin_rNozDrive * TW_BurkertK(machine.vBurkPos[inx].state.actPosition) / 10.0);
		flowIOL[inx].byStatus:= 128;
	END_IF
	IF (NOT flowIOL[inx].xComm) THEN
		flowIOL[inx].rMassFlow:= 0.0;
		flowIOL[inx].rDensity:= 0.0;
		flowIOL[inx].rTemperature:= 0.0;
		flowIOL[inx].byStatus:= 0;
	END_IF
END_FOR

(* ###################################################################################################################### *)
// Evaluation: only while the dosing module is in its cycle; not in cleaning, venting and emptying (air in the hoses is normal there)
rDensityLimit:= WORD_TO_REAL(wMB_DensityLimit);
xEnable:= (rDensityLimit > 0.0);
xDosing:= fillerMachine.dosingModule.state.inCycle AND (NOT xMB_AutoVentingStart) AND (NOT xMBRun_EmptyingTankAutoClean) AND
	(NOT machine.state.clearing) AND
	(NOT (machine.packML_u2.state.workState.execute AND (machine.packML_u2.state.workMode.cleaning OR machine.packML_u2.state.workMode.venting)));

FOR inx:= 1 TO UINT_TO_INT(MAX_NR_NOZZLES) DO
	IF (NOT xEnable) OR (inx > machine.config.iNozzleNumbers) THEN
		flowIOL[inx].timLowDensity:= T#0S;
		flowIOL[inx].timNoComm:= T#0S;
	ELSE
		// low density: time of dosing summed over the cycles, one good value during dosing clears it
		IF xDosing AND flowIOL[inx].xDensityOk AND fillerMachine.nozzleDosing[inx].param.nozzleON THEN
			IF flowIOL[inx].rDensity < rDensityLimit THEN
				flowIOL[inx].timLowDensity:= flowIOL[inx].timLowDensity + timCycle;
			ELSE
				flowIOL[inx].timLowDensity:= T#0S;
			END_IF
		END_IF
		IF flowIOL[inx].timLowDensity >= timFlowIOL_LowDensity THEN
			flowIOL[inx].timLowDensity:= T#0S;
			IF (NOT xMBErr_LowDensity) THEN
				iFlowIOL_LowNozzle:= inx;
			END_IF
			xMBErr_LowDensity:= TRUE;
		END_IF
		// no data: module missing, EtherNet/IP or IO-Link connection lost
		IF flowIOL[inx].xComm THEN
			flowIOL[inx].timNoComm:= T#0S;
		ELSE
			flowIOL[inx].timNoComm:= flowIOL[inx].timNoComm + timCycle;
			IF flowIOL[inx].timNoComm >= timFlowIOL_NoComm THEN
				flowIOL[inx].timNoComm:= T#0S;
				xMBErr_FlowIOL_Comm:= TRUE;
			END_IF
		END_IF
	END_IF
END_FOR

IF (NOT xMBErr_LowDensity) THEN
	iFlowIOL_LowNozzle:= 0;
END_IF
wMB_LowDensityNozzleNR:= INT_TO_WORD(iFlowIOL_LowNozzle);

(* ###################################################################################################################### *)
// HMI
FOR inx:= 1 TO UINT_TO_INT(MAX_NR_NOZZLES) DO
	awMB_FlowDensity[inx]:= REAL_TO_WORD(LIMIT(0.0, flowIOL[inx].rDensity, 5000.0));
	aiMB_FlowTemperature[inx]:= REAL_TO_INT(LIMIT(-100.0, flowIOL[inx].rTemperature, 300.0) * 10.0);
	aiMB_FlowRate[inx]:= REAL_TO_INT(LIMIT(-3000.0, flowIOL[inx].rMassFlow, 3000.0) * 10.0);
END_FOR

(* ###################################################################################################################### *)
