classdef ECG_Project < matlab.apps.AppBase

    properties (Access = public)
        UIFigure                  matlab.ui.Figure
        PeaksLabel                matlab.ui.control.Label
        ThresholdEditField        matlab.ui.control.NumericEditField
        ThreshholdLabel           matlab.ui.control.Label
        CalculateTachogramButton  matlab.ui.control.Button
        LoadDataButton            matlab.ui.control.Button
        FindPeaksButton           matlab.ui.control.Button
        UIAxes_Hist               matlab.ui.control.UIAxes
        UIAxes_Tacho              matlab.ui.control.UIAxes
        UIAxes_ECG                matlab.ui.control.UIAxes
    end

    properties (Access = private)
        ECG_Data
        Time_Vector
        Fs = 128;
        Peaks_Idx
        Peaks_Val
        Peaks_Plot
    end

    methods (Access = private)

        function LoadDataButtonPushed(app, event)

            [file, path] = uigetfile('*.mat', 'Select an ECG data file');

            if isequal(file, 0)
                return;
            end

            loadedData = load(fullfile(path, file));

            fields = fieldnames(loadedData);

            app.ECG_Data = loadedData.(fields{1});

            N = length(app.ECG_Data);
            app.Time_Vector = (0:N-1) / app.Fs;

            plot(app.UIAxes_ECG, app.Time_Vector, app.ECG_Data, 'k');

            title(app.UIAxes_ECG, 'ECG Signal');
            xlabel(app.UIAxes_ECG, 'Time (s)');
            ylabel(app.UIAxes_ECG, 'mV');
        end

        function FindPeaksButtonPushed(app, event)

            if isempty(app.ECG_Data)
                uialert(app.UIFigure, 'Load ECG data first.', 'Error');
                return;
            end

            std_val = std(app.ECG_Data);
            % Estimate the initial amplitude threshold.
            initial_threshold = 5 * std_val;

            app.ThresholdEditField.Value = initial_threshold;

            data = app.ECG_Data;
            % Find local maxima above the selected threshold.
            is_peak_loc = false(size(data));
            is_peak_loc(2:end-1) = (data(2:end-1) > data(1:end-2)) & (data(2:end-1) > data(3:end));
            valid_peaks = is_peak_loc & (data > initial_threshold);

            raw_idx = find(valid_peaks);

            % Suppress closely spaced candidates; keep the stronger peak.
            min_dist = 0.2 * app.Fs;
            filtered_idx = [];
            if ~isempty(raw_idx)
                filtered_idx = raw_idx(1);
                for i = 2:length(raw_idx)
                    if raw_idx(i) - filtered_idx(end) >= min_dist
                        filtered_idx(end+1) = raw_idx(i);
                    elseif data(raw_idx(i)) > data(filtered_idx(end))

                        filtered_idx(end) = raw_idx(i);
                    end
                end
            end

            app.Peaks_Idx = filtered_idx;
            app.Peaks_Val = data(app.Peaks_Idx);

            hold(app.UIAxes_ECG, 'on');

            app.Peaks_Plot = plot(app.UIAxes_ECG, app.Time_Vector(app.Peaks_Idx), app.Peaks_Val, 'r*', 'MarkerSize', 8);

            hold(app.UIAxes_ECG, 'off');

            num_peaks = length(app.Peaks_Idx);
            app.PeaksLabel.Text = sprintf('Peaks found: %d', num_peaks);

            app.CalculateTachogramButton.Enable = 'on';
        end

        function LoadDataButtonPushed2(app, event)

        end

        function ThresholdEditFieldValueChanged(app, event)
            value = app.ThresholdEditField.Value;

            new_threshold = app.ThresholdEditField.Value;

            if isempty(app.ECG_Data)
                return;
            end

            data = app.ECG_Data;
            % Find local maxima above the selected threshold.
            is_peak_loc = false(size(data));
            is_peak_loc(2:end-1) = (data(2:end-1) > data(1:end-2)) & (data(2:end-1) > data(3:end));
            valid_peaks = is_peak_loc & (data > new_threshold);

            raw_idx = find(valid_peaks);

            % Suppress closely spaced candidates; keep the stronger peak.
            min_dist = 0.2 * app.Fs;
            filtered_idx = [];
            if ~isempty(raw_idx)
                filtered_idx = raw_idx(1);
                for i = 2:length(raw_idx)
                    if raw_idx(i) - filtered_idx(end) >= min_dist
                        filtered_idx(end+1) = raw_idx(i);
                    elseif data(raw_idx(i)) > data(filtered_idx(end))
                        filtered_idx(end) = raw_idx(i);
                    end
                end
            end

            app.Peaks_Idx = filtered_idx;
            app.Peaks_Val = data(app.Peaks_Idx);

            if ~isempty(app.Peaks_Plot) && isvalid(app.Peaks_Plot)
                delete(app.Peaks_Plot);
            end

            hold(app.UIAxes_ECG, 'on');
            app.Peaks_Plot = plot(app.UIAxes_ECG, app.Time_Vector(app.Peaks_Idx), app.Peaks_Val, 'r*', 'MarkerSize', 8);
            hold(app.UIAxes_ECG, 'off');

            num_peaks = length(app.Peaks_Idx);
            app.PeaksLabel.Text = sprintf('Peaks found: %d', num_peaks);

            cla(app.UIAxes_Tacho);
            title(app.UIAxes_Tacho, 'Tachogram');

            cla(app.UIAxes_Hist);
            title(app.UIAxes_Hist, 'Histogram');

            app.CalculateTachogramButton.Enable = 'on';
        end

        function CalculateTachogramButtonPushed(app, event)

            if isempty(app.Peaks_Idx) || length(app.Peaks_Idx) < 2
                uialert(app.UIFigure, 'At least two detected peaks are required.', 'Error');
                return;
            end

            % Compute RR intervals from consecutive peak times.
            intervals_sec = diff(app.Time_Vector(app.Peaks_Idx));

            intervals_ms = intervals_sec * 1000;

            plot(app.UIAxes_Tacho, 1:length(intervals_ms), intervals_ms, 'k', 'LineWidth', 1.5);
            title(app.UIAxes_Tacho, 'Tachogram');
            xlabel(app.UIAxes_Tacho, 'beat #');
            ylabel(app.UIAxes_Tacho, '[ms]');

            histogram(app.UIAxes_Hist, intervals_ms, 'FaceColor', 'b');
            xlabel(app.UIAxes_Hist, 'Time -> Ms');
            ylabel(app.UIAxes_Hist, 'Number of Occurences');

            mean_interval_sec = mean(intervals_sec);
            % Convert the mean RR interval into beats per minute.
            bpm = 60 / mean_interval_sec;

            title(app.UIAxes_Hist, sprintf('The mean heart rate of the subject is %.1f beats/min', bpm));
        end
    end

    methods (Access = private)

        % Initialize the graphical interface.
        function createComponents(app)

            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 640 480];
            app.UIFigure.Name = 'MATLAB App';

            app.UIAxes_ECG = uiaxes(app.UIFigure);
            title(app.UIAxes_ECG, 'ECG signal')
            xlabel(app.UIAxes_ECG, 'X')
            ylabel(app.UIAxes_ECG, 'Y')
            zlabel(app.UIAxes_ECG, 'Z')
            app.UIAxes_ECG.Position = [36 270 300 185];

            app.UIAxes_Tacho = uiaxes(app.UIFigure);
            title(app.UIAxes_Tacho, 'Tachogram')
            xlabel(app.UIAxes_Tacho, 'X')
            ylabel(app.UIAxes_Tacho, 'Y')
            zlabel(app.UIAxes_Tacho, 'Z')
            app.UIAxes_Tacho.Position = [67 18 300 185];

            app.UIAxes_Hist = uiaxes(app.UIFigure);
            title(app.UIAxes_Hist, 'Histogram')
            xlabel(app.UIAxes_Hist, 'X')
            ylabel(app.UIAxes_Hist, 'Y')
            zlabel(app.UIAxes_Hist, 'Z')
            app.UIAxes_Hist.Position = [335 270 300 185];

            app.FindPeaksButton = uibutton(app.UIFigure, 'push');
            app.FindPeaksButton.ButtonPushedFcn = createCallbackFcn(app, @FindPeaksButtonPushed, true);
            app.FindPeaksButton.Position = [406 202 100 23];
            app.FindPeaksButton.Text = 'Find Peaks';

            app.LoadDataButton = uibutton(app.UIFigure, 'push');
            app.LoadDataButton.ButtonPushedFcn = createCallbackFcn(app, @LoadDataButtonPushed, true);
            app.LoadDataButton.Position = [406 238 100 23];
            app.LoadDataButton.Text = 'Load Data';

            app.CalculateTachogramButton = uibutton(app.UIFigure, 'push');
            app.CalculateTachogramButton.ButtonPushedFcn = createCallbackFcn(app, @CalculateTachogramButtonPushed, true);
            app.CalculateTachogramButton.Position = [392 99 128 23];
            app.CalculateTachogramButton.Text = 'Calculate Tachogram';

            app.ThreshholdLabel = uilabel(app.UIFigure);
            app.ThreshholdLabel.HorizontalAlignment = 'right';
            app.ThreshholdLabel.Position = [392 67 62 22];
            app.ThreshholdLabel.Text = 'Threshold:';

            app.ThresholdEditField = uieditfield(app.UIFigure, 'numeric');
            app.ThresholdEditField.ValueChangedFcn = createCallbackFcn(app, @ThresholdEditFieldValueChanged, true);
            app.ThresholdEditField.Position = [469 67 100 22];

            app.PeaksLabel = uilabel(app.UIFigure);
            app.PeaksLabel.Position = [422 172 68 22];
            app.PeaksLabel.Text = 'PeaksLabel';

            app.UIFigure.Visible = 'on';
        end
    end

    methods (Access = public)

        function app = ECG_Project

            createComponents(app)

            registerApp(app, app.UIFigure)

            if nargout == 0
                clear app
            end
        end

        function delete(app)

            delete(app.UIFigure)
        end
    end
end
