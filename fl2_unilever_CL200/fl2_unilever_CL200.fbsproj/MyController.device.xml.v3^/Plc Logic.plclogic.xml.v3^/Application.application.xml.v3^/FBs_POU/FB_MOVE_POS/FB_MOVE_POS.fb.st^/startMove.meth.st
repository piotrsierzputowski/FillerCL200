__METADATA__
{
  "v3Meta": {
    "objectGuid": "fa6692ae-99cd-4f59-ab18-02d4b8b88bdd",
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
METHOD startMove
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.done				:= FALSE;
state.runing			:= FALSE;
xStop					:= FALSE;
xContinue				:= FALSE;
xRelStart				:= FALSE;
xStart					:= TRUE;

