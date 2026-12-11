__METADATA__
{
  "v3Meta": {
    "objectGuid": "9812c995-f043-48c2-afa8-ef1dec7a2fb6",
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
METHOD PUBLIC triggProductsCount
VAR_INPUT
	infeed : DINT;
	success : DINT;
END_VAR
VAR 
	prodOK : DINT;
	prodNOK : DINT;
END_VAR
__IMPLEMENTATION__
prodOK := 0;
prodNOK := 0;

IF success > 0 AND success <= infeed THEN prodOK := success; END_IF
IF infeed > 0 THEN prodNOK := infeed - prodOK; END_IF

state.statistics.prodProcessedCount := state.statistics.prodProcessedCount + prodOK;
state.statistics.prodDefectiveCount := state.statistics.prodDefectiveCount + prodNOK;
