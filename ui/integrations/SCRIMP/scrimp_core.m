% The prototype for interactive matrix profile calculation using SCRIMP++
% Original tool created by Chin-Chia Michael Yeh / Eamonn Keogh 01/26/2016
% Modified by Yan Zhu 02/2018 (SCRIMP++)
%
% For details of the SCRIMP++ algorithm, see:
% Yan Zhu, Chin-Chia Michael Yeh, Zachary Zimmerman, Kaveh Kamgar, and Eamonn Keogh,
% "Solving Time Series Data Mining Problems at Scale with SCRIMP++", published in ICDM 2018.
%
% Usage:
% [matrixProfile, profileIndex, motifIndex, discordIndex] = ...
%     interactiveMatrixProfileVer3_website(data, subLen);
% Output:
%     matrixProfile: matrix porfile of the self-join (vector)
%     profileIndex: matrix porfile index of the self-join (vector)
%     motifIndex: index of the first, second, and third motifs and their 
%                 associated neighbors when stopped (3x2 cell)
%                 +-----------------------+------------------------+
%                 | indices for 1st motif | neighbors of 1st motif |
%                 +-----------------------+------------------------+
%                 | indices for 2nd motif | neighbors of 2nd motif |
%                 +-----------------------+------------------------+
%                 | indices for 3rd motif | neighbors of 3rd motif |
%                 +-----------------------+------------------------+
%     discordIndex: index of discords when stopped (vector)
% Input:
%     data: input time series (vector)
%     subLen: subsequence length (scalar)
%
% We uploaded this code as a courtesy to the community. Note that as the
% Matlab GUI eats up a lot of time, the SCRIMP++ runtime reported in the
% paper is not measured by this tool, but the non-GUI implemtations on the
% website.

% MOMP Lab integration: GUI removed, mode supplied, exclusion unified, progress callbacks.
function [matrixProfile, profileIndex] = scrimp_core(data, subLen, anytimeMode)
excZoneLen = floor(subLen/2);
preStep = max(1,floor(subLen*.25));
data=data(:); dataLen=numel(data);
%% locate nan and inf
proLen = dataLen - subLen + 1;
isSkip = false(proLen, 1);
for i = 1:proLen
    if any(isnan(data(i:i + subLen - 1))) || ...
            any(isinf(data(i:i + subLen - 1)))
        isSkip(i) = true;
    end
end
data(isnan(data) | isinf(data)) = 0;

%% preprocess for matrix profile
[dataFreq, dataMu, dataSig] = massPre(data, dataLen, subLen);
isSkip = isSkip | movmax(data,[0 subLen-1],'Endpoints','discard') == movmin(data,[0 subLen-1],'Endpoints','discard');
dataSig(isSkip)=NaN;
matrixProfile = inf(proLen, 1);
profileIndex = zeros(proLen, 1);
if anytimeMode == 1
    idxOrder = randperm(proLen);
elseif anytimeMode == 2 
    idxOrder = excZoneLen + 2:proLen;
    idxOrder = idxOrder(randperm(length(idxOrder)));
elseif anytimeMode == 3
    Preidx = 1 : preStep : proLen;
    PreidxOrder = Preidx(randperm(length(Preidx)));
    idxOrder = excZoneLen + 2:proLen;
    idxOrder = idxOrder(randperm(length(idxOrder)));
end

if anytimeMode ==1 || anytimeMode ==2
    iterationEnd = length(idxOrder);
elseif anytimeMode==3
    iterationEnd = length(PreidxOrder) + length(idxOrder);
    dotproduct = zeros(proLen,1);
    refine_distance = inf(proLen,1);
    orig_index = 1:proLen;
end

for i = 1:iterationEnd
    if anytimeMode==1 || anytimeMode==2
        idx = idxOrder(i);
    elseif anytimeMode==3
        if i<= length(PreidxOrder)
            curStage=1;
            idx = PreidxOrder(i);
        else
            curStage=2;
            idx = idxOrder(i-length(PreidxOrder));
        end
    end
        
    if isSkip(idx) && (anytimeMode==1 || (anytimeMode==3 && curStage==1))
        continue
    end
    motifdemo.checkpoint(i-1, iterationEnd, "SCRIMP", matrixProfile, profileIndex);
    
    % compute the distance profile
    query = data(idx:idx+subLen-1);
    if anytimeMode == 1
        distProfile = mass(dataFreq, query, dataLen, subLen, ...
            dataMu, dataSig, dataMu(idx), dataSig(idx));
        distProfile(~isfinite(distProfile))=inf;
        distProfile = max(0,real(distProfile));
        distProfile = sqrt(distProfile);
        
        distProfile(isSkip) = inf;
        excZoneStart = max(1, idx - excZoneLen);
        excZoneEnd = min(proLen, idx + excZoneLen);
        distProfile(excZoneStart:excZoneEnd) = inf;
        
        updatePos = distProfile < matrixProfile;
        profileIndex(updatePos) = idx;
        matrixProfile(updatePos) = distProfile(updatePos);
        [matrixProfile(idx), profileIndex(idx)] = min(distProfile);
    elseif anytimeMode == 2 || (anytimeMode == 3 && curStage == 2)
        distProfile = diagonalDist(...
            data, idx, dataLen, subLen, proLen, dataMu, dataSig);
        distProfile(~isfinite(distProfile))=inf;
        distProfile = max(0,real(distProfile));
        distProfile = sqrt(distProfile);
        
        pos1 = idx:proLen;
        pos2 = 1:proLen - idx + 1;
        
        updatePos = matrixProfile(pos1) > distProfile;
        profileIndex(pos1(updatePos)) = pos2(updatePos);
        matrixProfile(pos1(updatePos)) = distProfile(updatePos);
        updatePos = matrixProfile(pos2) > distProfile;
        profileIndex(pos2(updatePos)) = pos1(updatePos);
        matrixProfile(pos2(updatePos)) = distProfile(updatePos);
        
        matrixProfile(isSkip) = inf;
        profileIndex(isSkip) = 0;
    elseif (anytimeMode==3 && curStage ==1) %PreSCRIMP
        % sampling
        distProfile = mass(dataFreq, query, dataLen, subLen, ...
            dataMu, dataSig, dataMu(idx), dataSig(idx));
        distProfile(~isfinite(distProfile))=inf;
        distProfile = max(0,real(distProfile));
        distProfile = sqrt(distProfile);
        
        distProfile(isSkip) = inf;
        excZoneStart = max(1, idx - excZoneLen);
        excZoneEnd = min(proLen, idx + excZoneLen);
        distProfile(excZoneStart:excZoneEnd) = inf;
        
        updatePos = distProfile < matrixProfile;
        profileIndex(updatePos) = idx;
        matrixProfile(updatePos) = distProfile(updatePos);
        [matrixProfile(idx), profileIndex(idx)] = min(distProfile);
        
        % refinement
        if ~isfinite(matrixProfile(idx)), continue; end
        refine_distance(:)=inf;
        idx_nn = profileIndex(idx);
        idx_diff = idx_nn-idx;
        dotproduct(idx) = (subLen - matrixProfile(idx)^2/2)*dataSig(idx)*dataSig(idx_nn) + subLen*dataMu(idx)*dataMu(idx_nn);
    
        endidx = min([proLen, idx+preStep-1, proLen-idx_diff]);
        dotproduct(idx+1:endidx) =  dotproduct(idx)+cumsum(data(idx+subLen:endidx+subLen-1).*data(idx_nn+subLen:endidx+subLen-1+idx_diff)-data(idx:endidx-1).*data(idx_nn:endidx-1+idx_diff));
        refine_distance(idx+1:endidx) = sqrt(abs(2*(subLen-(dotproduct(idx+1:endidx)-subLen*dataMu(idx+1:endidx).*dataMu(idx_nn+1:endidx+idx_diff))./(dataSig(idx+1:endidx).*dataSig(idx_nn+1:endidx+idx_diff)))));
    
        beginidx = max([1, idx-preStep+1, 1-idx_diff]);
        dotproduct(idx-1:-1:beginidx) = dotproduct(idx)+cumsum(data(idx-1:-1:beginidx).*data(idx_nn-1:-1:beginidx+idx_diff)-data(idx-1+subLen:-1:beginidx+subLen).*data(idx_nn-1+subLen:-1:beginidx+idx_diff+subLen));
        refine_distance(beginidx:idx-1) = sqrt(abs(2*(subLen-(dotproduct(beginidx:idx-1)-subLen*dataMu(beginidx:idx-1).*dataMu(beginidx+idx_diff:idx_nn-1))./(dataSig(beginidx:idx-1).*dataSig(beginidx+idx_diff:idx_nn-1)))));
    
        update_pos1 = find(refine_distance(beginidx:endidx)<matrixProfile(beginidx:endidx));
        matrixProfile(update_pos1+beginidx-1) = refine_distance(update_pos1+beginidx-1);
        profileIndex(update_pos1+beginidx-1) = orig_index(update_pos1+beginidx-1)+idx_diff;
    
        update_pos2 = find(refine_distance(beginidx:endidx)<matrixProfile(beginidx+idx_diff:endidx+idx_diff));
        matrixProfile(update_pos2+beginidx+idx_diff-1) = refine_distance(update_pos2+beginidx-1);
        profileIndex(update_pos2+beginidx+idx_diff-1) = orig_index(update_pos2+beginidx+idx_diff-1)-idx_diff;
    end
        
    
end
end
function [dataFreq, dataMu, dataSig] = massPre(data, dataLen, subLen)
data(dataLen + 1:(subLen + dataLen)) = 0;
dataFreq = fft(data);
dataCumsum = cumsum(data);
data2Cumsum =  cumsum(data .^ 2);
data2Sum = data2Cumsum(subLen:dataLen) - ...
    [0; data2Cumsum(1:dataLen - subLen)];
dataSum = dataCumsum(subLen:dataLen) - ...
    [0; dataCumsum(1:dataLen - subLen)];
dataMu = dataSum ./ subLen;
data2Sig = (data2Sum ./ subLen) - (dataMu .^ 2);
dataSig = sqrt(data2Sig);


end

function distProfile = mass(dataFreq, query, ...
    dataLen, subLen, dataMu, dataSig, queryMu, querySig)
query = query(end:-1:1);
query(subLen+1:(subLen+dataLen)) = 0;
queryFreq = fft(query);
productFreq = dataFreq .* queryFreq;
product = ifft(productFreq);
distProfile = 2 * (subLen - ...
    (product(subLen:dataLen) - subLen * dataMu * queryMu) ./ ...
    (dataSig * querySig));


end

function distProfile = diagonalDist(...
    data, idx, dataLen, subLen, proLen, dataMu, dataSig)
xTerm = ones(proLen - idx + 1, 1) * ...
    (data(idx:idx + subLen - 1)' * data(1:subLen));
mTerm = data(idx:proLen - 1) .* ...
    data(1:proLen - idx);
aTerm = data(idx + subLen:end) .* ...
    data(subLen + 1:dataLen - idx + 1);
if proLen ~= idx
    xTerm(2:end) = xTerm(2:end) - cumsum(mTerm) + cumsum(aTerm);
end

distProfile = (xTerm - ...
    subLen .* dataMu(idx:end) .* dataMu(1:proLen - idx + 1)) ./ ...
    (subLen .* dataSig(idx:end) .* dataSig(1:proLen - idx + 1));
distProfile = 2 * subLen * (1 - distProfile);



end
