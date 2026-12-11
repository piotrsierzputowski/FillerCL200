__METADATA__
{
  "v3Meta": {
    "objectGuid": "39fc91a6-e822-42a5-9385-4393df32183e",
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
PROGRAM worker_order
VAR
END_VAR
__IMPLEMENTATION__
(* ############################################################################################################## *)
(* ############################################################################################################## *)
(* ############################################################################################################## *)
wCnt_Filled_L:= DINT_TO_WORD (machine.actOrderParam.diCnt_Filled);
wCnt_Filled_H:= DINT_TO_WORD (machine.actOrderParam.diCnt_Filled/16#FFFF);

wCnt_ToProduce_L:= DINT_TO_WORD (machine.actOrderParam.diCnt_ToProduce);
wCnt_ToProduce_H:= DINT_TO_WORD (machine.actOrderParam.diCnt_ToProduce/16#FFFF);

wCnt_OutProduced_L:= DINT_TO_WORD (machine.actOrderParam.diCnt_Produced);
wCnt_OutProduced_H:= DINT_TO_WORD (machine.actOrderParam.diCnt_Produced/16#FFFF);


actOrderParam:= machine.actOrderParam;
(* ############################################################################################################## *)
(* ############################################################################################################## *)
