# ECG Signal Analyzer | MATLAB App Designer

An interactive MATLAB application for processing a sampled electrocardiogram (ECG), identifying candidate R-peaks, and analyzing consecutive beat intervals. Developed as an electrical and electronics engineering course project at Ruppin Academic Center.

**Technologies:** MATLAB · App Designer · Signal Processing · Peak Detection · Statistical Analysis · Event-Driven GUI

## Application preview

### Before loading data

![Original MATLAB App Designer interface before loading data](images/app-before.webp)

### After signal analysis

![ECG waveform with red detected peaks, RR-interval tachogram and histogram](images/app-after.webp)

The example shown uses a manually selected threshold of 2 mV and reports an estimated mean heart rate of 62.1 BPM. This output illustrates the application workflow; it is not a clinically validated measurement.

## How it works

```mermaid
flowchart LR
    A["ECG .mat file"] --> B["Load data & build time axis"]
    B --> C["Detect local maxima above threshold"]
    C --> D["Apply minimum peak spacing"]
    D --> E["Display detected R-peaks"]
    E --> F["Calculate RR intervals"]
    F --> G["Tachogram, histogram & mean BPM"]
    H["Manual threshold adjustment"] --> C
```

1. **Load Data** — imports the first variable from a MAT-file and constructs the time vector using a sampling frequency of 128 Hz.
2. **Find Peaks** — initializes an amplitude threshold using five times the signal standard deviation, finds local maxima and rejects closely spaced detections.
3. **Adjust Threshold** — allows the user to override the automatic value. The callback recalculates the detected peaks immediately and clears the previous interval plots.
4. **Calculate Tachogram** — calculates the time between consecutive detected peaks, plots the RR intervals and their distribution, and computes the estimated average heart rate.

## Signal-processing approach

| Parameter | Implementation |
| --- | --- |
| Sampling frequency | 128 Hz |
| Initial threshold | 5 × standard deviation of the ECG signal |
| Peak detection | Local-neighbor comparison and amplitude threshold |
| Minimum peak separation | 0.2 seconds (approximately 26 samples) |
| RR intervals | Difference between consecutive detected peak times |
| Mean heart-rate estimate | 60 divided by the mean RR interval in seconds |

The three plots show the raw ECG signal and detected peaks, the RR-interval tachogram (interval length versus beat index), and a histogram of RR intervals.

## Engineering challenges and solutions

### 1. Automatic threshold selection

The initial statistical threshold reached approximately 3.04 mV in a test case, higher than the relevant peak amplitudes. This produced no detections. A numeric input and value-change callback were implemented to let the user adjust the threshold based on the waveform, rather than depend entirely on the automatic estimate.

### 2. Closely spaced false detections

Small fluctuations near a peak can cause a local-maximum detector to count the same beat more than once. A minimum inter-peak distance of 0.2 s was introduced. When two candidates are too close, the algorithm retains the higher-amplitude candidate.

This constraint reduces duplicate detections; it does not remove noise from the raw ECG or guarantee detection of every true R-peak.

## Original application and source code

- [ECG_Project.mlapp](app/ECG_Project.mlapp) — original editable MATLAB App Designer project (created using MATLAB R2025b).
- [ECG_Project.m](ECG_Project.m) — readable MATLAB AppBase source with concise English comments.
- [ECGsig.mat](data/ECGsig.mat) — example ECG signal supplied with the project (2,581 samples).

### Run the original App Designer project

1. Download the repository or the original `.mlapp` file.
2. Open `app/ECG_Project.mlapp` in MATLAB App Designer and click **Run**.
3. Click **Load Data** and select `data/ECGsig.mat` (or another compatible ECG MAT-file).
4. Click **Find Peaks**, adjust the threshold if necessary, and click **Calculate Tachogram**.

### Run the standalone source

Alternatively, open the repository root in MATLAB and run:

```matlab
app = ECG_Project;
```

Select a MAT-file whose first variable is a numeric ECG vector sampled at 128 Hz. Input amplitude is assumed to be in mV. The included example file contains a single numeric vector named `ECGsig`. The example data and screenshots are provided for educational demonstration; they are not clinical validation.

## Skills demonstrated

- MATLAB and App Designer
- Digital signal analysis and algorithm development
- Local-maximum detection, thresholding and minimum-distance constraints
- Statistical analysis and data visualization
- Event-driven programming and interactive GUI development
- Engineering problem solving and debugging

## Limitations

This is an educational prototype, not a diagnostic or medical-monitoring device. Fixed sampling frequency, threshold-based detection and minimum-distance logic may produce missed or false detections. The screenshots document an example run; no clinical accuracy or validation is claimed. Both the original App Designer project and a readable MATLAB class file are provided. The original project is preserved unchanged.

**Author:** Omri Ohana — B.Sc. Electrical and Electronics Engineering student.
