%% build_feedback_v1_loop.m  Builds models/feedback_v1_loop.slx (Model v1, no processing)
mdl = 'feedback_v1_loop';

if bdIsLoaded(mdl),      close_system(mdl, 0); end
if bdIsLoaded('feedback_v1'), close_system('feedback_v1', 0); end

new_system(mdl); open_system(mdl);
set_param(mdl, 'SolverType', 'Fixed-step', 'Solver', 'FixedStepDiscrete', ...
    'FixedStep', '1/16000', 'StopTime', '4');

assignin('base', 'G', 1.9);   % gain used by the Gain block; change to 2.1 for the howling test

add_block('simulink/Sources/Band-Limited White Noise', [mdl '/Input Noise']);
add_block('simulink/Math Operations/Sum', [mdl '/Mic Sum'], 'Inputs', '++');
add_block('simulink/Discrete/Unit Delay', [mdl '/Device Latency'], ...
    'SampleTime', '1/16000');
add_block('simulink/Math Operations/Gain', [mdl '/Gain G'], 'Gain', 'G');
add_block('simulink/Discontinuities/Saturation', [mdl '/Saturation'], ...
    'UpperLimit', '1', 'LowerLimit', '-1');
add_block('simulink/Continuous/Transport Delay', [mdl '/Acoustic Path 5 ms'], ...
    'DelayTime', '0.005');
add_block('simulink/Math Operations/Gain', [mdl '/Path Gain 0.5'], 'Gain', '0.5');
add_block('simulink/Sinks/Scope', [mdl '/Speaker Scope']);

add_line(mdl, 'Input Noise/1',         'Mic Sum/1',            'autorouting', 'on');
add_line(mdl, 'Mic Sum/1',             'Device Latency/1',     'autorouting', 'on');
add_line(mdl, 'Device Latency/1',      'Gain G/1',             'autorouting', 'on');
add_line(mdl, 'Gain G/1',              'Saturation/1',         'autorouting', 'on');
add_line(mdl, 'Saturation/1',          'Acoustic Path 5 ms/1', 'autorouting', 'on');
add_line(mdl, 'Acoustic Path 5 ms/1',  'Path Gain 0.5/1',      'autorouting', 'on');
add_line(mdl, 'Path Gain 0.5/1',       'Mic Sum/2',            'autorouting', 'on');
add_line(mdl, 'Saturation/1',          'Speaker Scope/1',      'autorouting', 'on');

if ~exist('models','dir'), mkdir('models'); end
save_system(mdl, fullfile('models', [mdl '.slx']));