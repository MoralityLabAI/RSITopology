# KDV-HOLONOMY-01

The follow-up [KDV-HOLONOMY-02](higher/README.md) shows where the square law breaks down in higher rational collisions. It includes the six-pole counterexample, a general local concentration theorem and its Lean verification.

The next study [KDV-HOLONOMY-03](newton/README.md) resolves the full projected flux hierarchy along convergent Puiseux paths. It gives a three-scale KP collision and a pair of identical Newton polygons with different flux distributions.

The [KDV-HOLONOMY-04 Lean certificate](resolution/README.md) proves termination and completeness, gives a sharp bound on Newton depth and rules out positive limiting mass in the annuli between scales.

[KDV-HOLONOMY-05](physical/README.md) tests sharpness on fixed rational waves. A transverse KP collision attains arbitrary depth with a simple hole. Multiple first-jet holes obey a stricter bound, and fixed zero-energy KdV time collisions take exactly two zooms under the stated assumptions.

[KDV-HOLONOMY-06](orbits/README.md) rules out nontrivial equality in the 05 bound for every finite first-jet hole of multiplicity at least three. The new coefficient of the Bézout exponent is optimal across varying KP solutions.

[KDV-HOLONOMY-07](fixed/README.md) attains the optimal depth growth rate of two with one fixed rational KP field and wave at a fourfold hole. It also gives a fixed-field obstruction at other multiplicities under the stated hypotheses.

[KDV-HOLONOMY-08](rates/README.md) gives a finite formula for a specified field and an exact series for the class coefficient. It computes sharp regular-arc values through fourteen, at seventeen and at twenty-one, and constructs fixed fields with arbitrarily large rates.

[KDV-HOLONOMY-09](asymptotic/README.md) proves square-root growth on regular branches with one supported denominator increase and linear growth when repeated exceptional covers are admitted. The general regular growth rate remains open here.

## Verdict

**The chosen projection has genuine curvature. The tested poles have trivial wave monodromy.** These statements coexist. The recorded geometric phase requires a specified auxiliary mode, a metric on its value and derivative, and a comparison of the resulting lines in a fixed ambient space. The calculation neither identifies an intrinsic phase of the KdV field nor establishes a transformer effect.

| Question | Finding | Evidence |
|---|---|---|
| Do the candidates solve the equations? | Three exact rational solutions, including a moving transverse KP pair. Independent pole-sum differentiation gave scaled residual below $10^{-60}$ at 18 points. | [Derivation](THEORY.md) and [symbolic identities](receipts/exact.json) |
| What is multivalued? | A circuit around the discriminant permutes three cubic roots or two KP roots. The KdV fundamental matrix and the chosen KP wave sector return identically. | [Wave integration and sheets](receipts/continuation.json) |
| Can identical edge spectra hide distinct rotations? | Yes. The pinned graph admits both 127-vertex cycles. Their entire ordered retention sequences match algebraically. Their canonical angles differ by more than 0.61 radians, measured at 71.986° and 30.031°. | [Proof](BOUNDS.md) and [pinned results](receipts/pinned.json) |
| What happens near collision? | Positive projected curvature concentrates in three regions for cubic KdV and two for KP. The selected shrinking pole contours tend to zero phase. The finer contours approach a chosen 72° rotation in magnitude. | [Local charts and flux proof](COLLISION.md) and [all 30 circles](receipts/collision.json) |
| Which solver works best? | Fourier integration won on smooth representatives. Polar edges preserved covariance under independent basis changes. A deliberately ill-conditioned KP retrace showed 0.52 false distance from identity at 15 digits. | [Methods and controls](NUMERICS.md) and [plots](convergence.png) |
| Does this transfer to BPD? | No transport estimate qualified on these banks. Of 660 paired visit squares, 640 passed support and zero passed the retention gate. | [Frozen protocol](BPD_PROTOCOL.md), [results](BPD_RESULTS.md) and [receipt](receipts/banks.json) |

![Pole circles and wave-derivative contours](collision.png)

## What the certificate means

With $s$ proportional to pole separation, the plotted pole circles have radius $0.35s$. The orange centers mark the limiting locations, in the scaled plane, of neighborhoods of zeros of the **wave derivative**. The much smaller test circles there have radii proportional to $s^2$ in physical coordinates and contain no field pole. In their limiting line chart the radius is $1/2$, hence the signed phase $-2\pi/5$. Other radii or metrics produce other phases. The total positive flux of the specified projected line is $8\pi$ for separated cubic KdV and $6\pi$ for separated KP. After cancellation on the collision slice it is $2\pi$ for either family. Resolving the smaller scale accounts for the difference.

The matched-ring comparison is a strict separation from projector eigenvalues and edge singular values. Retention alone cannot see the angle. The polar part of the lineage stack can. Full ordered projectors already contain the necessary information. No superiority over all spectral algorithms follows. Graph-cycle rank and subspace rank are different here. Each admitted ring has one independent graph cycle, and the transported real plane has rank two.

The proof concerns rational examples in complexified coordinates. KdV has one spatial and one time dimension. KP adds a transverse coordinate. The KP wave calculation uses two selected solutions. It does not classify arbitrary initial data. The mathematical check covers analytic continuation, exact polynomial identities, the mesh bound and the collision limit. Arbitrary-precision refinements are numerical evidence without floating-point interval certification. Nine [Lean lemmas](Transport.lean) check the finite matrix layer using [standard axioms](receipts/lean.txt). The analytic claims have separate written arguments.

## Reproduce on CPU

Run in this directory on Python 3.12 with the [pinned packages](requirements.txt). A fresh environment can install them with `python -m pip install -r requirements.txt`. The commands overwrite local generated receipts. Timings will vary. No network is needed once dependencies and any optional reference data are present.

~~~sh
python exact.py
python certify.py
python experiment.py
python collision.py
python plot.py
python plot_collision.py
python -m pytest -q
~~~

The included tests recompute symbolic and numerical controls and check the archived parity and bank receipts. To regenerate those optional external checks, use an existing local RSITopology clone containing commit 1490351216907dcced264e1ab088b263fe8ff270 and the development cache described in [the protocol](BPD_PROTOCOL.md). Only the two whitelisted, digest-checked archives are accepted. The parity routines read the two pinned Python blobs with Git, verify their object IDs and execute them without checking out or editing the source repository.

~~~sh
python experiment.py --rsit /path/to/RSITopology --parity-only
python collision.py --rsit /path/to/RSITopology
python banks.py /path/to/centipede_blc_bae_01_cache
~~~

For Lean, the [Lake file](lakefile.toml) pins Mathlib to the locally checked commit. In a fresh project with dependencies available run the following. The original verification directly invoked Lean 4.35.0 with the prebuilt Mathlib and package library directories on LEAN_PATH. It made no changes to that cache.

~~~sh
lake update
lake exe cache get
lake env lean Transport.lean
~~~

### Files for further experiments

- [transport.py](transport.py) provides contour jets, numerical support, SVD admission, all three phase kernels and an adaptive reference.
- [continuation.py](continuation.py) integrates unprojected systems and independently checks the fields. [experiment.py](experiment.py) runs the comparison and optional pinned parity.
- [collision.py](collision.py) evaluates the divided differences in the resolved charts. [exact.py](exact.py) checks the equations and [certify.py](certify.py) gives rational error bounds.
- [banks.py](banks.py) uses NumPy on development files. Its Jacobian is the derivative of a fitted affine transition. No neural derivatives or training are assumed.
- The [theory note](THEORY.md) and [pilot protocol](BPD_PROTOCOL.md) give the sources, normalizations, pin references and scope of each comparison.
