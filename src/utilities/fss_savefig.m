function fss_savefig(fig, outdir, name)
%FSS_SAVEFIG  Save figure as PNG (150 dpi) into outdir (skipped if outdir is empty).
if isempty(outdir), return; end
fss_ensureDir(outdir);
try
    print(fig, fullfile(outdir, [name '.png']), '-dpng', '-r150');
catch err
    warning('fss:savefig', 'Could not save %s (%s)', name, err.message);
end
end
