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
xMBRun_CENTR_Poz_Ocz		:= FALSE;
xMBStop_CENTR_Poz_Ocz	:= FALSE;
xMB_CENTR_Poz_Ocz		:= FALSE;

xMBRun_CENTR_Poz_Chw		:= FALSE;
xMBStop_CENTR_Poz_Chw	:= FALSE;
xMB_CENTR_Poz_Chw		:= FALSE;

R40059:= R40059 AND ( 2#1111_1111_0011_1111);
R40060:= R40060 AND ( 2#1111_1111_0011_1111);

(* ################################################################################################################################ *)
xMBRun_Wyl_Poz_Min		:= FALSE;
xMBStop_Wyl_Poz_Min		:= FALSE;
xMB_Wyl_Poz_Min			:= FALSE;

xMBRun_Wyl_Poz_Posr1		:= FALSE;
xMBStop_Wyl_Poz_Posr1	:= FALSE;
xMB_Wyl_Poz_Posr1		:= FALSE;

xMBRun_Wyl_Poz_Posr2		:= FALSE;
xMBStop_Wyl_Poz_Posr2	:= FALSE;
xMB_Wyl_Poz_Posr2		:= FALSE;

xMBRun_Wyl_Poz_Max		:= FALSE;
xMBStop_Wyl_Poz_Max		:= FALSE;
xMB_Wyl_Poz_Max			:= FALSE;

xNozzle_Man_Cw				:= FALSE;
xNozzle_Man_Ccw				:= FALSE;

R40057:= R40057 AND ( 2#1110_1111_1111_0000);
R40058:= R40058 AND ( 2#1110_1111_1111_0000);

(* ################################################################################################################################ *)
xMBRun_PushPosIn		:= FALSE;
xMBStop_PushPosIn		:= FALSE;

xMBRun_PushPosOut		:= FALSE;
xMBStop_PushPosOut		:= FALSE;

R40081:= R40081 AND ( 2#1111_0011_1111_1111);
R40082:= R40082 AND ( 2#1111_0011_1111_1111);


(* ################################################################################################################################ *)
