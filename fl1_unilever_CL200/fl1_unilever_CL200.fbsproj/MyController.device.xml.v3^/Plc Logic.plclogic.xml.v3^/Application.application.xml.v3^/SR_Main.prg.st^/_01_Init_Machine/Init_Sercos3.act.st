__METADATA__
{
  "v3Meta": {
    "objectGuid": "a3a92fe0-696f-47e3-9ad4-75c0e8579ffc",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// Initialisation of the servo drives on Sercos III

// Cyclic calls outside the CASE sequence

// Initialisation sequence
CASE diInitSercos3State OF
	// -----------------------
	0: // Start init, Sercos to phase NRT (non-real-time communication, -1) to set nodes parameters
		SercosMaster.SercosPhaseChanger.DesiredPhase := etSercosPhaseSet;
		xInitSercos3Done := FALSE;
		xInitSercos3Error := FALSE;
		etSercosPhaseSet := S3M.ET_SercosPhase.NRT;
		IF g_xSercos3SimulatedMode THEN
			diInitSercos3State := 3000;
		ELSIF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.NRT THEN
			diInitSercos3State := 20;
		END_IF
	// -----------------------
	20: // Sercos to operational phase CP4 (phase 4) 
		etSercosPhaseSet := S3M.ET_SercosPhase.Phase4;
		SercosMaster.SercosPhaseChanger.DesiredPhase := etSercosPhaseSet;
		IF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Phase4 THEN
			diInitSercos3State := 100;
		ELSIF SercosMaster.SercosPhaseChanger.ActualState = S3M.ET_SercosState.Error THEN
			diInitSercos3State := 2000;
		END_IF
	// -----------------------		
	100: // Init done successfully  
		xInitSercos3Done := TRUE;
	// -----------------------		
	2000: // Init done with error  
		xInitSercos3Done := FALSE;
		xInitSercos3Error := TRUE;
		etSercosPhaseSet := S3M.ET_SercosPhase.NRT;
	// -----------------------		
	3000: // Init done when simulated devices  
		xInitSercos3Done := TRUE;
		etSercosPhaseSet := S3M.ET_SercosPhase.NRT;

END_CASE



(*
_DCOMopmd_act Active operating mode
-6 / Manual Tuning / Autotuning: ManualTuning / Autotuning
-3 / Motion Sequence: Motion Sequence
-2 / Electronic Gear: Electronic Gear
-1 / Jog: Jog
0 / Reserved: Reserved
1 / Profile Position: Profile Position
3 / Profile Velocity: Profile Velocity
4 / Profile Torque: Profile Torque
6 / Homing: Homing
7 / Interpolated Position: Interpolated Position
8 / Cyclic Synchronous Position: Cyclic Synchronous Position
9 / Cyclic Synchronous Velocity: Cyclic Synchronous Velocity
10 / Cyclic Synchronous Torque: Cyclic Synchronous Torque
Type: Signed decimal - 2 bytes
unit, min, default, max: -, -6, -, 10
INT16
R/-
--
Modbus 6920
IDN P-0-3027.0.4

-------------------
DCOMopmode Operating mode
-6 / Manual Tuning / Autotuning: Manual Tuning or Autotuning
-1 / Jog: Jog
0 / Reserved: Reserved
6 / Homing: Homing
8 / Cyclic Synchronous Position: Cyclic Synchronous Position
9 / Cyclic Synchronous Velocity: Cyclic Synchronous Velocity
10 / Cyclic Synchronous Torque: Cyclic Synchronous Torque
Type: Signed decimal - 2 bytes
Write access: CP2, CP3, CP4
Changed settings become active immediately.
unit, min, default, max: -, -6, -, 10
INT16
R/W
--
Modbus 6918
IDN P-0-3027.0.3


-----------------
DEVcmdinterf
ConF → ACGnonE
dEVC
Specification of the control mode
2 / Fieldbus Control Mode / FbuS : Fieldbus control mode
Type: Unsigned decimal - 2 bytes
Write access: CP2, CP3, CP4
Setting can only be changed if power stage is disabled.
Changed settings become active the next time the product is switched on.
unit, min, default, max: ----
UINT16
R/W
per.
-
Modbus 1282
IDN P-0-3005.0.1
10 Parameters LXM32S
426

*)

