function fss_gui()
%FSS_GUI  Graphical front end. GUI code only: every button calls the calculation layer (fss_app* functions).
%   Generate Initial Geometry | Run Optimization | Compare Initial vs Optimized | Export HFSS Dimensions |
%   Import HFSS Results | Compare Analytical vs HFSS.   Built with uicontrol/uipanel/axes (MATLAB and Octave-Qt).
%   Unsupported topologies show a notice: geometry and HFSS export only.
subs = fss_substrateLibrary(); cnds = fss_conductorLibrary(); tops = fss_topologies();
H.fig = figure('Name', 'FSS design and optimisation (analytical LC model - not HFSS)', 'NumberTitle', 'off', ...
    'Units', 'normalized', 'Position', [0.03 0.05 0.94 0.88], 'MenuBar', 'none', 'Color', [0.94 0.94 0.94]);
H.state = fss_appState(fss_defaultConfig('doubleSquareRing', 'FR-4', 'Copper'));
% ---------------- input panels
pA = uipanel(H.fig, 'Title', 'Topology and materials', 'Units', 'normalized', 'Position', [0.005 0.60 0.30 0.395]);
pB = uipanel(H.fig, 'Title', 'Specification', 'Units', 'normalized', 'Position', [0.005 0.30 0.30 0.295]);
pC = uipanel(H.fig, 'Title', 'Optimisation and fabrication limits', 'Units', 'normalized', 'Position', [0.005 0.005 0.30 0.29]);
c = H.state.cfg; sp = c.spec; sb = c.substrate; cd = c.conductor; w = c.opt.weights;
H.topology = popup(pA, 'Topology', {tops.name}, 1, 1, 6, 1); set(H.topology, 'Callback', @(s, e) onTopology());
H.substrateName = popup(pA, 'Substrate', {subs.name}, 1, 2, 6, 1); set(H.substrateName, 'Callback', @(s, e) onSubstrate());
H.er = edit(pA, 'er', num2str(sb.er), 1, 3, 6, 1); H.tand = edit(pA, 'tan delta', num2str(sb.tand), 2, 3, 6, 1);
H.tSub = edit(pA, 't [mm]', num2str(sb.t), 1, 4, 6, 1); H.fRef = edit(pA, 'f_ref [GHz]', num2str(sb.fRef/1e9), 2, 4, 6, 1);
H.dispersion = popup(pA, 'Dispersion', {'constant', 'wideband'}, 1, 5, 6, 2);
H.conductorName = popup(pA, 'Conductor', {cnds.name}, 1, 6, 6, 1); set(H.conductorName, 'Callback', @(s, e) onConductor());
H.sigma = edit(pA, 'sigma [S/m]', num2str(cd.sigma), 1, 7, 6, 1); H.cThick = edit(pA, 't_metal [um]', num2str(cd.thickness_um), 2, 7, 6, 1);
H.cRough = edit(pA, 'rough RMS [um]', num2str(cd.roughness_um), 1, 8, 6, 1);
H.supportTxt = uicontrol(pA, 'Style', 'text', 'Units', 'normalized', 'Position', [0.02 0.0 0.96 0.12], 'ForegroundColor', [0.7 0 0], 'HorizontalAlignment', 'left', 'String', '');
H.specType = popup(pB, 'Type', {'bandstop', 'bandpass'}, 1, 1, 6, 1);
H.f1 = edit(pB, 'f1 [GHz]', num2str(sp.f1/1e9), 1, 2, 6, 1); H.f2 = edit(pB, 'f2 [GHz]', num2str(sp.f2/1e9), 2, 2, 6, 1);
H.fmin = edit(pB, 'fmin [GHz]', num2str(sp.fRange(1)/1e9), 1, 3, 6, 1); H.fmax = edit(pB, 'fmax [GHz]', num2str(sp.fRange(2)/1e9), 2, 3, 6, 1);
H.tol = edit(pB, 'tol [%]', num2str(100*sp.tolFrac), 1, 4, 6, 1); H.bwMin = edit(pB, 'min BW [%]', num2str(100*sp.bwMinFrac), 2, 4, 6, 1);
H.stopDB = edit(pB, 'stop [dB]', num2str(sp.stopDB), 1, 5, 6, 1); H.passDB = edit(pB, 'pass [dB]', num2str(sp.passDB), 2, 5, 6, 1);
H.reflDB = edit(pB, 'refl [dB]', num2str(sp.reflMinDB), 1, 6, 6, 1);
H.conditions = edit(pB, 'pol:angle', 'TE:0', 2, 6, 6, 1);
H.nPop = edit(pC, 'population', '40', 1, 1, 6, 1); H.nIter = edit(pC, 'iterations', '100', 2, 1, 6, 1);
H.nSeeds = edit(pC, 'seeds', '5', 1, 2, 6, 1);
H.w_resonance = edit(pC, 'w resonance', num2str(w.resonance), 1, 3, 6, 1); H.w_bandwidth = edit(pC, 'w bandwidth', num2str(w.bandwidth), 2, 3, 6, 1);
H.w_level = edit(pC, 'w level', num2str(w.level), 1, 4, 6, 1); H.w_insertionLoss = edit(pC, 'w ins. loss', num2str(w.insertionLoss), 2, 4, 6, 1);
H.w_fabrication = edit(pC, 'w fabrication', num2str(w.fabrication), 1, 5, 6, 1); H.w_geometry = edit(pC, 'w geometry', num2str(w.geometry), 2, 5, 6, 1);
H.wMin = edit(pC, 'wMin [mm]', num2str(c.lim.wMin), 1, 6, 8, 1); H.gMin = edit(pC, 'gMin [mm]', num2str(c.lim.gMin), 2, 6, 8, 1);
H.sMin = edit(pC, 'sMin [mm]', num2str(c.lim.sMin), 1, 7, 8, 1); H.pMax = edit(pC, 'pMax [mm]', num2str(c.lim.pMax), 2, 7, 8, 1);
H.multi = uicontrol(pC, 'Style', 'checkbox', 'Units', 'normalized', 'Position', [0.02 0.02 0.55 0.1], 'String', 'Pareto + PSO/GA seeds', 'Value', 0);
H.quick = uicontrol(pC, 'Style', 'checkbox', 'Units', 'normalized', 'Position', [0.6 0.02 0.38 0.1], 'String', 'quick run', 'Value', 0);
% ---------------- buttons
names = {'Generate Initial Geometry', 'Run Optimization', 'Compare Initial vs Optimized', 'Export HFSS Dimensions', 'Import HFSS Results', 'Compare Analytical vs HFSS'};
cbs = {@(s, e) onGenerate(), @(s, e) onOptimize(), @(s, e) onCompare(), @(s, e) onExport(), @(s, e) onImport(), @(s, e) onCompareHFSS()};
for k = 1:6
    H.btn(k) = uicontrol(H.fig, 'Style', 'pushbutton', 'Units', 'normalized', 'Position', [0.31 + (k-1)*0.115, 0.945, 0.112, 0.045], 'String', names{k}, 'Callback', cbs{k}, 'FontSize', 8);
end
H.status = uicontrol(H.fig, 'Style', 'text', 'Units', 'normalized', 'Position', [0.31 0.915 0.68 0.025], 'HorizontalAlignment', 'left', 'String', 'Ready. All results shown are ANALYTICAL equivalent-circuit predictions unless labelled HFSS.');
% ---------------- output axes and report
H.axGeom = axes('Parent', H.fig, 'Units', 'normalized', 'Position', [0.34 0.55 0.19 0.32]); title(H.axGeom, 'Geometry');
H.axS21 = axes('Parent', H.fig, 'Units', 'normalized', 'Position', [0.58 0.55 0.19 0.32]); title(H.axS21, 'Transmission');
H.axS11 = axes('Parent', H.fig, 'Units', 'normalized', 'Position', [0.81 0.55 0.18 0.32]); title(H.axS11, 'Reflection');
H.axConv = axes('Parent', H.fig, 'Units', 'normalized', 'Position', [0.34 0.30 0.19 0.17]); title(H.axConv, 'Convergence');
H.report = uicontrol(H.fig, 'Style', 'edit', 'Max', 2, 'Min', 0, 'Units', 'normalized', 'Position', [0.54 0.005 0.455 0.50], ...
    'HorizontalAlignment', 'left', 'FontName', 'Courier', 'FontSize', 8, 'BackgroundColor', [1 1 1], 'String', 'Report');
H.dims = uicontrol(H.fig, 'Style', 'edit', 'Max', 2, 'Min', 0, 'Units', 'normalized', 'Position', [0.31 0.005 0.225 0.28], ...
    'HorizontalAlignment', 'left', 'FontName', 'Courier', 'FontSize', 8, 'BackgroundColor', [1 1 1], 'String', 'Dimensions / feasibility');
onTopology();

    % ======== local helpers (GUI only) ========
    function h = popup(par, label, items, col, row, nrow, span)
        [x0, y0, wd, ht] = cell_(col, row, nrow, span);
        uicontrol(par, 'Style', 'text', 'Units', 'normalized', 'Position', [x0 y0 0.22 ht], 'String', label, 'HorizontalAlignment', 'left');
        h = uicontrol(par, 'Style', 'popupmenu', 'Units', 'normalized', 'Position', [x0+0.22 y0 wd-0.22 ht], 'String', items, 'Value', 1);
    end
    function h = edit(par, label, str, col, row, nrow, span)
        [x0, y0, wd, ht] = cell_(col, row, nrow, span);
        uicontrol(par, 'Style', 'text', 'Units', 'normalized', 'Position', [x0 y0 0.22 ht], 'String', label, 'HorizontalAlignment', 'left');
        h = uicontrol(par, 'Style', 'edit', 'Units', 'normalized', 'Position', [x0+0.22 y0 wd-0.22 ht], 'String', str, 'BackgroundColor', [1 1 1]);
    end
    function [x0, y0, wd, ht] = cell_(col, row, nrow, span)
        ht = 0.80/nrow - 0.01; y0 = 0.98 - row*(0.84/nrow) ; x0 = 0.02 + (col-1)*0.49; wd = 0.47 + (span-1)*0.49;
    end
    function v = getVals()
        v = struct();
        pops = {'topology', 'substrateName', 'dispersion', 'conductorName', 'specType'};
        for q = 1:numel(pops)
            items = get(H.(pops{q}), 'String'); v.(pops{q}) = items{get(H.(pops{q}), 'Value')};
        end
        eds = {'er','tand','tSub','fRef','sigma','cThick','cRough','f1','f2','fmin','fmax','tol','bwMin','stopDB','passDB','reflDB','conditions', ...
               'nPop','nIter','nSeeds','w_resonance','w_bandwidth','w_level','w_insertionLoss','w_fabrication','w_geometry','wMin','gMin','sMin','pMax'};
        for q = 1:numel(eds), v.(eds{q}) = get(H.(eds{q}), 'String'); end
    end
    function ok = readConfig()
        [cfgNew, errs] = fss_guiParseInputs(getVals());
        if ~isempty(errs), setStatus(['INPUT ERROR: ' strjoin(errs, ' | ')]); errordlg(strjoin(errs, char(10)), 'Invalid input'); ok = false; return; end
        d = H.state.cfg.design; H.state.cfg = cfgNew; H.state.cfg.design = d; ok = true;
    end
    function setStatus(s), set(H.status, 'String', s); try, drawnow; catch, end, end
    function guard(fn)
        try, fn(); catch err, setStatus(['ERROR: ' err.message]); errordlg(err.message, 'FSS'); end
    end
    function onTopology()
        items = get(H.topology, 'String'); info = fss_topologyInfo(items{get(H.topology, 'Value')});
        if info.supported, set(H.supportTxt, 'String', ['Supported: ' info.note], 'ForegroundColor', [0 0.4 0]);
        else, set(H.supportTxt, 'String', info.note, 'ForegroundColor', [0.7 0 0]); end
        if info.supported, en = 'on'; else, en = 'off'; end
        set(H.btn(2), 'Enable', en); set(H.btn(3), 'Enable', en); set(H.btn(6), 'Enable', en);
    end
    function onSubstrate()
        items = get(H.substrateName, 'String'); s = fss_applySubstrate(items{get(H.substrateName, 'Value')});
        set(H.er, 'String', num2str(s.er)); set(H.tand, 'String', num2str(s.tand)); set(H.tSub, 'String', num2str(s.t)); set(H.fRef, 'String', num2str(s.fRef/1e9));
        setStatus(['Substrate "' s.name '": typical datasheet values loaded (editable). ' s.note ' VERIFY against your datasheet.']);
    end
    function onConductor()
        items = get(H.conductorName, 'String'); s = fss_applyConductor(items{get(H.conductorName, 'Value')});
        set(H.sigma, 'String', num2str(s.sigma)); set(H.cThick, 'String', num2str(s.thickness_um));
    end
    function onGenerate()
        guard(@() doGenerate());
    end
    function doGenerate()
        if ~readConfig(), return; end
        setStatus('Generating initial geometry ...');
        [H.state, txt] = fss_appGenerate(H.state);
        fss_drawGeometry(H.axGeom, H.state.cfg.topology, H.state.cfg.design, 3); title(H.axGeom, 'Initial geometry (3x3)');
        info = fss_topologyInfo(H.state.cfg.topology);
        if info.supported
            cd0 = H.state.cfg.spec.conditions(1); f = linspace(H.state.cfg.spec.fRange(1), H.state.cfg.spec.fRange(2), 601);
            o = fss_evaluateEM(H.state.cfg, H.state.cfg.design, f, cd0.theta, cd0.pol);
            cv = {struct('f', f, 'S21dB', o.S21dB, 'S11dB', o.S11dB, 'label', 'Initial (analytical LC)')};
            fss_drawResponse(H.axS21, cv, H.state.cfg, 'S21'); fss_drawResponse(H.axS11, cv, H.state.cfg, 'S11');
        else
            cla(H.axS21); cla(H.axS11); title(H.axS21, 'No model (unsupported)'); title(H.axS11, 'No model (unsupported)');
        end
        set(H.report, 'String', txt); showDims(H.state.cfg.design, 'initial');
        setStatus('Initial geometry generated.');
    end
    function onOptimize(), guard(@() doOptimize()); end
    function doOptimize()
        if ~readConfig(), return; end
        if isempty(H.state.cfg.design), [H.state, ~] = fss_appGenerate(H.state); end
        setStatus('Optimising (PSO + GA) ... this can take a minute');
        [H.state, txt] = fss_appOptimize(H.state, get(H.quick, 'Value') == 1, get(H.multi, 'Value') == 1);
        fss_drawConvergence(H.axConv, H.state.opt.pso.hist, H.state.opt.ga.hist); title(H.axConv, 'Convergence');
        set(H.report, 'String', txt); showDims(H.state.opt.best.design, ['optimised (' H.state.opt.bestName ')']);
        fss_drawGeometry(H.axGeom, H.state.cfg.topology, H.state.opt.best.design, 3); title(H.axGeom, 'Optimised geometry (3x3)');
        setStatus(sprintf('Optimisation finished: %d/%d specifications PASS (from the actual response).', H.state.opt.best.report.nPass, H.state.opt.best.report.nTotal));
    end
    function onCompare(), guard(@() doCompare()); end
    function doCompare()
        [cv, txt] = fss_appCompare(H.state);
        fss_drawResponse(H.axS21, cv, H.state.cfg, 'S21'); fss_drawResponse(H.axS11, cv, H.state.cfg, 'S11');
        title(H.axS21, 'Initial vs optimised'); set(H.dims, 'String', txt); setStatus('Comparison drawn (analytical model).');
    end
    function onExport(), guard(@() doExport()); end
    function doExport()
        d = uigetdir(pwd, 'Folder for HFSS export'); if isequal(d, 0), return; end
        [~, txt] = fss_appExport(H.state, d); set(H.report, 'String', txt); setStatus('HFSS files exported.');
    end
    function onImport(), guard(@() doImport()); end
    function doImport()
        [fn, pn] = uigetfile({'*.csv;*.s2p', 'HFSS exports (*.csv, *.s2p)'}); if isequal(fn, 0), return; end
        [H.state, txt] = fss_appImport(H.state, fullfile(pn, fn)); set(H.report, 'String', txt); setStatus('HFSS data imported.');
    end
    function onCompareHFSS(), guard(@() doCompareHFSS()); end
    function doCompareHFSS()
        [H.state, cmp, txt] = fss_appCompareHFSS(H.state, false);
        cv = {struct('f', cmp.f, 'S21dB', cmp.model.S21dB, 'S11dB', cmp.model.S11dB, 'label', [cmp.modelLabel ''])};
        hf = H.state.hf; cv{2} = struct('f', hf.f(:).', 'S21dB', hf.S21dB(:).', 'S11dB', hf.S11dB(:).', 'label', cmp.refLabel);
        fss_drawResponse(H.axS21, cv, H.state.cfg, 'S21'); fss_drawResponse(H.axS11, cv, H.state.cfg, 'S11');
        set(H.report, 'String', txt); setStatus('Analytical vs reference comparison drawn.');
    end
    function showDims(design, tag)
        fn = fieldnames(design); L = {['Dimensions (' tag ') [mm]']};
        for q = 1:numel(fn), L{end+1} = sprintf('%-8s %9.4f', fn{q}, design.(fn{q})); end %#ok<AGROW>
        C = fss_geometryConstraints(H.state.cfg, design, H.state.cfg.spec.fRange(2), 0); v = [C.fab; C.geom]; nm = [C.fabNames, C.geomNames];
        if any(v > 0), L{end+1} = ['Feasibility: VIOLATED - ' strjoin(nm(v > 0), '; ')]; else, L{end+1} = 'Feasibility: fabrication and geometric constraints satisfied'; end
        set(H.dims, 'String', L);
    end
end
