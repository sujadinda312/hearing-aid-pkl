# Gen AI log: Task #7, Acoustic Noise Cancellation (LMS)

- Date: 2026-12-26
- Member: Afifah
- Task: #7, run the LMS example and test real-time audio with a mic
- AI tool: Claude (claude.ai)
- Repo: hearing-aid-pkl

## Prompts

1. Asked how to run the Acoustic Noise Cancellation LMS example in MATLAB.
2. Asked why the example could not be opened, and what to do in MATLAB Mobile.
3. Asked how to open the dspanc model from the Command Window error.
4. Asked what the dspanc block parameters mean and what to write in the README.

## AI output used

- Steps to open the example through the Examples browser, openExample, and the Command Window link.
- Notes that dspanc is a Simulink model, not a script, and that the example uses a WAV file, not a mic.
- A parameter table for the LMS Filter block, taken from my screenshot.
- Suggested README wording about the 8 kHz sample rate.

## Problems found in AI output

- The AI first wrote "Open Example" as a button in the documentation, which did not exist in my version. I found this when the button was missing.
- The AI first suggested a synthetic LMS script with filter length 32. The block parameter showed 40, so the script value was wrong for this example. The table was corrected to 40.
- The AI's mic code had an incomplete line (x = ...). It was not run and is marked as untested.
- The AI said MATLAB Mobile probably did not support Simulink. I did not verify this in MATLAB Mobile itself.

## My verification

- Opened dspanc from the example and ran it. I checked the output by listening.
- Read the LMS Filter block dialog myself and copied the values: Normalized LMS, filter length 40, leakage factor 1.0, initial weights 0.
- Checked the Array Plot screenshot for convergence.
- The sample rate of 8 kHz is from the official documentation. I did not verify it from the subsystem's block sample time.
- The mic test (with Audio Device Reader) has not been done.

## Changes I made to the AI output

- Used the filter length 40 from the model, not the 32 in the AI script.
- Wrote the README note that the model is adapted from the official MathWorks example.
- Recorded that the mic test is not done.
