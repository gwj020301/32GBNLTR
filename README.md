# NLTR baseline for HSI denoising (32 GB RAM ready)

A thin, reproducible runner around the **Nonlocal Tensor-Ring (NLTR)** denoiser
of Chen *et al.* (TGRS 2020), used as the TR backbone in our backbone
comparison. It fixes the peak-memory problem that stops NLTR from running on
16 GB machines and pins down the parameters that matter.

Everything needed to run is in the repository: code, the six simulated cubes
(~199 MB) and the metrics scripts.

---

## 1. What to run

Four settings are needed for the comparison table. All four must be run in the
**same mode** so that the numbers are comparable.

| Setting | Cube | Size | Role in the manuscript | `paper` mode | `fast` mode |
|---|---|---|---:|---:|---:|
| `WDC_C1` | `data/simu_WDC/wdc_gd` | 100×100×100 | Table VIII, column 1 | ~30–40 min | ~15–20 min |
| `WDC_C4` | `data/simu_WDC/wdc_gsdi` | 100×100×100 | Table VIII, column 2 | ~30–40 min | ~15–20 min |
| `HongHu_C1` | `data/simu_honghu/honghu_gd` | 200×200×210 | Table VIII, column 3 | **~6–8 h** | ~1.5–2 h |
| `HongHu_C4` | `data/simu_honghu/honghu_gsdi` | 200×200×210 | Table VIII, column 4 | **~6–8 h** | ~1.5–2 h |

One command runs all four:

```matlab
run_all('paper')       % or run_all('fast')
```

> **Mode matters.** The WDC entries currently in the manuscript were produced
> with the `fast` mode (2 outer × 100 inner iterations). If you run the four
> settings in `paper` mode, the WDC values change slightly and the WDC columns
> of the table must be updated to the new numbers. Do not mix modes across
> columns.

---

## 2. Quick start

```matlab
check_setup                              % RAM, toolbox, third-party code, data
run_nltr_baseline('HongHu_C1','paper')   % one setting
run_all('paper')                         % all four, then a summary table
```

`check_setup` prints `[OK]` for every file it finds; all six data files should
be `[OK]` in a fresh clone.

---

## 3. What is recorded

Each run appends to a per-setting folder:

```
results/
├─ WDC_C1/
│   ├─ NLTR.mat        % struct: X = denoised tensor, H×W×B double in [0,1]
│   └─ metrics.csv     % one row per run: NLTR,seconds,mpsnr
├─ WDC_C4/ ...
├─ HongHu_C1/ ...
├─ HongHu_C4/ ...
└─ summary.csv         % set by run_all: setting,mode,seconds,mpsnr
```

| File | Content | How it is used |
|---|---|---|
| `metrics.csv` | `method,seconds,mpsnr` — one row appended per run | the two numbers that go into the table (runtime and accuracy) |
| `NLTR.mat` | `X`: the denoised cube | visual comparison (pseudo-colour panels) and any later metric |
| `summary.csv` | all four settings, one row each | paste into the manuscript |

**What to send back**: the two `HongHu_*/metrics.csv` files (or `summary.csv`),
plus optionally the `NLTR.mat` files if the visual panels should be redrawn.
The runtime is measured across the whole denoising call, excluding data loading.

---

## 4. Requirements

| Item | Requirement |
|---|---|
| MATLAB | R2021b or newer (R2024b used here) |
| Toolbox | Parallel Computing Toolbox (`parfor` inside NLTR) |
| RAM | **≥ 32 GB** for 200×200×210 at the paper settings |
| Disk | ~250 MB for the repository, ~1 GB of scratch for the results |

Peak memory at the paper settings (this is where the 32 GB requirement comes
from):

| Buffer | Size |
|---|---:|
| patch matrices `Y`, `N_Y` (single) | 2.3 GB |
| `Temp`, one group per key patch | 9.7 GB |
| `coreten2tr` rebuild, per worker | 0.98 GB |

---

## 5. Parameters

`run_nltr_baseline` calls `ParSetTR(sigma_255)`, which selects the preset from
the noise level:

| sigma (0–255) | outer iters | inner TR iters | K (patches/group) | TR rank |
|---|---:|---:|---:|---|
| ≤ 10 | 2 | 500 | 200 | [12 8 8] |
| ≤ 30 | 3 | 300 | 200 | [9 3 3] |
| ≤ 50 | **4** | **200** | **200** | [9 3 3] |
| ≤ 100 | 5 | 100 | 200 | [9 3 3] |

`MODE` selects how much of that preset is used:

| Mode | outer | inner | K | step | Use |
|---|---:|---:|---:|---:|---|
| `paper` | 4 | 200 | 200 | 5 | the published preset — use for the final table |
| `fast` | 2 | 100 | 200 | 5 | quick pass / reproduces the current WDC numbers |

The step stays at 5 in both modes: on a 32 GB machine there is no need to
subsample key patches, and subsampling damages the nonlocal averaging.

---

## 6. Notes and caveats

- **Do not lower K below 200** to save memory. At K = 100 some patch groups
  become ill-conditioned in `TR_dec` and produce NaN in ~0.3 % of the pixels,
  which makes the metric meaningless (it can read 156.5 dB).
- **Do not split the image spatially** as a workaround. It removes the OOM but
  costs ~1.0 dB (measured on WDC: 25.63 → 24.59 dB) and penalises NLTR against
  methods that ran on the full image.
- Keep the `single` precision of the patch buffers set in `Cub2Patch.m`.
- A GPU does not help: the implementation is CPU MATLAB with `parfor`.

Verified run (this repository, `fast` mode, WDC Case 1):
`1178.5 s, MPSNR = 25.63 dB, NaN = 0` — matches the manuscript.

---

## 7. Reference

> Y. Chen, W. He, N. Yokoya, T.-Z. Huang, and X.-L. Zhao,
> "Nonlocal Tensor-Ring Decomposition for Hyperspectral Image Denoising,"
> *IEEE Trans. Geosci. Remote Sens.*, 2020.
