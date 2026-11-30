# Device-Level Transistor Hacks

## The core insight
Transistors are analog devices underneath. At high frequency their parasitics ring. That ringing is a physical continuum you can hijack without touching the instruction stream.

## Techniques

### 1. Core-as-sensor (TEMPEST inversion)
Inactive cores emit electromagnetic leakage proportional to their internal state. Read the RF side-channel from an adjacent core without activating it. You're using computation as a sensor, not a processor.

### 2. Resonant virus surface
A frequency-domain payload that couples to another core's parasitic resonance. Not an instruction injection — a standing wave that the target core's own clock structure amplifies. Rowhammer is the published cousin: electrical coupling through shared memory rows. This is the frequency-domain analog.

### 3. Voltage-domain modulation
Undervolt or overvolt a specific power domain to shift threshold voltages. Plundervolt showed this flips bits. The inverse: use controlled voltage shifts as a computation primitive — the silicon's own nonlinearity becomes the operator.

### 4. Clock-domain crossing as a mixer
Two clock domains at incommensurate frequencies produce beat notes. Those beats are a physical Fourier transform happening in the metal. You can read the beat frequency as a result without any digital logic.

## The honest bound
These are real physical effects with published security literature behind them. Weaponizing them for computation rather than exploitation is unexplored territory. The gap isn't physics — it's that nobody's framed the side-channel as a feature.
