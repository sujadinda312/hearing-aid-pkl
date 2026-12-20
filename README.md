# Simulink Hearing Aid

> MATLAB and Simulink Global Student Challenge 2026 project.
> Project description: [Simulink Hearing Aid (MathWorks Challenge Project Hub)](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Simulink%20Hearing%20Aid)

## Team

| Name | Student ID | Role |
|------|------------|------|
| [Name 1] | [ID] | [Role] |
| [Name 2] | [ID] | [Role] |

## Project Summary

[Two to four sentences in English: the problem, the goal, and the main result.]

## Solution Approach

1. **Requirements**: written in [`docs/requirements.md`](docs/requirements.md) with measurable acceptance criteria.
2. **Signal chain**: filter bank, equalizer, compressor, and limiter.
3. **Feedback cancellation**: adaptive filter (LMS/NLMS).
4. **Testing**: scripts in `tests/` check results such as SNR and spectrograms against the acceptance criteria.
5. **Review and revision**: failures are inspected, the model or requirement is corrected, and tests are rerun.

## How MATLAB and Simulink Were Used

- **MATLAB**: analysis scripts, parameter setup, spectrograms, SNR calculation, and tests.
- **Simulink**: hearing aid signal-processing model.
- **Audio Toolbox**: compressor, limiter, equalizer, filter bank, audio I/O.
- **DSP System Toolbox**: adaptive filters (LMS/NLMS), delay, and filters.
- **Signal Processing Toolbox**: spectrograms and SNR.
- **Optional toolboxes used** (delete what is not used): Statistics and Machine Learning Toolbox, Deep Learning Toolbox, Simulink Coder.

## How Generative AI Was Used

Details of every interaction are in [`docs/genai-log/genai-log.md`](docs/genai-log/genai-log.md).

- Tools used: [list]
- What AI helped with: [for example repository structure, script drafts, debugging]
- How results were verified: [for example run in clean MATLAB session, compared with acceptance criteria]
- What was decided and checked by the team: [list]

## Requirements

- MATLAB and Simulink R2026b
- Audio Toolbox, DSP System Toolbox, Signal Processing Toolbox
- [Other toolboxes actually used]

## How to Run

```matlab
% 1. Open the repository folder in MATLAB
% 2. Add folders to the path
addpath(genpath(pwd));
% 3. Run the main script
% run('scripts/main.m')
```

## Repository Structure

```
.
├── models/              Simulink models (.slx)
├── src/                 MATLAB functions
├── scripts/             Run and analysis scripts
├── audio/
│   ├── input/           Test audio (check the license of each file)
│   └── output/          Processed audio
├── tests/               Tests and verification scripts
├── results/plots/       Generated figures
├── docs/
│   ├── requirements.md
│   └── genai-log/       GenAI usage log
├── LICENSE
└── README.md
```

## Results

[Add key plots and numbers, for example SNR improvement and feedback reduction.]

## Project Video

[Link to YouTube video, 3 to 5 minutes, tagged #GlobalStudentChallenge2026]

## License

Released under the [MIT License](LICENSE).
