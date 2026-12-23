__METADATA__
{
  "v3Meta": {
    "objectGuid": "2878f50b-826a-4390-b812-8f82169df571",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
worker_RotatorPump ();

wMB_vacumPumpRotator_THR_12 := REAL_TO_WORD(rotatorMachine.rotator12VacumPump.state.THR);
wMB_vacumPumpRotator_THR_34 := REAL_TO_WORD(rotatorMachine.rotator34VacumPump.state.THR);
