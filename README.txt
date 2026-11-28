================================================================================
2D ROCKET FLIGHT SIMULATOR (MATLAB)
================================================================================

A 3-DOF point-mass flight simulator in MATLAB. It flies a two-stage rocket
from liftoff through powered ascent, coast, lifting re-entry, drogue and main
parachutes, to ground impact. It then plots telemetry and prints key numbers
(Max-Q, MECO, SECO, apogee, parachute deployment, landing).

I built it over the summer after my first year of Aerospace Engineering.
Coursework covered the mechanics and differential equations; the aerodynamics,
atmosphere and numerical integration I taught myself. It is a simplified 2D
model, not a high-fidelity simulator, and it has not been validated against
real flight data.


CONTENTS
--------------------------------------------------------------------------------
  1. Overview
  2. Project structure
  3. Running it
  4. Configuration
  5. Flight phases
  6. Physics
  7. Telemetry output
  8. Assumptions and limitations
  9. Troubleshooting
 10. Future development
 11. Status and disclaimer


1. OVERVIEW
--------------------------------------------------------------------------------
The vehicle is a point mass with four states:

    Y = [x, y, vx, vy]

    x   downrange position (m)
    y   altitude (m)
    vx  horizontal velocity (m/s)
    vy  vertical velocity (m/s)

MATLAB's ode45 integrates the equations of motion. The flight is split into
four separate integrations (one per phase), each with its own vehicle and
aerodynamic parameters. Event functions end each phase at the right moment,
and the final state of one phase becomes the starting state of the next.

Main features:

  - Variable mass, pressure-dependent thrust, drag, lift, altitude-dependent
    gravity and a simplified centrifugal term
  - Separate first-stage, second-stage, re-entry and parachute configurations
  - ISA atmosphere, optionally replaced by real Open-Meteo temperature and
    pressure data for a chosen site and date
  - Event-driven parachute deployment, with gradual canopy inflation
  - Telemetry dashboard with five tabs, Max-Q, apogee and parachute markers - Made
    for dark mode


2. PROJECT STRUCTURE
--------------------------------------------------------------------------------
    Rocket_Simulator/
        Rocket_Simulator_MAIN.mlx
        flight_solver.m
        get_isa_density.m
        drogue_event.m
        chute_event.m
        ground_event.m

Rocket_Simulator_MAIN.mlx
    Main Live Script. Vehicle data, launch site and date, weather download,
    the four flight phases, telemetry and plots.

flight_solver.m
    Equations of motion. Computes the state derivatives from thrust, mass,
    gravity, drag and lift. Receives the density, pressure and gravity
    functions from the main script.

get_isa_density.m
    Temperature, pressure and density vs altitude (ISA layers). Used as the
    fallback above the weather data.

drogue_event.m
    Ends a phase when altitude falls through 7,620 m (25,000 ft).

chute_event.m
    Ends a phase when altitude falls through 2,895 m (9,500 ft).

ground_event.m
    Ends a phase when altitude falls through 0 m.

All three event functions only trigger on a falling crossing.


3. RUNNING IT
--------------------------------------------------------------------------------
Requirements:

  - MATLAB with Live Script support. xline and uitab are used, so R2018b or
    newer. Only base MATLAB functions are needed (ode45, interp1, webread).
  - An internet connection, because the script downloads Open-Meteo data on
    every run.

Steps:

  1. Put all files in the same folder and make it the MATLAB current folder.
  2. Open Rocket_Simulator_MAIN.mlx.
  3. Edit the configuration values (next section).
  4. Run the script. It prints progress and the flight summary, then opens
     the telemetry dashboard.


4. CONFIGURATION
--------------------------------------------------------------------------------
  select_site         Launch site (exact string, see list below)
  launch_date         datetime("yyyy-MM-dd"). Open-Meteo has data from
                      2021-01-01 to 14 days from today; anything else errors
  launch_hour         Hour of day, 0-23
  select_rocket       "Saturn V" or "Falcon 9"
  Stage1.Pitch        Angle (degrees) the first-stage thrust direction ramps
                      down to
  Stage2.Pitch        Angle (degrees) the second-stage thrust direction ramps
                      down to
  Stage2.BurnTime     Second-stage burn time (s)
  Stage2.CoastCd      Drag coefficient after second-stage cutoff (re-entry)
  Stage2.CoastCl      Lift coefficient after second-stage cutoff (re-entry)
  Stage3.InflationTime  Drogue inflation time (s)
  Stage4.InflationTime  Main parachute inflation time (s)

Launch sites:

  "Cape Canaveral"
  "IST Alameda"
  "EuRoc's Launch Site"
  "Baikonur Cosmodrome"
  "Kourou - Guiana Space Center"

The site only sets the latitude and longitude for the weather request. It does
not change the physics (there is no Earth rotation).

Pitch is measured from the horizontal: 90 is vertical, 0 is horizontal. It
changes linearly in time from the start value to the target over the burn.

Stage4 is copied from Stage3 in the script, so Stage4.InflationTime has to be
set after that copy, otherwise it keeps the drogue value.


Settings that give a return with moderate loads
-----------------------------------------------
The pitch angles and burn time decide whether the vehicle comes back at all.
These values were tested in MATLAB with the Falcon 9 configuration:

    Stage1.Pitch          = 15;
    Stage2.Pitch          = 0;
    Stage2.BurnTime       = Vehicle.Stage2_FuelMass / Stage2.MassFlowRate;
                            % about 374 s
    Stage2.CoastCd        = 1.5;
    Stage2.CoastCl        = 0.4;
    Stage3.InflationTime  = 2;
    Stage4.InflationTime  = 8;

Example run (Falcon 9, Kourou, a past launch date) - Current Setup:

    Max-Q           45.7 kPa at 63.5 s
    MECO            146.7 s
    SECO            520.7 s
    Apogee          167.6 km at 334.9 s
    Peak speed      about 9 km/s, shortly after SECO
    Downrange       about 5,450 km
    Drogue deploy   1,256.5 s at 7.62 km, 105 m/s
    Main deploy     about 1,320 s at 2.9 km, about 67 m/s
    Landing         about 1,660 s (about 28 minutes), about 7.7 m/s
    Acceleration    about 5 g at MECO and SECO, about 3.5 g peak
                    deceleration on re-entry, about 3 g when the mains
                    inflate

The main deploy and landing figures are approximate. The exact values are
printed in the console when you run the script.

Why the re-entry skips
----------------------
The altitude dips to about 60 km, climbs back to about 75 km and then comes
down. This is a skip, and it comes from three things in the model:

  1. Speed. The vehicle reaches about 9 km/s, above real orbital speed at
     that altitude (about 7.8 km/s). At that speed the centrifugal term is
     capped at g, so gravity is almost completely cancelled.
  2. Fixed lift direction. Lift always points perpendicular to the velocity,
     rotated upward. There is no roll control to steer it.
  3. Lift larger than the remaining gravity. With almost no net gravity, the
     upward lift is enough to make the vehicle climb until drag has slowed it
     down and gravity takes over again.

The skip shows up as two small dynamic pressure bumps of about 8 and 10 kPa.

Skipping is real. Capsules returning from the Moon (about 11 km/s) are
designed to skip, and they steer the lift vector with roll to control it.
Returns from low Earth orbit usually do not skip. The size and timing of the
skip here are a result of the simplified model, not a prediction of what a
real vehicle would do. Lowering Stage2.CoastCl gives a shallower skip, but a
higher peak load. Other sites and dates change the numbers slightly.

The window is narrow: a degree or two more pitch can leave the vehicle stuck
on a straight line (see Troubleshooting).


Adding a rocket
---------------
Add a case to the "switch select_rocket" block and define the same Vehicle.*
fields as the existing ones:

  Stage 1:  dry mass, fuel mass, sea-level and vacuum thrust, sea-level and
            vacuum Isp, reference area, Cd
  Stage 2:  dry mass, fuel mass, sea-level and vacuum thrust, Isp, reference
            area, Cd
  Payload:  Vehicle.PayLoad

The simulator runs with any values, but the results are only meaningful if the
numbers are physically reasonable and consistent with each other. The built-in
data is approximate and comes from mixed sources. Saturn V is squeezed into two
stages instead of its real three.


5. FLIGHT PHASES
--------------------------------------------------------------------------------
Phase 1: First-stage ascent
    Starts:  t = 0, on the ground, zero velocity
    Ends:    fuel runs out (MECO)
    Model:   Stage 1 thrust, mass, area and Cd. Pitch ramps from 90 degrees
             to Stage1.Pitch.

Phase 2: Second stage and coast
    Starts:  MECO state
    Ends:    altitude falls through 7,620 m
    Model:   Mass is reset to stage 2 + payload (stage 1 is simply dropped).
             Pitch ramps to Stage2.Pitch until SECO. After SECO the vehicle
             points along its velocity and switches to the re-entry
             aerodynamics: 4x the stage 2 reference area, CoastCd, CoastCl.

Phase 3: Drogue descent
    Starts:  drogue event
    Ends:    altitude falls through 2,895 m
    Model:   2 chutes, 7.01 m diameter, Cd 1.2, no lift. The area grows
             linearly to full size over Stage3.InflationTime.

Phase 4: Main parachutes
    Starts:  chute event
    Ends:    altitude reaches 0 m
    Model:   3 chutes, 35.35 m diameter, Cd 1.75, no lift. The area grows
             linearly to full size over Stage4.InflationTime.

The parachute sizes are Orion-style values and are applied to the stage 2 +
payload mass whatever vehicle is selected.


6. PHYSICS
--------------------------------------------------------------------------------
Dynamic pressure, drag and lift

    q = 1/2 * rho * V^2
    D = q * Cd * A
    L = q * Cl * A

  q    dynamic pressure
  rho  atmospheric density
  V    vehicle speed
  A    reference area

Drag acts along the velocity. Lift is only used in the coast and re-entry
configuration and acts perpendicular to the velocity (it helps the vehicle
skim the atmosphere). During powered flight lift is zero.

Gravity

    g(h) = mu / (R_E + h)^2

This is equivalent to g0 * (R_E / (R_E + h))^2, with mu = g0 * R_E^2.

Centrifugal term

A simplified relief is added to the vertical acceleration to represent Earth's
curvature at high horizontal speed:

    a_c = min( vx^2 / (R_E + h), g )

The min() stops it from ever exceeding gravity. This is a flat-2D shortcut,
not an orbital model.

Thrust and mass

  - Thrust is interpolated between sea-level and vacuum values using ambient
    pressure:  T = T_vac - (T_vac - T_sl) * P / 101325
  - Mass flow is T_vac / (Isp_vac * g0), constant during the burn.
  - Burn time is fuel mass divided by mass flow.
  - A stage counts as "burning" only if its BurnTime is greater than zero.
    This matters for the parachute stages, which have BurnTime = 0 (without
    the check, the pitch calculation divides 0 by 0 and the whole state
    becomes NaN).

Parachute inflation

During the parachute phases the effective area is

    A_eff = A_full * min(1, t_local / InflationTime)

where t_local is the time since that phase started. Without this, the chutes
would open at full size in a single step. For the main parachutes that gives
a deceleration of about 50 g. With an 8 s inflation it is about 3 g.

Atmosphere

  - get_isa_density.m gives ISA-style temperature, pressure and density in
    three layers (troposphere, lower stratosphere, upper stratosphere). It
    sets density to zero above 85 km.
  - The main script downloads temperature and geopotential height at 13
    pressure levels (1000 to 30 hPa) from Open-Meteo for the chosen site,
    date and hour, and converts them to density with the ideal gas law.
    Density and pressure below the top level are interpolated from that
    data. Above it (roughly 24 km) the model falls back to ISA and an
    exponential pressure decay.
  - Launch altitude is treated as sea level.


7. TELEMETRY OUTPUT
--------------------------------------------------------------------------------
After the four phases are joined into one dataset, the script prints:

  - Maximum dynamic pressure and its time (Max-Q)
  - MECO time and SECO time
  - Apogee altitude and time
  - Drogue deployment: time, altitude and speed
  - Main parachute deployment: time, altitude and speed
  - Landing: time and speed

and opens one window, "Flight Telemetry Dashboard", with five tabs:

  1. Trajectory
     Altitude vs downrange distance, with markers where the drogue and main
     parachutes deploy.

  2. Velocity
     Speed vs mission time, with MECO, SECO, apogee, drogue and main marked.

  3. Acceleration
     In multiples of g, with MECO, SECO, drogue and main marked.

  4. Dynamic pressure
     In kPa vs time, with Max-Q, drogue and main marked.

  5. Descent
     A zoomed view of the parachute phase: altitude and speed from 30 s
     before drogue deployment to landing, on two y-axes.

Notes on reading the plots:

  - The acceleration plot is the rate of change of speed divided by g0. It is
    not what an accelerometer on the rocket would read, and it does not
    include gravity or direction changes.
  - Max-Q is searched only up to apogee.
  - The ode45 maximum step is 1 s.


8. ASSUMPTIONS AND LIMITATIONS
--------------------------------------------------------------------------------
Point mass (3-DOF)
    No roll, pitch or yaw dynamics, angular velocity, moments of inertia,
    centre-of-gravity movement or aerodynamic moments. The thrust direction
    simply follows the pitch schedule.

Simple aerodynamics
    Cd and Cl are fixed per configuration. They do not depend on Mach number,
    angle of attack or Reynolds number.

Spherical Earth
    No Earth rotation, Coriolis effect, J2 perturbation (the effect of Earth's
    non-spherical shape on orbits), atmospheric rotation or launch-site
    rotational velocity.

Ideal guidance
    The thrust direction follows a fixed linear pitch ramp. It is not a true
    gravity turn, and there is no closed-loop guidance or attitude control.

Simplified atmosphere
    ISA plus the Open-Meteo temperature and pressure profile. No wind,
    turbulence or weather dynamics.

No thermal model
    Dynamic pressure and loads are computed, but heating is not. There is no
    convective heating (heat transfer between a surface and moving gas),
    radiative heating, ablation (material eroding or melting away) or thermal
    protection system.

Simplified parachutes
    Fixed effective area and Cd, with a linear area ramp for inflation. No
    reefing, canopy deformation, line loads, failures, drift or wind. The
    inflation times (2 s and 8 s) are chosen values, not measured ones.

Simplified staging
    Stage 1 disappears at MECO with no separation dynamics and no recovery.

Other things to be aware of:

  - Vehicle data is approximate and not authoritative.
  - At orbital speeds the centrifugal cap can cancel gravity completely, so
    the model is unreliable there (see Troubleshooting). The Falcon 9 numbers
    can reach speeds above real orbital speed.
  - Re-entry loads depend mostly on entry speed and entry angle. In my tests a
    short suborbital arc (apogee 100 to 250 km) came back steeply with roughly
    9 to 20 g. Only shallow, near-orbital entries gave a few g.


9. TROUBLESHOOTING
--------------------------------------------------------------------------------
The vehicle never comes back (straight-line trajectory, constant speed,
thousands of km downrange)
    At high horizontal speed with a positive climb rate, vx^2 / (R_E + h)
    exceeds g, so the cap makes the net vertical acceleration zero and gravity
    never pulls the vehicle back. Lower Stage2.Pitch or Stage1.Pitch, or
    shorten the burn.

Main deploy and landing show NaN, and the plot stops at the drogue
    The parachute stages have BurnTime = 0. If flight_solver.m does not check
    that BurnTime is greater than zero before using the "burning" branch, the
    pitch calculation divides 0 by 0 at the first step and everything after
    becomes NaN. Make sure flight_solver.m has:

        burning = Stage.BurnTime > 0 && t_local <= Stage.BurnTime;

    and uses "if burning" in place of "if t_local <= Stage.BurnTime".

Huge deceleration spike (about 50 g) when the main parachutes open
    The canopy is opening at full size in one step. Set Stage3.InflationTime
    and Stage4.InflationTime (Stage4 after the Stage4 = Stage3 copy).

Re-entry loads are very high
    Short, steep flights give high loads. Use the near-orbital settings above,
    or raise Stage2.CoastCl (0.6 lowers the peak load noticeably but stretches
    the range).

Error about the launch date
    The date must be between 2021-01-01 and 14 days from today.

Error fetching weather data
    The script needs internet access, and the Open-Meteo archive may have no
    valid data for some date and hour combinations.

"Unrecognized function or variable"
    Make sure all .m files are in the same folder as the Live Script, and that
    the site name matches one of the strings above exactly.


10. FUTURE DEVELOPMENT
--------------------------------------------------------------------------------
Ideas for later:

  - 6-DOF rigid-body dynamics (position and rotation in x, y and z)
  - Quaternion attitude representation (a four-component vector describing 3D
    orientation)
  - Engine gimbal and thrust-vector control (steering in and out of the
    atmosphere)
  - Closed-loop guidance (comparing where the vehicle is with where it should
    be)
  - Earth rotation and Coriolis effects
  - A proper orbital model in place of the centrifugal shortcut, and
    higher-fidelity orbit propagation
  - Mach-dependent aerodynamic coefficients
  - Angle-of-attack modelling
  - Roll control of the lift vector during re-entry
  - Wind and atmospheric uncertainty
  - Convective and radiative heating, and ablative heat-shield modelling
  - More detailed parachute dynamics (reefing, real inflation curves)
  - Launch-site elevation
  - Real-time 3D visualisation


11. STATUS AND DISCLAIMER
--------------------------------------------------------------------------------
Status: active development.

The current version is a complete end-to-end 2D flight simulation:

  - 3-DOF point-mass dynamics with numerical ODE integration
  - Multi-stage propulsion and variable mass
  - Drag, lift, altitude-dependent gravity and a simplified centrifugal term
  - ISA atmosphere with optional Open-Meteo data
  - Event-driven parachute deployment with gradual inflation
  - Telemetry, Max-Q and apogee analysis, five-tab dashboard

It is mainly a personal project for learning aerospace engineering.

Disclaimer: this simulator uses simplified and approximate vehicle,
aerodynamic, atmospheric and guidance models. It is for educational use only
and must not be used for launch planning, vehicle design, flight operations or
any safety-critical analysis.