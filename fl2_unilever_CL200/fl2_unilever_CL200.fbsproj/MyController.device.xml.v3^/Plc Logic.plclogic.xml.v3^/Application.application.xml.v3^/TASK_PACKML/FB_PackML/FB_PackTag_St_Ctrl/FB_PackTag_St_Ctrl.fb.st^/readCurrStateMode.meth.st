__METADATA__
{
  "v3Meta": {
    "objectGuid": "f55b025c-a816-4f18-8146-f10eab9dd20a",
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
METHOD readCurrStateMode : BOOL
VAR_INPUT
END_VAR
__IMPLEMENTATION__
state.packMLMode.auto := packtag.sts.packMLMode.auto;
state.packMLMode.maintenance := packtag.sts.packMLMode.maintenance;
state.packMLMode.manual := packtag.sts.packMLMode.manual;
state.packMLMode.undefined := packtag.sts.packMLMode.undefined;
state.packMLMode.changeover:= packtag.sts.packMLMode.changeover;
state.packMLMode.cleaning:= packtag.sts.packMLMode.cleaning;
state.packMLMode.venting:= packtag.sts.packMLMode.venting;

state.packMLState.aborted := packtag.sts.packMLState.aborted;
state.packMLState.aborting := packtag.sts.packMLState.aborting;
state.packMLState.clearing := packtag.sts.packMLState.clearing;
state.packMLState.complete := packtag.sts.packMLState.complete;
state.packMLState.completing := packtag.sts.packMLState.completing;
state.packMLState.execute := packtag.sts.packMLState.execute;
state.packMLState.held := packtag.sts.packMLState.held;
state.packMLState.holding := packtag.sts.packMLState.holding;
state.packMLState.idle := packtag.sts.packMLState.idle;
state.packMLState.resetting := packtag.sts.packMLState.resetting;
state.packMLState.starting := packtag.sts.packMLState.starting;
state.packMLState.stopped := packtag.sts.packMLState.stopped;
state.packMLState.stopping := packtag.sts.packMLState.stopping;
state.packMLState.suspended := packtag.sts.packMLState.suspended;
state.packMLState.suspending := packtag.sts.packMLState.suspending;
state.packMLState.undefined := packtag.sts.packMLState.undefined;
state.packMLState.unholding := packtag.sts.packMLState.unholding;
state.packMLState.unsuspending := packtag.sts.packMLState.unsuspending;
