__METADATA__
{
  "v3Meta": {
    "objectGuid": "4d9cd485-5511-470a-ab49-e2d2a290069e",
    "objectTypeGuid": "8ac092e5-3128-4e26-9e7e-11016c6684f2",
    "embeddedObjectTypeGuids": [
      "3b83b776-fb25-43b8-99f2-3c507c9143fc"
    ],
    "properties": {},
    "subObjects": {}
  }
}
__IMPLEMENTATION__
// FIL-30a: FL2 executes only the abort command of FL1, the other commands are only answered
IF (NOT ETH_FL1ToFL2_Cmd.abortCmd) THEN
	ETH_FL2ToFL1_Ack.abortDone:= FALSE;
	ETH_FL2ToFL1_Ack.abortError:= FALSE;
ELSIF machine.packML_u2.state.workState.aborted THEN
	ETH_FL2ToFL1_Ack.abortDone:= TRUE;
	ETH_FL2ToFL1_Ack.abortError:= FALSE;
END_IF

IF (NOT ETH_FL1ToFL2_Cmd.resetCmd) THEN
	ETH_FL2ToFL1_Ack.resetDone:= FALSE;
	ETH_FL2ToFL1_Ack.resetError:= FALSE;
ELSIF (NOT worker_Filler_packTagStCtrl.xResetFromAborted) AND machine.packML_u2.state.workState.idle THEN
	ETH_FL2ToFL1_Ack.resetDone:= TRUE;
	ETH_FL2ToFL1_Ack.resetError:= FALSE;
ELSIF worker_Filler_packTagStCtrl.xResetFromAborted AND machine.packML_u2.state.workState.stopped THEN
	ETH_FL2ToFL1_Ack.resetDone:= TRUE;
	ETH_FL2ToFL1_Ack.resetError:= FALSE;
ELSIF machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.aborting THEN
	ETH_FL2ToFL1_Ack.resetDone:= FALSE;
	ETH_FL2ToFL1_Ack.resetError:= TRUE;
END_IF

IF (NOT ETH_FL1ToFL2_Cmd.startCmd) THEN
	ETH_FL2ToFL1_Ack.startDone:= FALSE;
	ETH_FL2ToFL1_Ack.startError:= FALSE;
ELSIF machine.packML_u2.state.workState.execute THEN
	ETH_FL2ToFL1_Ack.startDone:= TRUE;
	ETH_FL2ToFL1_Ack.startError:= FALSE;
ELSIF machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.aborting THEN
	ETH_FL2ToFL1_Ack.startDone:= FALSE;
	ETH_FL2ToFL1_Ack.startError:= TRUE;
END_IF

IF (NOT ETH_FL1ToFL2_Cmd.stopCmd) THEN
	ETH_FL2ToFL1_Ack.stopDone:= FALSE;
	ETH_FL2ToFL1_Ack.stopError:= FALSE;
ELSIF machine.packML_u2.state.workState.stopped THEN
	ETH_FL2ToFL1_Ack.stopDone:= TRUE;
	ETH_FL2ToFL1_Ack.stopError:= FALSE;
ELSIF machine.packML_u2.state.workState.aborted OR machine.packML_u2.state.workState.aborting THEN
	ETH_FL2ToFL1_Ack.stopDone:= FALSE;
	ETH_FL2ToFL1_Ack.stopError:= TRUE;
END_IF
