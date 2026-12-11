__METADATA__
{
  "v3Meta": {
    "objectGuid": "2d70bb37-fbc6-465f-b8b6-602b0c792d98",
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
FUNCTION_BLOCK FB_PackTag_St_Ctrl
VAR_INPUT
	enable : BOOL;
	cmd : PACKTAG_STRUCT;
END_VAR
VAR_OUTPUT
	state : PACKTAG_ST_CTRL_STATE_STRUCT;
END_VAR
VAR_IN_OUT
	packtag : PACKTAG_TYP;
END_VAR
VAR
	step : DINT:=0;
	timeout : TON;
	
	R_TRIG_reset: R_TRIG;
	R_TRIG_start: R_TRIG;
	R_TRIG_stop: R_TRIG;
	R_TRIG_abort: R_TRIG;
END_VAR
__IMPLEMENTATION__
readCurrStateMode();

CASE step OF
	
	0:
		clrCmd();
		IF enable THEN
			step := 10;
		END_IF
		
	10:
		R_TRIG_reset(CLK:= cmd.reset, Q=> );
		IF R_TRIG_reset.Q THEN
			clrState();
			packtag.cmd.reset := TRUE;
			step := 100;
		END_IF
		R_TRIG_start(CLK:= cmd.start, Q=> );
		IF R_TRIG_start.Q THEN
			clrState();
			packtag.cmd.start := TRUE;
			step := 200;
		END_IF
		R_TRIG_stop(CLK:= cmd.stop, Q=> );
		IF R_TRIG_stop.Q THEN
			clrState();
			packtag.cmd.stop := TRUE;
			step := 300;
		END_IF
		R_TRIG_abort(CLK:= cmd.abort, Q=> );
		IF R_TRIG_abort.Q THEN
			clrState();
			packtag.cmd.abort := TRUE;
			step := 400;
		END_IF
		
	100:
		timeout(IN:=TRUE, PT:=T#30S);
		IF packtag.sts.done.reset THEN
			timeout(IN:=FALSE, PT:=T#0S);
			packtag.cmd.reset := FALSE;
			state.error := FALSE;
			state.done := TRUE;
			step := 0;
		ELSIF packtag.sts.error.reset OR timeout.Q THEN
			step := 150;
		END_IF
		IF NOT cmd.reset THEN
			step := 150;
		END_IF
		
	150:
		timeout(IN:=FALSE, PT:=T#0S);
		packtag.cmd.reset := FALSE;
		state.done := FALSE;
		state.error := TRUE;
		step := 0;	
		
	200:
		timeout(IN:=TRUE, PT:=T#80S);
		IF packtag.sts.done.start THEN
			timeout(IN:=FALSE, PT:=T#0S);
			packtag.cmd.start := FALSE;
			state.error := FALSE;
			state.done := TRUE;
			step := 0;
		ELSIF packtag.sts.error.start OR timeout.Q THEN
			step := 250;
		END_IF
		IF NOT cmd.start THEN
			step := 250;
		END_IF
		
	250:
		timeout(IN:=FALSE, PT:=T#0S);
		packtag.cmd.start := FALSE;
		state.done := FALSE;
		state.error := TRUE;
		step := 0;
		
	300:
		timeout(IN:=TRUE, PT:=T#80S);
		IF packtag.sts.done.stop THEN
			timeout(IN:=FALSE, PT:=T#0S);
			packtag.cmd.stop := FALSE;
			state.error := FALSE;
			state.done := TRUE;
			step := 0;
		ELSIF packtag.sts.error.stop OR timeout.Q THEN
			step := 350;
		END_IF
		IF cmd.abort THEN
			step := 350;
		END_IF
		
	350:
		timeout(IN:=FALSE, PT:=T#0S);
		packtag.cmd.stop := FALSE;
		state.done := FALSE;
		state.error := TRUE;
		step := 0;
		
	400:
		timeout(IN:=TRUE, PT:=T#10S);
		IF packtag.sts.done.abort THEN
			timeout(IN:=FALSE, PT:=T#0S);
			packtag.cmd.abort := FALSE;
			state.error := FALSE;
			state.done := TRUE;
			step := 0;
		ELSIF packtag.sts.error.abort OR timeout.Q THEN
			step := 450;
		END_IF
		
	450:
		timeout(IN:=FALSE, PT:=T#0S);
		packtag.cmd.abort := FALSE;
		state.done := FALSE;
		state.error := TRUE;
		step := 0;
	
END_CASE
