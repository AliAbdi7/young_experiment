% ============================================================
% Young's Double Slit with Photographic Plate & Saving Options
% ============================================================

clear; clc; close all;

%% ---------------- USER CONTROLS ----------------
twoSlits      = true;     % true = double slit, false = single slit
lambda        = 1;        % wavelength
slitSep       = 10;        % slit separation
slitWidth     = 1;        % slit width
screenY       = 25;       % screen distance
Nt            = 300;      % number of time steps
hitsPerFrame  = 50;       % particles detected per frame

saveFinalImage = true;   % true = save final figure as PNG
saveVideo      = true;   % true = save video of the animation

%% ---------------- GLOBAL FOR VIDEO ----------------
global frameStore
frameStore = struct('cdata',{},'colormap',{});

%% ---------------- CONSTANTS ----------------
k     = 2*pi/lambda;
omega = 2*pi;

%% ---------------- GRID ----------------
x = linspace(-20,20,600);
y = linspace(-10,30,700);
[X,Y] = meshgrid(x,y);

barrierY = 0;

slit1 = [-slitSep/2, barrierY];
slit2 = [ slitSep/2, barrierY];

[~, screenIdx] = min(abs(y - screenY));

%% ---------------- STORAGE ----------------
intensityScreen  = zeros(1,length(x));
intensityHistory = zeros(Nt,length(x));
photoPlate       = zeros(1,length(x));
timeVec = linspace(0,20,Nt);

%% ---------------- FIGURE ----------------
figure('Color','k','Position',[50 50 1400 750]);

% -------- Wave propagation --------
subplot(2,3,[1 4])
hWave = imagesc(x,y,zeros(size(X)));
axis equal tight
colormap(turbo)
caxis([-2 2])
title('Incoming Wave → Slits → Interference','Color','w')
xlabel('x'), ylabel('y')
set(gca,'Color','k','XColor','w','YColor','w')
hold on
plot([-20 20],[barrierY barrierY],'w','LineWidth',2)
rectangle('Position',[slit1(1)-slitWidth/2 barrierY-0.15 slitWidth 0.3],...
          'FaceColor','k','EdgeColor','none')
if twoSlits
rectangle('Position',[slit2(1)-slitWidth/2 barrierY-0.15 slitWidth 0.3],...
          'FaceColor','k','EdgeColor','none')
end
hold off

% -------- Intensity on screen --------
subplot(2,3,2)
hIntensity = plot(x,intensityScreen,'y','LineWidth',2);
title('Wave Intensity on Screen','Color','w')
xlabel('x'), ylabel('Intensity')
set(gca,'Color','k','XColor','w','YColor','w')
ylim([0 1])

% -------- 3D Quantum probability --------
subplot(2,3,5)
h3D = surf(x,timeVec,intensityHistory);
shading interp
colormap(turbo)
title('Quantum Probability |ψ|² vs Time','Color','w')
xlabel('x'), ylabel('time'), zlabel('Probability')
set(gca,'Color','k','XColor','w','YColor','w','ZColor','w')
view(45,45)

% -------- Photographic plate --------
subplot(2,3,[3 6])
hPhoto = imagesc(x,[0 1],photoPlate);
colormap(gca,'hot')
title('Photographic Plate (Particle Hits)','Color','w')
xlabel('x')
set(gca,'YTick',[],'Color','k','XColor','w')
caxis([0 200])

%% ---------------- ANIMATION LOOP ----------------
for frame = 1:Nt

    t = timeVec(frame);

    %% Incoming plane wave
    incoming = sin(k*Y - omega*t);

    %% Slit-generated waves
    r1 = sqrt((X-slit1(1)).^2 + (Y-slit1(2)).^2);
    slitWave = sin(k*r1 - omega*t)./sqrt(r1 + eps);

    if twoSlits
        r2 = sqrt((X-slit2(1)).^2 + (Y-slit2(2)).^2);
        slitWave = slitWave + sin(k*r2 - omega*t)./sqrt(r2 + eps);
    end

    %% Combine regions
    wave = zeros(size(X));
    wave(Y < barrierY)  = incoming(Y < barrierY);
    wave(Y >= barrierY) = slitWave(Y >= barrierY);

    %% Update wave plot
    set(hWave,'CData',wave);

    %% Screen wavefunction & intensity
    psi = wave(screenIdx,:);
    intensityScreen = intensityScreen + psi.^2;
    I = intensityScreen / max(intensityScreen);
    intensityHistory(frame,:) = I;

    set(hIntensity,'YData',I);
    set(h3D,'ZData',intensityHistory);

    %% Particle detection (photographic plate)
    prob = I / sum(I);   % normalized probability
    hitIdx = randsample(length(x), hitsPerFrame, true, prob);
    for h = hitIdx
        photoPlate(h) = photoPlate(h) + 1;
    end
    set(hPhoto,'CData',photoPlate);

    %% Store frame for video
    global frameStore
    frameStore(frame) = getframe(gcf);

    drawnow;
end

%% ================= SAVE OUTPUTS (OPTIONAL) =================
% Uncomment one of the following lines to save results:

% --- Option 1: Save final figure as PNG ---
if saveFinalImage
    exportgraphics(gcf,'young_double_slit_final2.png','Resolution',300);
end

% --- Option 2: Save video ---
if saveVideo
    saveDoubleSlitVideo('young_double_slit_video2.mp4');
end

%% ================= HELPER FUNCTION =================
function saveDoubleSlitVideo(filename)
    global frameStore
    v = VideoWriter(filename,'MPEG-4');
    v.FrameRate = 20;
    open(v);
    writeVideo(v,frameStore);
    close(v);
end
