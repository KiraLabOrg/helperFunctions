function resultArray = runningPrctileMat(dataArray, winLength, nth)
% Pure-MATLAB version of runningPrctileMex: running (nth+1)-th smallest
% value in a sliding window of winLength samples, written at the window's
% center (offset floor(winLength/2)). Samples outside the range covered by
% full windows keep their input values (runningPrctile.m fixes the edges).
% Same output as the MEX file; about 10x slower.

classIn = class(dataArray);
dataArray = double(dataArray);      % ismembc2 needs matching double inputs
runningWindow = sort(dataArray(1:winLength));
dataArrayLength = numel(dataArray);
resultArray = dataArray;
iWinInsert = floor(winLength/2);

for iWinStart = 1:(dataArrayLength-winLength)
    iNextDataPoint = iWinStart + winLength;
    resultArray(iWinStart+iWinInsert) = runningWindow(nth+1);

    % Position of the element leaving the window (any equal value will do)
    iOldest = ismembc2(dataArray(iWinStart), runningWindow);

    % Insertion point of the new element; past the end if it is the largest
    newValue = dataArray(iNextDataPoint);
    iNext = find(runningWindow >= newValue, 1);
    if isempty(iNext)
        iNext = winLength + 1;
    end

    if iOldest < iNext
        iNext = iNext-1;
        runningWindow(iOldest:iNext-1) = runningWindow(iOldest+1:iNext);
    elseif iOldest > iNext
        runningWindow(iNext+1:iOldest) = runningWindow(iNext:iOldest-1);
    end
    runningWindow(iNext) = newValue;
end

resultArray = cast(resultArray, classIn);
