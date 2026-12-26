function r = fss_projectRoot()
%FSS_PROJECTROOT  Absolute path of the project folder (parent of src/).
p = fileparts(mfilename('fullpath'));          % .../src/utilities
r = fileparts(fileparts(p));
end
