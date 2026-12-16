PROGRAM prog0
  VAR
    tmr : TON;
    state : BOOL;
  END_VAR
  VAR
    motor AT %QX100.0 : BOOL;
  END_VAR

  tmr(IN := NOT tmr.Q, PT := T#10s);
  IF tmr.Q THEN
    state := NOT state;
  END_IF;
  motor := state;
END_PROGRAM

CONFIGURATION Config0
  RESOURCE Res0 ON PLC
    TASK task0(INTERVAL := T#20ms, PRIORITY := 0);
    PROGRAM instance0 WITH task0 : prog0;
  END_RESOURCE
END_CONFIGURATION