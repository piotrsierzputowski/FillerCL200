__METADATA__
{
  "v3Meta": {
    "objectGuid": "ad1dc2cf-a1e7-4094-8542-3769494d5209",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* TM3DI16G_1 *)
IF NOT twin_xSimInputs THEN	// digital twin: inputs from worker_twinInputs
machine.io.in.KeyResetES12				:= iwModule_5_IW0.0;			//805
machine.io.in.KeyUnlockCoverES12			:= iwModule_5_IW0.1;			//806
machine.io.in.KeyResetES13				:= iwModule_5_IW0.2;			//807
machine.io.in.KeyUnlockCoverES13			:= iwModule_5_IW0.3;			//808
machine.io.in.KeyResetES14				:= iwModule_5_IW0.4;			//809
machine.io.in.KeyUnlockCoverES14			:= iwModule_5_IW0.5;			//810
machine.io.in.MainValveConfirm1			:= iwModule_5_IW0.6;			//811
machine.io.in.MainValveConfirm2			:= iwModule_5_IW0.7;			//812
machine.io.in.Tank2ValveConfirm1			:= iwModule_5_IW0.8;			//813
machine.io.in.Tank2ValveConfirm2			:= iwModule_5_IW0.9;			//814
machine.io.in.Tank1ValveConfirm1			:= iwModule_5_IW0.10;			//815
machine.io.in.Tank1ValveConfirm2			:= iwModule_5_IW0.11;			//816
machine.io.in.MainValveAirPressureSensor	:= iwModule_5_IW0.12;			//817
machine.io.in.TankFL2AirPressure			:= iwModule_5_IW0.13;			//818
machine.io.in.TankFL1AirPressure			:= iwModule_5_IW0.14;			//819
END_IF

(* ################################################################################################################################ *)
(* TM3DQ16TK_1 *)
qwModule_6_QW0.0				:= machine.io.out.ES12_ResetLamp;			//705
qwModule_6_QW0.1				:= machine.io.out.ES12_UnlockLamp;		//706
qwModule_6_QW0.2				:= machine.io.out.ES13_ResetLamp;			//707
qwModule_6_QW0.3				:= machine.io.out.ES13_UnlockLamp;		//708
qwModule_6_QW0.4				:= machine.io.out.ES14_ResetLamp;			//709
qwModule_6_QW0.5				:= machine.io.out.ES14_UnlockLamp;		//710
qwModule_6_QW0.8				:= machine.stacklight.lightZone1.green;//machine.io.out.A_MainInletValve;//machine.io.out.FL1_LampGreen;			//713
qwModule_6_QW0.9				:= machine.stacklight.lightZone1.white;			//714	
qwModule_6_QW0.10				:= machine.stacklight.lightZone1.red;			//715
qwModule_6_QW0.11				:= machine.stacklight.lightZone1.blue;			//716
qwModule_6_QW0.12				:= machine.stacklight.lightZone2.green;			//717
qwModule_6_QW0.13				:= machine.stacklight.lightZone2.white;			//718
qwModule_6_QW0.14				:= machine.stacklight.lightZone2.red;			//719
qwModule_6_QW0.15				:= machine.stacklight.lightZone2.blue;			//720




(* ################################################################################################################################ *)
(* TM3AI4G_2 *)
machine.io.in.PressureMeasureBuffertank				:= iiModule_9_IW0;		//
machine.io.in.VolumeMeasureBuffertank					:= iiModule_9_IW1;		//
(* ################################################################################################################################ *)
(* TM3AQ4G *)
qiModule_10_QW0				:= iAdjValvePressureControl;		//


(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)




(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)



(* ################################################################################################################################ *)
(* TM3DI16G_1 *)
IF NOT twin_xSimInputs THEN	// digital twin: inputs from worker_twinInputs
machine.io.in.NozzleBreakFL1AirPressure	:= iwModule_11_IW0.0;			//1805
machine.io.in.NozzleBreakFL2AirPressure	:= iwModule_11_IW0.1;			//1806
machine.io.in.H_SprayballValveClose		:= iwModule_11_IW0.4;			//1813
machine.io.in.H_SprayballValveOpen		:= iwModule_11_IW0.5;			//1814
machine.io.in.I_SprayballValveClose		:= iwModule_11_IW0.6;			//1815
machine.io.in.I_SprayballValveOpen		:= iwModule_11_IW0.7;			//1816
END_IF

qwModule_12_QW0.0:=machine.io.out.ExternalPump;
qwModule_12_QW0.1:=FALSE;
qwModule_12_QW0.2:=FALSE;
qwModule_12_QW0.3:=FALSE;
qwModule_12_QW0.4:=FALSE;
qwModule_12_QW0.5:=machine.io.out.K_cleaningValve;
qwModule_12_QW0.6:=FALSE;
qwModule_12_QW0.7:=FALSE;
qwModule_12_QW0.8:=FALSE;
qwModule_12_QW0.9:=FALSE;
qwModule_12_QW0.10:=FALSE;
qwModule_12_QW0.11:=FALSE;
qwModule_12_QW0.12:=FALSE;
qwModule_12_QW0.13:=FALSE;
qwModule_12_QW0.14:=FALSE;
qwModule_12_QW0.15:=machine.io.out.AirpressureFeedingBuffertank;

(*
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)

*)

worker_twinInputs ();	// digital twin: simulated feedback (replaces inputs only while twin_xSimInputs)
