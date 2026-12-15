__METADATA__
{
  "v3Meta": {
    "objectGuid": "d0672b64-e9bb-4727-bfbd-b3d0995f3a7a",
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
PROGRAM CLR_MAN_GO_POS
VAR
END_VAR
__IMPLEMENTATION__
(* ################################################################################################################################ *)
xMBRun_CENTR_Pos_Wait		:= FALSE;
xMBStop_CENTR_Pos_Wait	:= FALSE;
xMB_CENTR_Pos_Wait		:= FALSE;

xMBRun_CENTR_Pos_Grip		:= FALSE;
xMBStop_CENTR_Pos_Grip	:= FALSE;
xMB_CENTR_Pos_Grip		:= FALSE;

wMBRun_Disable:= wMBRun_Disable AND ( 2#1111_1111_0011_1111);
wMBStop_Disable:= wMBStop_Disable AND ( 2#1111_1111_0011_1111);

(* ################################################################################################################################ *)
xMBRun_Nozzle_Pos_Min		:= FALSE;
xMBStop_Nozzle_Pos_Min		:= FALSE;
xMB_Nozzle_Pos_Min			:= FALSE;

xMBRun_Nozzle_Pos_Mid1		:= FALSE;
xMBStop_Nozzle_Pos_Mid1	:= FALSE;
xMB_Nozzle_Pos_Mid1		:= FALSE;

xMBRun_Nozzle_Pos_Mid2		:= FALSE;
xMBStop_Nozzle_Pos_Mid2	:= FALSE;
xMB_Nozzle_Pos_Mid2		:= FALSE;

xMBRun_Nozzle_Pos_MAX		:= FALSE;
xMBStop_Nozzle_Pos_MAX		:= FALSE;
xMB_Nozzle_Pos_Max			:= FALSE;

xNozzle_Man_Cw				:= FALSE;
xNozzle_Man_Ccw				:= FALSE;

wMBRun_NozzleAxis:= wMBRun_NozzleAxis AND ( 2#1110_1111_1111_0000);
wMBStop_NozzleAxis:= wMBStop_NozzleAxis AND ( 2#1110_1111_1111_0000);

(* ################################################################################################################################ *)
xMBRun_PushPosIn		:= FALSE;
xMBStop_PushPosIn		:= FALSE;

xMBRun_PushPosOut		:= FALSE;
xMBStop_PushPosOut		:= FALSE;

wMBRun_Cleaning:= wMBRun_Cleaning AND ( 2#1111_0011_1111_1111);
wMBStop_Cleaning:= wMBStop_Cleaning AND ( 2#1111_0011_1111_1111);


(* ################################################################################################################################ *)
