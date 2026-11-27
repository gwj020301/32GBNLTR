# Data

The runner expects HSI pairs `(Nhsi, Ohsi)` stored as MATLAB `.mat` files.
Put them under this folder with the layout below, or pass a different
`dataRoot` to `run_nltr_baseline`.

```
data/
├─ simu_WDC/
│   ├─ simu_WDC.mat               % Ohsi : clean reference, 100×100×100
│   ├─ wdc_gd/wdc_gd.mat          % Nhsi : noisy, Case 1 (Gaussian + deadlines)
│   └─ wdc_gsdi/wdc_gsdi.mat      % Nhsi : noisy, Case 2 (Gaussian + stripes + deadlines + impulse)
└─ simu_honghu/
    ├─ simu_Honghu.mat            % Ohsi : clean reference, 200×200×210
    ├─ honghu_gd/honghu_gd.mat    % Nhsi : Case 1
    └─ honghu_gsdi/honghu_gsdi.mat% Nhsi : Case 2
```

## Conventions

- Tensors are `H × W × B` double arrays in `[0, 1]` (the runner normalises
  each band to `[0, 1]` anyway, so raw digital numbers are also accepted).
- `Nhsi` is the network input; `Ohsi` is only used to compute the metric.
- To add your own dataset, append a row to the `D` table inside
  `run_nltr_baseline.m`.

## Simulated cases

| Name | Corruption |
|---|---|
| Case 1 (`gd`) | Gaussian noise, σ ~ U(0.1, 0.2) per band |
| Case 2 (`gsdi`) | Gaussian + stripe + deadline + impulse |

The noise level passed to `ParSetTR` is expressed on the 0–255 scale, so
σ = 0.157 corresponds to `sigma_255 = 40`.

## What is included here

All six cubes are committed to this repository (about 200 MB in total), so a
clone is immediately runnable:

| File | Size |
|---|---:|
| `simu_WDC/simu_WDC.mat` | 7.2 MB |
| `simu_WDC/wdc_gd/wdc_gd.mat` | 6.9 MB |
| `simu_WDC/wdc_gsdi/wdc_gsdi.mat` | 6.8 MB |
| `simu_honghu/simu_Honghu.mat` | 60.6 MB |
| `simu_honghu/honghu_gd/honghu_gd.mat` | 58.7 MB |
| `simu_honghu/honghu_gsdi/honghu_gsdi.mat` | 57.9 MB |

The cubes are cropped from the public WHU-HongHu and Washington DC Mall
scenes; if you redistribute them, keep the citation of the original data
providers and of the manuscript that defines the corruption model.
