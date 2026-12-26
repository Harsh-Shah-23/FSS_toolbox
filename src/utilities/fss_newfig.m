function fig = fss_newfig(visible, w, h)
%FSS_NEWFIG  White figure; visible = true/false.
if visible, v = 'on'; else, v = 'off'; end
fig = figure('Color', 'w', 'Visible', v, 'Position', [50 50 w h]);
end
