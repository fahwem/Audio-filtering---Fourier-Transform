# Audio Signal Filtering and Fourier Analysis Application

A MATLAB-based audio processing tool that utilizes Fast Fourier Transforms (FFT) and frequency-domain digital filtering to analyze, modify, and clean audio signals in real time.

---

## Project Overview

Audio signals in real-world applications often contain unwanted background noise, high-frequency hiss, or low-frequency hums. This project provides a complete signal processing pipeline to convert raw time-domain audio signals into the frequency domain via the Fast Fourier Transform (FFT), apply selective filter masks (Low-pass, High-pass, Band-pass, and Band-stop), and synthesize the modified audio back into time-domain sound.

---

## Application Screenshots and Media

> Replace the image paths below with actual file paths or uploaded links in your repository (for example: assets/gui_preview.png).

| Audio Waveform and FFT Spectrum | Filter Application and Output |
| :---: | :---: |
| ![Time vs Frequency Plot](assets/applicationss.png) |

---

## Key Features

* Audio Import and Playback: Load custom .wav or .mp3 audio files and inspect audio properties (sampling rate Fs, duration, and channel count).
* Fourier Transform Analysis:
  * Time-Domain Analysis: View amplitude vs. time waveforms.
  * Frequency-Domain Analysis: Compute the double-sided and single-sided FFT amplitude spectra.
* Interactive Digital Filtering:
  * Low-Pass Filter (LPF): Suppresses unwanted high-frequency noise and hiss.
  * High-Pass Filter (HPF): Eliminates low-frequency hums or rumble.
  * Band-Pass Filter (BPF): Isolates specific frequency bands (such as vocal ranges).
  * Band-Stop / Notch Filter: Attenuates specific targeted interference frequencies.
* Signal Resynthesis: Applies Inverse Fast Fourier Transform (IFFT) to reconstruct the filtered frequency spectrum into playable time-domain audio.
* Audio Export: Save processed audio files directly to disk for evaluation.

---

## How It Works (Signal Processing Pipeline)

1. Signal Loading: Read the audio signal x(t) with sampling frequency Fs.
2. Forward FFT: Convert the time-domain signal into its complex frequency spectrum:
   X(f) = F{x(t)}
3. Filter Masking: Apply a zero-phase frequency response mask H(f) to the spectrum:
   Y(f) = X(f) * H(f)
4. Inverse FFT (Resynthesis): Convert the modified frequency spectrum back to the time domain:
   y(t) = F^-1{Y(f)}
5. Playback and Export: Normalize y(t) to prevent clipping during audio playback.

---

## Getting Started

### Prerequisites
* MATLAB (R2021a or later recommended)
* Signal Processing Toolbox

### Running the App
1. Clone the repository:
   git clone https://github.com/fahwem/Audio-filtering---Fourier-Transform.git
   cd Audio-filtering---Fourier-Transform

2. Open MATLAB and navigate to the project directory.
3. Run the main script or GUI application in MATLAB:
   audiofilter_app

---

## Team Members and Contributions

| Member Name | Role / Focus Area | Key Contributions |
| :--- | :--- | :--- |
| Mohamed Faheem | Lead Developer & DSP Engineer | Designed main GUI structure, FFT/IFFT pipeline logic, and audio filtering algorithms. |
| [Team Member 2] | Signal Processing Specialist | Implemented filter mask equations (LPF/HPF) and frequency domain visualization. |
| [Team Member 3] | Testing & UI / UX | Handled audio file importing, edge-case testing, and documentation. |

---

## License

Distributed under the MIT License. See LICENSE for more information.
