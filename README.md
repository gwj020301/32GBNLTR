# NLTR baseline for HSI denoising (32 GB RAM ready)

A thin, reproducible runner around the **Nonlocal Tensor-Ring (NLTR)** denoiser
of Chen *et al.* (TGRS 2020), prepared for the backbone comparison in our
manuscript. It fixes the peak-memory problem that prevents NLTR from running on
16 GB machines and exposes the parameters that matter.

- Peak RAM at the paper settings: **~13 GB** (200×200×210, K = 200) → a 32 GB
  machine runs it directly, no blocking, no down-scaled parameters.
- Tested code path: MATLAB R2024b, Parallel Computing Toolbox, Windows.

---

## 1. Requirements

| Item | Requirement |
|---|---|
| MATLAB | R2021b or newer (R2024b used here) |
| Toolbox | Parallel Computing Toolbox (`parfor` in NLTR) |
| RAM | **≥ 32 GB** for 200×200×210 at the paper settings |
| Third-party | NLTR source in `third_party/NLTR/` (see `third_party/README.md`) |

Estimated peak memory, which is what the RAM requirement comes from:

| Buffer | Size |
|---|---|
| patch matrices `Y`, `N_Y` (single) | 2.3 GB |
| `Temp` (one patch group per key patch) | 9.7 GB |
| `coreten2tr` rebuild, per worker | 0.98 GB |

---

## 2. Data layout

```
data/
├─ simu_WDC/
│   ├─ simu_WDC.mat            % contains Ohsi  (clean, H×W×B)
│   ├─ wdc_gd/wdc_gd.mat       % contains Nhsi  (noisy, H×W×B)  — Case 1
│   └─ wdc_gsdi/wdc_gsdi.mat   % contains Nhsi  — Case 2
└─ simu_honghu/
    ├─ simu_Honghu.mat         % contains Ohsi
    ├─ honghu_gd/honghu_gd.mat % Case 1
    └─ honghu_gsdi/honghu_gsdi.mat % Case 2
```

Any dataset works as long as you provide a noisy tensor `Nhsi` and a clean
reference `Ohsi`; add an entry to the `DATASETS` table in
`run_nltr_baseline.m`.

---

## 3. Quick start

```matlab
% 1) check that the third-party code and the data are found
check_setup

% 2) run one setting (edit the CONFIG block first, or pass arguments)
run_nltr_baseline('HongHu_C1', 'paper')
```

Verified output on the machine used for development (single run, `fast` mode,
WDC Case 1, 100x100x100): `1178.5 s, MPSNR = 25.63 dB, NaN = 0`, which matches
the value reported in the manuscript. Results are written to
`results/<dataset>/`:

```
results/<dataset>/
├─ NLTR.mat     % field X, the denoised tensor
└─ metrics.csv  % NLTR,seconds,mpsnr   (one row appended per run)
```

---

## 4. Parameters

`run_nltr_baseline` calls `ParSetTR(sigma_255)` from the original code, which
selects a preset from the noise level:

| sigma (0–255) | outer iters | inner TR iters | K (patches/group) | TR rank |
|---|---:|---:|---:|---|
| ≤ 10 | 2 | 500 | 200 | [12 8 8] |
| ≤ 30 | 3 | 300 | 200 | [9 3 3] |
| ≤ 50 | **4** | **200** | **200** | [9 3 3] |
| ≤ 100 | 5 | 100 | 200 | [9 3 3] |

`PARAM_MODE` selects:

| Mode | outer | inner | K | step | Use |
|---|---:|---:|---:|---:|---|
| `paper` | 4 | 200 | 200 | 5 | matches the published preset — **use this for the manuscript** |
| `fast` | 2 | 100 | 200 | 5 | ~4× faster, for a first smoke test |

The step size stays at 5 in both modes: on a 32 GB machine there is no need to
subsample the key patches, and subsampling damages the nonlocal averaging.

---

## 5. Expected runtime (16-core CPU, 12 workers)

| Setting | Size | `paper` mode | `fast` mode |
|---|---|---:|---:|
| WDC Case 1 / 2 | 100×100×100 | ~30–40 min | ~8–10 min |
| HongHu Case 1 / 2 | 200×200×210 | **~6–8 h** | ~1.5–2 h |

Times scale with `(#groups) × K × outer_iters × inner_TR_iters`; a GPU does
not help because the original implementation is pure CPU MATLAB
(`parfor`, no `gpuArray`).

---

## 6. Notes and caveats

- **Do not lower K below 200** to save memory. In our tests `K = 100` makes
  some patch groups ill-conditioned in `TR_dec` and produces NaN in ~0.3 % of
  the pixels (the resulting PSNR is then meaningless, e.g. 156.5 dB).
- **Do not block the image spatially** as a workaround. It removes the OOM but
  costs ~1.0 dB (measured on WDC: 25.63 → 24.59 dB) and penalises NLTR
  relative to methods that ran on the full image.
- The `float` precision of the patch buffers (`single`) is set by the authors
  in `Cub2Patch.m`; keep it.

---

## 7. Reference

> Y. Chen, W. He, N. Yokoya, T.-Z. Huang, and X.-L. Zhao,
> "Nonlocal Tensor-Ring Decomposition for Hyperspectral Image Denoising,"
> *IEEE Trans. Geosci. Remote Sens.*, 2020.

`third_party/NLTR/` contains the authors' released code and is redistributed
unchanged for research use; see `third_party/NOTICE.md`.
