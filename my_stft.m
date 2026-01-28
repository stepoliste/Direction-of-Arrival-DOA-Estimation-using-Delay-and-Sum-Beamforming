function [short, f, t] = my_stft(x, Fs, window, hopSize)
    % Compute the STFT with overlap
    windowLength = length(window);
    overlapLength = windowLength - hopSize;
    numHops = floor((length(x) - overlapLength) / hopSize);
    short = zeros(windowLength/2 + 1, numHops);
    for i = 1:numHops
        startIndex = (i-1) * hopSize + 1;
        endIndex = startIndex + windowLength - 1;
        xFrame = x(startIndex:endIndex);
        % Apply window
        xWindowed = xFrame .* window;
        % Compute FFT
        X = fft(xWindowed, windowLength);
        % Take only the positive frequencies (one-sided spectrum)
        short(:, i) = X(1:windowLength/2 + 1);
    end
    
    % Compute time and frequency axes
    t = (overlapLength * (0:numHops-1)) / Fs;
    f = (0:windowLength/2) * Fs / windowLength;
end
