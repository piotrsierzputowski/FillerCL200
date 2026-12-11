__METADATA__
{
  "v3Meta": {
    "objectGuid": "3ea846d0-b142-4c12-85c8-6679e64e166e",
    "objectTypeGuid": "f8a58466-d7f6-439f-bbb8-d4600e41d099",
    "embeddedObjectTypeGuids": [
      "a9ed5b7e-75c5-4651-af16-d2c27e98cb94",
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__DECLARATION__
METHOD pumpTimeWork
VAR_INPUT
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
(* ######################################################################################################### *)
timeMaxWorkPump:= REAL_TO_TIME (param.maxTimeWork * 1000);

(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* Kontrola czasu pracy pompy *)
CASE distep_TimeWork OF

(* ###############################################*)
0:
IF state.outProductFeeding THEN
	TON_PumpOn (IN:= state.outProductFeeding AND param.extPump , PT:=timeMaxWorkPump , Q=> , ET=> );
	IF TON_PumpOn.Q THEN
		TON_PumpOn (IN:=FALSE , PT:= , Q=> , ET=> );
		state.outProductFeeding:= FALSE;
		distep_TimeWork:= 10;
	END_IF
ELSE
	TON_PumpOn (IN:=FALSE , PT:= , Q=> , ET=> );
END_IF

(* ###############################################*)
10:
TON_PumpOn (IN:=FALSE , PT:= , Q=> , ET=> );
IF NOT TON_PumpOn.Q THEN
	distep_TimeWork:= 0;//20;
END_IF

(* ###############################################*)
20:
stop ();
state.errMaxTimePump:= TRUE;
distep_TimeWork:= 0;


END_CASE


(* ######################################################################################################### *)
(* ######################################################################################################### *)
(* ######################################################################################################### *)
