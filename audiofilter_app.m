function audiofilter_app
clc; clear; close all;

%% UI WINDOW
fig = uifigure('Name','Audio Filter App','Position',[200 100 1200 700]);

mainGrid = uigridlayout(fig,[1 2]);
mainGrid.ColumnWidth = {'fit','1x'};
mainGrid.RowHeight = {'1x'};

%%  LEFT CONTROL PANEL 
leftPanel = uipanel(mainGrid,'Title','Controls','FontSize',14,...
    'BackgroundColor',[0.94 0.94 0.94]);
leftPanel.Layout.Row = 1;
leftPanel.Layout.Column = 1;

gridLeft = uigridlayout(leftPanel,[8 1]);
gridLeft.RowHeight = {50 50 50 50 50 50 50 '1x'};

btnSelect = uibutton(gridLeft,'Text','Select Audio File',...
    'ButtonPushedFcn',@(s,e)selectFile());

btnRecord = uibutton(gridLeft,'Text','Record Audio (6s)',...
    'ButtonPushedFcn',@(s,e)recordAudio());

btnFilter = uibutton(gridLeft,'Text','Apply Filter',...
    'ButtonPushedFcn',@(s,e)applyFilter());

btnPlayOriginal = uibutton(gridLeft,'Text','Play Original',...
    'ButtonPushedFcn',@(s,e)playOriginal());

btnPlayFiltered = uibutton(gridLeft,'Text','Play Filtered',...
    'ButtonPushedFcn',@(s,e)playFiltered());

btnSave = uibutton(gridLeft,'Text','Save Filtered Audio',...
    'ButtonPushedFcn',@(s,e)saveFiltered());

lbl = uilabel(gridLeft,'Text','Status: Waiting...','FontSize',13);

%% RIGHT PLOT AREA 
plotGrid = uigridlayout(mainGrid,[3 2]);
plotGrid.Layout.Row = 1;
plotGrid.Layout.Column = 2;
plotGrid.RowHeight = {'1x','1x','1x'};
plotGrid.ColumnWidth = {'1x','1x'};

ax1 = uiaxes(plotGrid); title(ax1,"Input Signal (Time)"); grid(ax1,'on');
ax2 = uiaxes(plotGrid); title(ax2,"Filter Impulse Response"); grid(ax2,'on');
ax3 = uiaxes(plotGrid); title(ax3,"Filtered Signal (Time)"); grid(ax3,'on');
ax4 = uiaxes(plotGrid); title(ax4,"Input Spectrum"); grid(ax4,'on');
ax5 = uiaxes(plotGrid); title(ax5,"Filter Response"); grid(ax5,'on');
ax6 = uiaxes(plotGrid); title(ax6,"Filtered Spectrum"); grid(ax6,'on');

%% SHARED VARIABLES 
audio = [];
audioFiltered = [];
Fs = 44100;   % Default for recording

%% 1) SELECT AUDIO FILE
    function selectFile()
        [file,path] = uigetfile('*.wav','Select audio file');
        if isequal(file,0)
            lbl.Text = 'Status: No file selected';
            return;
        end

        [a, FsLoaded] = audioread(fullfile(path,file));
        audio = mean(a,2);
        Fs = FsLoaded;

        % 6-second max 
        audio = audio(1:min(end, Fs*6));

        lbl.Text = ['Loaded: ',file];
    end

%% 2) RECORD AUDIO FOR *6 SECONDS*

    function recordAudio()
        lbl.Text = 'Status: Recording 6 seconds...';
        drawnow;

        recObj = audiorecorder(Fs,16,1);
        recordblocking(recObj, 6);
        audio = getaudiodata(recObj);

        lbl.Text = 'Status: Recording complete';
    end

%% 3) APPLY FIR FILTER AND UPDATE ALL GRAPHS
    function applyFilter()
        if isempty(audio)
            lbl.Text = 'Status: Load or record audio first!';
            return;
        end
        lbl.Text = 'Status: Filtering...';
        drawnow;
        x = audio(:);  %%column vector
        L = length(x); 

        % FIR Filter
        fc = 1000;        % Cutoff frequency (Hz). anything above 1000 will reduce, below will get passed
        M = 101;          % Filter length (number of taps). larger = smoother
        n = 0:M-1;        % Sample index vector
        alpha = (M-1)/2;  % Middle tap index. find center
        wc = 2*pi*fc/Fs;  % Cutoff frequency in radians/sec . converts to radians so sinc can use.

        hd = sin(wc*(n - alpha)) ./ (pi*(n - alpha));   % Ideal low-pass filter (sinc function)
        hd(n == alpha) = wc/pi;                         % Fix the undefined value at the center (sinc(0) case)
        w = 0.54 - 0.46*cos(2*pi*n/(M-1));              % Hamming window to smooth the filter
        h = (hd .* w).';                                % Final FIR filter = sinc * window (column vector)

        L_fft = L + M - 1;                              % FFT length for proper linear convolution (no wrap-around)

        X = fft(x, L_fft);                              % FFT of the input spectrum
        H = fft(h, L_fft);                              % FFT of the filter frequency response
        Y = X .* H;                                     % Frequency-domain multiplication = convolution

        y = real(ifft(Y));                  % Convert filtered signal back to time domain(filter signal)
        audioFiltered = y(1:L);                         % Keep only the valid filtered samples (remove padding)

        % Frequencies 
        freq = (0:L_fft-1)*(Fs/L_fft);                  % Frequency axis in Hz
        half = 1:floor(L_fft/2);                        % Only the positive half of the spectrum
        t = (0:L-1)/Fs;                                 % Time axis for the audio signal(input signal graph)

        % UPDATE UI PLOTS 
        plot(ax1, t, x); xlabel(ax1,'Time (s)'); %input signal
        stem(ax2, 0:M-1, h); xlabel(ax2,'n'); %sinc function

        plot(ax3, t, audioFiltered); xlabel(ax3,'Time (s)'); %filtered signal
        plot(ax4, freq(half), abs(X(half))); xlabel(ax4,'Hz'); %input spectrum
        plot(ax5, freq(half), abs(H(half))); xlabel(ax5,'Hz'); %filter response

        Y_f = fft(audioFiltered, L_fft);     %filter spectrum
        plot(ax6, freq(half), abs(Y_f(half))); xlabel(ax6,'Hz'); %filter spectrum

        lbl.Text = 'Status: Filter applied & graphs updated';
    end
%% 



%% 4) PLAY ORIGINAL
    function playOriginal()
        if isempty(audio)
            lbl.Text = 'Status: No original audio';
            return;
        end
        sound(audio, Fs);
        lbl.Text = 'Status: Playing original...';
    end


%% 5) PLAY FILTERED
    function playFiltered()
        if isempty(audioFiltered)
            lbl.Text = 'Status: Filter audio first!';
            return;
        end
        sound(audioFiltered, Fs);
        lbl.Text = 'Status: Playing filtered...';
    end

%% -----------------------------------------------------
%% 6) SAVE FILTERED AUDIO
%% -----------------------------------------------------
    function saveFiltered()
        if isempty(audioFiltered)
            lbl.Text = 'Status: Nothing to save';
            return;
        end

        [file,path] = uiputfile('filtered.wav','Save filtered audio');
        if isequal(file,0)
            lbl.Text = 'Status: Save canceled';
            return;
        end

        audiowrite(fullfile(path,file), audioFiltered, Fs);
        lbl.Text = 'Status: Filtered audio saved!';
    end

end

