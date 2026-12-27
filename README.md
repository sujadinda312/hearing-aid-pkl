# Simulink Hearing Aid

> MATLAB and Simulink Global Student Challenge 2026 project.
> Project description: [Simulink Hearing Aid (MathWorks Challenge Project Hub)](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Simulink%20Hearing%20Aid)

## Team

| Name | Student ID | Role (Period 1: 19 Dec 2026 – 8 Jan 2027) |
|------|------------|-------------------------------------------|
| Agat [Full Name] | [ID] | Role A: Fan lead & Hearing Aid reviewer |
| Afifah Zuriah Mindarini | [ID] | Role B: Hearing Aid lead & Fan reviewer |
| Suja [Full Name] | [ID] | Role C: Cross-project infrastructure (repo, README, GenAI log, clean-install tests, video) |

*Roles rotate every 3 weeks until the code freeze phase (starting 20 Feb 2027). Replace placeholders with full names and student IDs before final submission.*

## Project Summary

This project develops a Simulink- and MATLAB-based hearing aid signal-processing system addressing key real-world challenges: dynamic range compression (DRC), background noise suppression, acoustic feedback (howling) cancellation, and environment classification. The design is guided by measurable requirements in [`docs/requirements.md`](docs/requirements.md) covering latency, gain accuracy, compression dynamics, output safety, speech quality, feedback stability, and reproducibility. Currently, the baseline uncompensated feedback loop (`Model v1`), an LMS adaptive cancellation reference model, and a single-band feed-forward DRC with automated checks have been implemented and verified in MATLAB/Simulink R2026a; multi-band DRC, noise suppression, integrated feedback cancellation, real-time headset testing, and final benchmark results are in progress.

## Solution Approach

1. **Requirements**: measurable acceptance criteria (`H-01` to `H-11`) are defined in [`docs/requirements.md`](docs/requirements.md) for a 16 kHz sampling rate and 125 Hz–8 kHz processing range.
2. **Baseline feedback loop (Model v1)**: [`scripts/feedback_v1.m`](scripts/feedback_v1.m) and Simulink models ([`models/feedback_v1.slx`](models/feedback_v1.slx), [`models/feedback_v1_loop.slx`](models/feedback_v1_loop.slx)) characterize the uncompensated mic-speaker feedback loop and its critical gain limit.
3. **Signal chain (in progress)**: single-band feed-forward DRC is implemented and tested in [`scripts/drc_single_band.m`](scripts/drc_single_band.m). Multi-band DRC, audiogram-matched gain/equalizer, limiter, and noise suppression are planned.
4. **Feedback cancellation (in progress)**: [`models/dspanc_lms.slx`](models/dspanc_lms.slx) serves as a reference adaptive Normalized LMS model (adapted from the official MathWorks *Acoustic Noise Cancellation using LMS* example; filter length 40, leakage factor 1.0, initial weights 0; 8 kHz example sample rate per documentation). Integration into the 16 kHz hearing aid loop is planned.
5. **Testing and verification**: verification checks compare simulation outputs (compression ratios, attack/release times, peak levels, clipping, feedback gain sweep) against `docs/requirements.md`. Automated test suites under `tests/` and fixed test audio under `audio/input/` are planned.
6. **Review and revision**: peer reviews are conducted in a clean MATLAB environment; failures are inspected, models or requirements are updated, and checks are rerun.

## How MATLAB and Simulink Were Used

- **MATLAB (R2026a)**: parameter setup, uncompensated feedback gain sweep ([`scripts/feedback_v1.m`](scripts/feedback_v1.m)), single-band DRC implementation and verification ([`scripts/drc_single_band.m`](scripts/drc_single_band.m)), programmatic Simulink model creation ([`scripts/build_feedback_v1_loop.m`](scripts/build_feedback_v1_loop.m)), plotting, and CSV/text result summaries.
- **Simulink (R2026a)**: baseline feedback loop models ([`models/feedback_v1.slx`](models/feedback_v1.slx), [`models/feedback_v1_loop.slx`](models/feedback_v1_loop.slx)) and adaptive cancellation reference model ([`models/dspanc_lms.slx`](models/dspanc_lms.slx)).
- **DSP System Toolbox**: adaptive LMS/NLMS filtering and delay handling (used in `models/dspanc_lms.slx`).
- **Audio Toolbox (planned for upcoming tasks)**: real-time headset audio I/O, equalizer, filter bank, compressor, and limiter.
- **Signal Processing Toolbox (planned for upcoming tasks)**: spectrograms, SNR calculation, and objective speech-quality evaluation.
- **Optional toolboxes**: [update before final submission — e.g., Statistics and Machine Learning Toolbox / Deep Learning Toolbox if used for environment classification (H-10); remove unused items].

## How Generative AI Was Used

Project-level logging rules and the consolidated log table are in [`docs/genai-log/README.md`](docs/genai-log/README.md) and [`docs/genai-log/genai-log.md`](docs/genai-log/genai-log.md). Per-task interaction logs are stored in [`genai-log/`](genai-log/):

- [`genai-log/2026-12-22-task05-hearing-aid-requirements.md`](genai-log/2026-12-22-task05-hearing-aid-requirements.md) (Task #5: requirements draft)
- [`genai-log/2026-12-26-task07-lms-example.md`](genai-log/2026-12-26-task07-lms-example.md) (Task #7: LMS example)
- [`genai-log/2026-12-26-task13-drc-single-band.md`](genai-log/2026-12-26-task13-drc-single-band.md) (Task #13: single-band DRC)

Summary:

- **Tools used**: Claude (`claude.ai`) [add any additional AI tools used by the team as tasks progress].
- **What AI helped with**: repository structure/README/MIT license drafts, initial requirements table draft, LMS example walkthrough and block-parameter explanation, and the initial single-band DRC script draft plus its 8-sample detector fix.
- **How results were verified**: scripts and models were run in MATLAB/Simulink R2026a; LMS block parameters were inspected directly from the Simulink dialog; DRC outputs were checked against `H-04` and `H-05` targets and expected analytical slopes/gain reductions; generated summaries and plots are saved under `results/plots/`.
- **What was decided and checked by the team**:
  - Replaced the initial AI-proposed requirements draft with the team's `H-01` to `H-11` table mapped to tracker tasks.
  - Corrected the LMS filter length from the AI script's `32` to the actual `dspanc` block setting `40`, and marked the incomplete mic-input snippet as untested.
  - Replaced the instantaneous power detector (initial attack measurement `10.75 ms`, FAIL) with an 8-sample moving-average detector (`5.25 ms`, PASS).
  - *Open item*: confirm the team's attack-time definition (currently 63% of step) and consolidate per-task logs from `genai-log/` into `docs/genai-log/genai-log.md` before final submission.

## Requirements

- MATLAB and Simulink **R2026a** (version used to save all `.slx` models in `models/`)
- DSP System Toolbox (required for `models/dspanc_lms.slx`)
- Audio Toolbox, Signal Processing Toolbox (required for planned audio I/O, noise suppression, SNR/spectrogram, and objective evaluation tasks)
- [Other toolboxes actually used — confirm before final submission]

## How to Run

Open the repository root folder in MATLAB R2026a, then run:

```matlab
% 1. Add repository folders to the MATLAB path
addpath(genpath(pwd));

% 2. Model v1 feedback gain sweep (uncompensated loop)
run('scripts/feedback_v1.m');

% 3. Rebuild Model v1 Simulink loop (defaults to G = 1.9; set G = 2.1 to observe howling)
run('scripts/build_feedback_v1_loop.m');

% 4. Single-band DRC implementation and automated checks (H-01, H-04, H-05)
run('scripts/drc_single_band.m');

% 5. Open the reference LMS adaptive cancellation model
open_system('models/dspanc_lms.slx');
```

> **Note on output paths**: `scripts/feedback_v1.m` and `scripts/drc_single_band.m` currently save generated files under `results/`, while existing committed outputs are stored under `results/plots/`.
>
> **End-to-end runner & automated test suite**: [TBD — e.g., `run('scripts/main.m')` and `tests/` scripts once integrated].

## Repository Structure

```text
.
├── models/
│   ├── dspanc_lms.slx                                 Reference Normalized LMS model (MathWorks example)
│   ├── feedback_v1.slx                                Model v1 uncompensated feedback loop
│   └── feedback_v1_loop.slx                           Model v1 feedback loop built by build_feedback_v1_loop.m
├── src/                                               Planned reusable MATLAB functions (.gitkeep)
├── scripts/
│   ├── build_feedback_v1_loop.m                       Builds models/feedback_v1_loop.slx programmatically
│   ├── drc_single_band.m                              Single-band feed-forward DRC and H-01/H-04/H-05 checks
│   └── feedback_v1.m                                  Model v1 gain-sweep script (mic-speaker feedback loop)
├── audio/
│   ├── input/                                         Planned test audio recordings (verify licenses; .gitkeep)
│   └── output/                                        Planned processed audio outputs (.gitkeep)
├── tests/                                             Planned automated verification scripts (.gitkeep)
├── results/
│   └── plots/
│       ├── drc_single_band_bukti.txt                  Auto-generated DRC summary text
│       ├── drc_single_band_static.png                 DRC static input-output curve (2:1 and 3:1)
│       ├── drc_single_band_step.png                   DRC step response (detector level & gain reduction)
│       ├── drc_single_band_summary.txt                DRC pass/fail metric summary
│       ├── feedback_v1_sweep.csv                      Model v1 gain-sweep data (G vs. late/early RMS ratio)
│       └── feedback_v1_sweep.png                      Model v1 stable gain limit plot
├── docs/
│   ├── requirements.md                                Project requirements (H-01 to H-11)
│   └── genai-log/
│       ├── README.md                                  GenAI logging rules
│       └── genai-log.md                               Consolidated GenAI usage log template
├── genai-log/                                         Per-task GenAI interaction logs
│   ├── 2026-12-22-task05-hearing-aid-requirements.md
│   ├── 2026-12-26-task07-lms-example.md
│   └── 2026-12-26-task13-drc-single-band.md
├── .gitignore
├── LICENSE
└── README.md
```

## Results

### Model v1: Uncompensated Feedback Loop Baseline

Source: [`scripts/feedback_v1.m`](scripts/feedback_v1.m), [`results/plots/feedback_v1_sweep.csv`](results/plots/feedback_v1_sweep.csv), [`results/plots/feedback_v1_sweep.png`](results/plots/feedback_v1_sweep.png).

- Parameters: `fs = 16000 Hz`, acoustic path delay `L = 80` samples (5 ms), device latency `D = 1` sample, acoustic path gain `h = 0.5`.
- Sweep (`G = 1.90` to `2.10`): late/early RMS ratio is `0.372` at `G = 1.995` (decays), `1.000` at `G = 2.000` (6.02 dB), and `2.681` at `G = 2.005` (oscillates/howling).
- Highest stable gain matches the theoretical critical gain `1/h = 2.000` (6.02 dB).

![Model v1 feedback gain sweep](results/plots/feedback_v1_sweep.png)

### Single-Band DRC (Feed-Forward Compressor)

Source: [`scripts/drc_single_band.m`](scripts/drc_single_band.m), [`results/plots/drc_single_band_summary.txt`](results/plots/drc_single_band_summary.txt). Test setup: `fs = 16000 Hz`, threshold `-30 dBFS RMS`, attack `tau = 5 ms`, release `tau = 100 ms`, 1 kHz test tone, 8-sample moving-average power detector.

| Metric | Measured | Target | Status |
|--------|----------|--------|--------|
| H-04 Compression ratio 2:1 | 2.00:1 (slope 0.500) | Within ±10% | PASS |
| H-04 Compression ratio 3:1 | 3.00:1 (slope 0.333) | Within ±10% | PASS |
| H-04 Attack time (63% of step) | 5.25 ms | ≤ 10 ms | PASS |
| H-04 Release time (63% of decay) | 100.2 ms | 50 to 150 ms | PASS |
| Steady gain reduction at -10 dBFS | 10.00 dB | Expected 10.00 dB | PASS |
| H-05 Peak output level | -6.68 dBFS | ≤ -3 dBFS | PASS |
| H-05 Clipped samples | 0 | 0 | PASS |
| H-01 Algorithmic latency | 0 samples (no lookahead) | ≤ 10 ms (full system) | Preliminary |

![Single-band DRC static curve](results/plots/drc_single_band_static.png)
![Single-band DRC step response](results/plots/drc_single_band_step.png)

### Pending / Final Results

The following metrics will be added once the remaining modules are completed and tested:

- **H-02 Real-time operation on PC**: loopback delay and buffer underruns/overruns — `[TBD]`
- **H-03 Audiogram gain matching**: measured vs. target gain error across 250 Hz–4 kHz — `[TBD]`
- **H-04 Multi-band DRC**: number of bands, per-band gain error, compression ratios, timing — `[TBD]`
- **H-06 / H-07 Noise suppression & speech quality**: SNR improvement and STOI change on fixed test recordings — `[TBD]`
- **H-08 / H-09 Feedback cancellation**: added stable gain (ASG), adaptive filter misalignment, and howling check — `[TBD]`
- **H-10 Environment classification**: accuracy and decision latency (speech / music / noise) — `[TBD]`

## Project Video

[Link to YouTube video, 3 to 5 minutes, tagged #GlobalStudentChallenge2026]

## License

Released under the [MIT License](LICENSE).
