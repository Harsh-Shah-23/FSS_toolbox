function c = fss_splitCsvLine(line)
%FSS_SPLITCSVLINE  Split a CSV line on commas outside quotes and outside (...) / [...]
%   (HFSS column names such as dB(S(1,1)) contain commas).
c = {}; cur = ''; q = false; dep = 0;
for k = 1:numel(line)
    ch = line(k);
    if ch == '"'
        q = ~q;
    elseif ~q && (ch == '(' || ch == '[')
        dep = dep + 1; cur(end+1) = ch; %#ok<AGROW>
    elseif ~q && (ch == ')' || ch == ']')
        dep = max(dep-1, 0); cur(end+1) = ch; %#ok<AGROW>
    elseif ch == ',' && ~q && dep == 0
        c{end+1} = strtrim(cur); cur = ''; %#ok<AGROW>
    else
        cur(end+1) = ch; %#ok<AGROW>
    end
end
c{end+1} = strtrim(cur);
end
