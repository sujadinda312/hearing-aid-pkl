# Requirements: Hearing Aid (DRC, Noise Suppression, Feedback Cancellation)

## Test Assumptions

- Sampling rate 16 kHz, processed frequency range 125 Hz to 8 kHz.
- One fixed test audiogram (values in `data/audiogram_uji.csv`), used in all tests.
- One fixed set of test recordings in `data/audio_uji/` (clean speech, speech + noise at SNR 0, 5, and 10 dB, and music) so results can be reproduced.
- One fixed feedback path model for all feedback tests.

## Requirements Table

| ID | Requirement | Metric | Target (proposed) | Verification | Tracker task |
|----|-------------|--------|-------------------|--------------|--------------|
| H-01 | Low algorithmic latency | Input-to-output delay in simulation (buffer + filters) | ≤ 10 ms | Script measures delay with an impulse; automated test | #10, #13 |
| H-02 | Stable real-time operation on PC, with latency logged | Mic-to-headset loopback delay; buffer underruns/overruns | Delay logged and ≤ 40 ms for demo; 0 underruns/overruns over 5 minutes | Real-time test with headset; measure delay with a click/impulse | #30 |
| H-03 | Gain matches the test audiogram | Difference between measured and target gain per frequency | ≤ ±3 dB at 250, 500, 1k, 2k, and 4k Hz | Tone sweep script; difference table | #19 |
| H-04 | Single-band and multi-band DRC work correctly | Measured compression ratio vs. setting; attack/release; number of bands | Ratio 2:1 to 3:1 (±10%); attack ≤ 10 ms; release 50 to 150 ms; multi-band with ≥ 4 bands and gain error ≤ ±3 dB per band | Step signal tests; input-output plots | #13, #19 |
| H-05 | Safe output level, no clipping | Peak output level | ≤ −3 dBFS for all test signals; 0 clipped samples | Script checks peaks across all test recordings | #13, #19 |
| H-06 | Noise suppression improves SNR | SNR improvement on test recordings | ≥ 5 dB at input SNR of 0 to 10 dB | Compute SNR before and after on the fixed test set | #20, #22 |
| H-07 | Speech quality does not degrade | Objective speech intelligibility metric (e.g., STOI) | No decrease compared to before suppression (Δ ≥ 0) | Objective metric script on the fixed test set | #20, #22 |
| H-08 | Feedback stability margin and canceller convergence | Added stable gain (ASG); adaptive filter misalignment | ASG ≥ 6 dB (target 10 dB); misalignment ≤ −15 dB within ≤ 2 s | Increase gain gradually on the feedback path model and record the gain when oscillation starts; compare the adaptive filter with the true path | #29 |
| H-09 | No howling | Sustained tonal oscillation at the output | 0 events in a 30-second test at operating gain | Spectrogram and steady-tone peak detection | #29, #30 |
| H-10 | Environment classification (speech/music/noise) | Accuracy and decision time | ≥ 85% accuracy on a separate test set; decision in ≤ 1 s | Confusion matrix on data not used for training | #36, #37 |
| H-11 | Reproducible and documented | Automated tests in a clean MATLAB environment; GenAI log | 100% of tests pass; `docs/genai-log/` filled in | Reviewer reruns in a clean MATLAB environment | #23, #32, #46 |
