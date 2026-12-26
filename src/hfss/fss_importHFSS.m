function hf = fss_importHFSS(filename)
%FSS_IMPORTHFSS  Read S-parameters exported from HFSS: Touchstone .s2p (RI/MA/DB) or CSV.
%   CSV columns: Freq [GHz|MHz|kHz|Hz]; dB(S(1,1)), mag(S(1,1)), re/im(S(1,1)), ang_deg(S(1,1)) and the same for S(2,1).
%   Octave/MATLAB compatible (no detectImportOptions/readmatrix).
%   hf.category = 'hfss' (category 3: full-wave data supplied by the user) - EXCEPT files whose name contains
%   'SYNTHETIC', which are labelled 'synthetic' and must never be presented as HFSS results.
if ~exist(filename, 'file'), error('fss:import', 'File not found: %s', filename); end
[~, nm, ext] = fileparts(filename);
if strcmpi(ext, '.s2p'), hf = readTouchstone(filename); else, hf = readCSV(filename); end
hf.source = filename;
if ~isempty(strfind(upper(nm), 'SYNTHETIC')), hf.category = 'synthetic'; else, hf.category = 'hfss'; end
end

function hf = readTouchstone(fn)
fid = fopen(fn, 'r'); mult = 1e9; fmt = 'MA'; data = [];
while true
    ln = fgetl(fid); if ~ischar(ln), break; end
    ln = strtrim(ln); if isempty(ln) || ln(1) == '!', continue; end
    if ln(1) == '#'
        tk = strsplit(upper(strtrim(ln(2:end))));
        for k = 1:numel(tk)
            switch tk{k}
                case 'HZ', mult = 1; case 'KHZ', mult = 1e3; case 'MHZ', mult = 1e6; case 'GHZ', mult = 1e9;
                case {'RI','MA','DB'}, fmt = tk{k};
            end
        end
        continue;
    end
    ln = strtok(ln, '!'); v = sscanf(ln, '%f').';
    if numel(v) == 9, data = [data; v]; end %#ok<AGROW>
end
fclose(fid);
if isempty(data), error('fss:import', 'Unsupported .s2p layout (need 9 numbers per data line).'); end
S11 = toC(data(:,2), data(:,3), fmt); S21 = toC(data(:,4), data(:,5), fmt);
hf.f = data(:,1)*mult; hf.S11 = S11; hf.S21 = S21;
hf.S11dB = 20*log10(max(abs(S11), 1e-12)); hf.S21dB = 20*log10(max(abs(S21), 1e-12));
end

function z = toC(a, b, fmt)
switch fmt
    case 'RI', z = a + 1j*b;
    case 'MA', z = a.*exp(1j*b*pi/180);
    case 'DB', z = 10.^(a/20).*exp(1j*b*pi/180);
end
end

function hf = readCSV(fn)
fid = fopen(fn, 'r'); hdr = fss_splitCsvLine(fgetl(fid)); rows = [];
while true
    ln = fgetl(fid); if ~ischar(ln), break; end
    if isempty(strtrim(ln)), continue; end
    v = str2double(fss_splitCsvLine(ln));
    if numel(v) == numel(hdr) && all(isfinite(v)), rows = [rows; v(:).']; end %#ok<AGROW>
end
fclose(fid);
if isempty(rows), error('fss:import', 'No numeric rows found in %s', fn); end
lh = lower(hdr);
ic = find(~cellfun('isempty', strfind(lh, 'freq')), 1);
if isempty(ic), error('fss:import', 'No frequency column found.'); end
mult = 1e9;
if ~isempty(strfind(lh{ic}, 'mhz')), mult = 1e6; elseif ~isempty(strfind(lh{ic}, 'khz')), mult = 1e3; elseif ~isempty(strfind(lh{ic}, '[hz')), mult = 1; end
hf.f = rows(:,ic)*mult;
[hf.S11dB, hf.S11] = getS(lh, rows, '1,1');
[hf.S21dB, hf.S21] = getS(lh, rows, '2,1');
end

function [sdb, sc] = getS(lh, rows, idx)
fnd = @(kind) find(~cellfun('isempty', strfind(lh, [kind '(s(' idx '))'])) | ~cellfun('isempty', strfind(lh, [kind '(s[' idx '])'])), 1);
idb = fnd('db'); imag_ = fnd('mag'); ire = fnd('re'); iim = fnd('im'); iag = fnd('ang_deg');
sc = nan(size(rows,1), 1);
if ~isempty(idb), sdb = rows(:,idb);
elseif ~isempty(imag_), sdb = 20*log10(max(rows(:,imag_), 1e-12));
elseif ~isempty(ire) && ~isempty(iim), sc = rows(:,ire) + 1j*rows(:,iim); sdb = 20*log10(max(abs(sc), 1e-12));
else, error('fss:import', 'No S(%s) column (dB/mag/re+im) found.', idx);
end
if ~isempty(ire) && ~isempty(iim), sc = rows(:,ire) + 1j*rows(:,iim);
elseif ~isempty(iag) && (~isempty(idb) || ~isempty(imag_)), sc = 10.^(sdb/20).*exp(1j*rows(:,iag)*pi/180); end
end
