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
xIn_KeyResetES12				:= iwModule_5_IW0.0;			//805
xIn_KeyUnlockCoverES12			:= iwModule_5_IW0.1;			//806
xIn_KeyResetES13				:= iwModule_5_IW0.2;			//807
xIn_KeyUnlockCoverES13			:= iwModule_5_IW0.3;			//808
xIn_KeyResetES14				:= iwModule_5_IW0.4;			//809
xIn_KeyUnlockCoverES14			:= iwModule_5_IW0.5;			//810

(* ################################################################################################################################ *)
(* TM3DQ16TK_1 *)
qwModule_6_QW0.0				:= xOut_ES12_ResetLamp;			//705
qwModule_6_QW0.1				:= xOut_ES12_UnlockLamp;		//706
qwModule_6_QW0.2				:= xOut_ES13_ResetLamp;			//707
qwModule_6_QW0.3				:= xOut_ES13_UnlockLamp;		//708
qwModule_6_QW0.4				:= xOut_ES14_ResetLamp;			//709
qwModule_6_QW0.5				:= xOut_ES14_UnlockLamp;		//710
qwModule_6_QW0.8				:= xOut_FL1_LampGreen;			//713
qwModule_6_QW0.9				:= xOut_FL1_LampWhite;			//714	
qwModule_6_QW0.10				:= xOut_FL1_LampRed;			//715
qwModule_6_QW0.11				:= xOut_FL1_LampBlue;			//716
qwModule_6_QW0.12				:= xOut_FL2_LampGreen;			//717
qwModule_6_QW0.13				:= xOut_FL2_LampWhite;			//718
qwModule_6_QW0.14				:= xOut_FL2_LampRed;			//719
qwModule_6_QW0.15				:= xOut_FL2_LampBlue;			//720

(* ################################################################################################################################ *)



(* ################################################################################################################################ *)
(* TM3AI4G_2 *)
iIn_PressureMeasureBuffertank				:= iiModule_9_IW0;		//
iIn_VolumeMeasureBuffertank					:= iiModule_9_IW1;		//
(* ################################################################################################################################ *)
(* TM3AQ4G *)
qiModule_10_QW0				:= iAdjValvePressureControl;		//


(* ################################################################################################################################ *)
(* TM3DI16G_1 *)


(* ################################################################################################################################ *)
(* TM3DI16 *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)



(* ################################################################################################################################ *)
(* TM3DI16G_1 *)
xIn_H_SprayballValveClose		:= iwModule_11_IW0.4;			//1813
xIn_H_SprayballValveOpen		:= iwModule_11_IW0.5;			//1814
xIn_I_SprayballValveClose		:= iwModule_11_IW0.6;			//1815
xIn_I_SprayballValveOpen		:= iwModule_11_IW0.7;			//1816

qwModule_12_QW0.0:=xOut_ExternalPump;
qwModule_12_QW0.1:=FALSE;
qwModule_12_QW0.2:=FALSE;
qwModule_12_QW0.3:=FALSE;
qwModule_12_QW0.4:=FALSE;
qwModule_12_QW0.5:=xOut_K_cleaningValve;
qwModule_12_QW0.6:=FALSE;
qwModule_12_QW0.7:=FALSE;
qwModule_12_QW0.8:=FALSE;
qwModule_12_QW0.9:=FALSE;
qwModule_12_QW0.10:=FALSE;
qwModule_12_QW0.11:=FALSE;
qwModule_12_QW0.12:=FALSE;
qwModule_12_QW0.13:=FALSE;
qwModule_12_QW0.14:=FALSE;
qwModule_12_QW0.15:=xOut_AirpressureFeedingBuffertank;

(*
(* ################################################################################################################################ *)
(* ################################################################################################################################ *)

*)

