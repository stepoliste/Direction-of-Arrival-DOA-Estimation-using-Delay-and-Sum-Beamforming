clear all;
close all;

% Load audio data
[x, Fs] = audioread('array_recordings.wav');

% Constants and parameters
M = 16;             % Number of microphones
L = 0.45;           % Array length
delta = L / (M - 1);
c = 343;            % Speed of sound in air (m/s)
window = hann(512); % Window for STFT
hopSize = 256;      % Hop size for STFT
theta = -90:1:90;   % Angle range for DOA estimation

%% STFT computation

windowLength = 512;
overlapLength = windowLength - hopSize;
numHops = floor((length(x) - overlapLength) / hopSize);
STFT = zeros(windowLength/2 + 1, numHops, M);
for i = 1:M
    [short, f, t] = my_stft(x(:, i), Fs, window, hopSize);
    STFT(:, :, i) = short;
end

% Visualization of STFT
timeAxis = (0:(numHops-1)) * hopSize / Fs;
figure;
for i=1:M
    subplot(4, 4, i);
    imagesc(timeAxis, f, 20*log10(abs(STFT(:, :, i))));
    axis xy;
    xlabel('Time (s)');
    ylabel('Frequency (Hz)');
    title(['Microphone ', num2str(i)]);
    colorbar;
end

%% DAS

% Direction of arrival (DOA) estimation using DAS algorithm
pseudospectrum = das_filter(STFT, theta, f, t, M, L, c);

%% PLOTTING

% Compute geometric mean of the powerspectrum
% This enhances the DOA estimation
for j=1:numHops
    for p=1:length(theta)
        geometric_mean(j,p) = geomean(normalize(pseudospectrum(:,j,p)));
    end
end


% Plot geometric mean pseudospectrum over time and angle
figure;
imagesc(theta,timeAxis, 20*log10(abs(geometric_mean)));
colorbar;
xlabel("Angle");
ylabel("Time (s)");
title('Geometric Mean Pseudospectrum over Time and Angle');

% Apply thresholding to remove low-level noise from pseudospectrum
threshold = 0.15; 
cleaned_pseudo = geometric_mean;
cleaned_pseudo(cleaned_pseudo < threshold) = 0;

% Plot cleaned pseudospectrum over time and angle
figure;
imagesc(theta, timeAxis, 20*log10(abs(cleaned_pseudo)));
colorbar;
xlabel("Angle");
ylabel("Time (s)");
title('Cleaned Pseudospectrum over Time and Angle');

pseudospectrum_mean = mean(pseudospectrum, 1);
pseudospectrum_mean = squeeze(pseudospectrum_mean);

% Calculate the maximum DOA values at each time frame and plot
[pmax, maximum] = max(pseudospectrum_mean,[],2);
angmax = theta(maximum);

figure;
plot(angmax, timeAxis);
xlim([-90 90]);
grid on;
xlabel("Time axis (s)");
ylabel("Direction of arrival (degrees)");
set(gca, 'YDir', 'reverse'); % Flip the y-axis
%% VIDEO

% Quiver plot for visualization of DOA over time
writerObj = VideoWriter('VideoDOA.avi');
open(writerObj);
microphones = -L/2:delta:L/2;
points = zeros(length(microphones), 1); 

figure;
for i=1:length(angmax)
    dx = 0.5*cos(deg2rad(angmax(i)));
    dy = 0.5*sin(deg2rad(angmax(i)));
    stem(microphones, points);
    grid on;
    hold on;
    quiver(0, 0, dx, dy, 0);
    ylim([-0.5 0.5]);
    xlim([-0.5 0.5]);
    hold off;
    
    title(['Direction of Arrival (DOA) at Time: ', num2str(timeAxis(i), '%.2f'), ' s']);
    
    pause(0.1); 

    frame = getframe(gcf);
    writeVideo(writerObj, frame);
end

close(writerObj);
