function state = fss_appState(cfg)
%FSS_APPSTATE  Application state shared by the GUI and the scripted workflow.
state.cfg = cfg; state.initial = []; state.opt = []; state.hf = []; state.cmpOpt = []; state.pareto = []; state.cfgCal = [];
end
