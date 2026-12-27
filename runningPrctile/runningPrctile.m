function A = runningPrctile(A, winSize, base_prctile)
% runningPrctile(A, winSize, base_prctile)

assert(isvector(A), 'A must be a vector')
assert(winSize>=1 && winSize<=numel(A) && round(winSize)==winSize, ...
    'winSize must be an integer between 1 and numel(A)');
assert(base_prctile>=0 && base_prctile <=100, 'base_prctile must be between 0 and 100')

persistent warned   % warn only once per MATLAB session

nth = ceil((winSize/100)*base_prctile);
try
    A = runningPrctileMex(A, winSize, nth);
catch ME
    % The MEX file needs the Visual C++ 2013 runtime (msvcr120.dll), which
    % MATLAB R2025a no longer ships. Fall back to the identical but slower
    % MATLAB implementation.
    if isempty(warned)
        warning('runningPrctile:noMex', ['runningPrctileMex unavailable (%s). ' ...
            'Using runningPrctileMat (same result, ~10x slower). Install the ' ...
            'Visual C++ 2013 Redistributable (x64) to use the MEX file.'], ME.message);
        warned = true;
    end
    A = runningPrctileMat(A, winSize, nth);
end

% Fix edges (this is quick and dirty, implement it in mex file at some
% point!):
A(1:winSize) = A(winSize+1);
A(end-winSize+1:end) = A(end-winSize);