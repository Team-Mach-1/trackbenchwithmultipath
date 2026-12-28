function [dets, diagInfo] = applyMultipath(dets, sensorPos, targets, sensorInfo, mpConfig)

%applyMultipath  Add surface-reflection (multipath) effects to radar detections.
%
%   Team Mach 1 — UW Senior Capstone (Boeing-sponsored), built on Team
%   Adeptus' TrackBench / Rainy Day framework.
%
%   STATUS: SKELETON (v0). Returns detections unchanged. The first PR only
%   proves the plumbing: run-file toggle -> loadRunFile -> runDetections ->
%   this function, with runTestPlan still at 27/27.
%
%  PHYSICS (to be filled in from the team's multipath spec)
%    Radar energy reaches a target two ways: the direct path, and a path that
%    bounces off the ground/sea surface. Two effects matter for tracking:
%
%    1. Ghost detections (Phase 2)
%       The reflected path makes the target appear at its mirror image below
%       the surface: (x, y, z) -> (x, y, 2*h_surface - z) in an up-positive
%       frame. Ghost strength scales with the surface reflection coefficient
%       |rho| (water ~0.9, rural ~0.3, urban/mountain lower).
%       -> Add ghost objectDetections with TargetIndex = -1 (false alarm),
%          with probability that scales with |rho|.
%       !! Check whether the scenario frame is NED (z down) or ENU (z up)
%          before mirroring. applyDopplerFade's header says NED.
%
%    2. Lobing / fading (Phase 3)
%       Direct and reflected waves interfere. Two-ray pattern-propagation
%       factor:
%           dPhi = 4*pi*h_r*h_t / (lambda*R)
%           F    = |1 + rho*exp(-1j*dPhi)|
%       Pd rises where F > 1 (constructive) and drops near nulls (F ~ 0).
%       -> Randomly drop real detections where F is small.
%
%  REFERENCES
%    [1] MathWorks, "Simulate Radar Ghosts Due to Multipath Return"
%        https://www.mathworks.com/help/radar/ug/simulating-radar-ghosts-due-to-multipath.html
%    [2] MathWorks, "Airborne Target Height Estimation Using Multipath Over Sea and Land"
%        https://www.mathworks.com/help/radar/ug/airborne-target-height-estimation-using-multipath-over-sea-and-land.html
%    [3] Skolnik, "Introduction to Radar Systems," 3rd ed. (multipath / lobing)
%
%  INPUTS (same pattern as applyDopplerFade)
%    dets        : cell array of objectDetection
%    sensorPos   : [x,y,z] radar position (scenario frame, metres)
%    targets     : struct array of target poses (Position, Velocity, PlatformID)
%    sensorInfo  : sensor metadata struct (si) from runDetections
%    mpConfig    : struct, optional fields:
%                    reflection_coeff : |rho| override, 0..1 (default 0.5)
%                    ghosts           : logical, add ghost dets (default true)
%                    lobing           : logical, apply Pd fading (default false)
%
%  OUTPUTS
%    dets        : modified cell array (real detections + any ghosts)
%    diagInfo    : struct of counts for logging / tests

    if nargin < 5 || isempty(mpConfig); mpConfig = struct(); end
    rho        = getOrDefault(mpConfig, 'reflection_coeff', 0.5);
    doGhosts   = getOrDefault(mpConfig, 'ghosts', true);
    doLobing   = getOrDefault(mpConfig, 'lobing', false);

    diagInfo = struct('nIn', numel(dets), 'nGhostsAdded', 0, ...
                      'nLobingDropped', 0, 'rho', rho);

    if isempty(dets) || isempty(targets); return; end

    % ---- Phase 3: lobing (drop real detections near interference nulls) ----
    if doLobing
        % TODO: for each detection with TargetIndex > 0:
        %   find its target, compute R, h_r, h_t, lambda (from sensor freq),
        %   compute F, keep with probability ~ min(1, F^2) (or per spec).
    end

    % ---- Phase 2: ghosts (mirror-image detections below the surface) ----
    if doGhosts
        % TODO: for each real detection with TargetIndex > 0:
        %   with probability p(rho), copy the objectDetection, mirror the
        %   z-component of Measurement about the surface height, set
        %   ObjectAttributes TargetIndex = -1, and append to dets.
    end

    diagInfo.nOut = numel(dets);
end

function val = getOrDefault(s, field, default)
    if isstruct(s) && isfield(s, field); val = s.(field); else; val = default; end
end
