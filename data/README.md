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

## Why the data is not in this repository

The simulated cubes are generated from the public WHU-HongHu and
Washington DC Mall datasets, which have their own redistribution terms.
Download the originals from their providers and regenerate the noisy cubes
with the scripts of the accompanying manuscript.
