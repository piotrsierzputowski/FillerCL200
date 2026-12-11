__METADATA__
{
  "v3Meta": {
    "objectGuid": "536ff20a-4876-47e2-842d-61ca8f3b8694",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
xMulticarrierStoped:= ETH_PackMLToFl1_MCpackMLState.aborted OR ETH_PackMLToFl1_MCpackMLState.complete OR 
						ETH_PackMLToFl1_MCpackMLState.idle OR ETH_PackMLToFl1_MCpackMLState.stopped;

MachinePacktag.Status.EquipmentInterlock.Starved:= ((machine.packML_u2.state.workState.idle) AND (NOT MachinePackTag.Status.EquipmentInterlock.Blocked) AND machine.param.fl1_production) OR xMulticarrierStoped;
																		
MachinePackTag.Status.EquipmentInterlock.Blocked := (NOT xMulticarrierStoped) AND machine.param.fl1_production;
