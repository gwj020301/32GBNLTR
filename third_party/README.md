# Third-party code

`NLTR/` is the reference implementation of

> Y. Chen, W. He, N. Yokoya, T.-Z. Huang, and X.-L. Zhao,
> "Nonlocal Tensor-Ring Decomposition for Hyperspectral Image Denoising,"
> *IEEE Trans. Geosci. Remote Sens.*, 2020.

released by the authors for research use. It is included here **unchanged**,
except that `demo.m` and the sample data `Test.mat` were removed because the
demo depends on a large set of unrelated comparison methods.

Source: the authors' project page (`chenyong1993.github.io`).

## What is used

| File | Role |
|---|---|
| `TRD_function/NLTR_DeNoising.m` | main entry point |
| `TRD_function/ParSetTR.m` | preset selection by noise level |
| `TRD_function/TR_dec.m` | per-group TR low-rank solver |
| `TRD_function/Cub2Patch.m`, `Patch2Cub.m` | patch extraction / aggregation |
| `TRD_function/Block_matching.m`, `NeighborIndex.m` | nonlocal grouping |
| `TRD_function/coreten2tr.m`, `Gfold.m`, `Gunfold.m`, `tenmat_sb.m`, `TR_initcoreten.m`, `Z_neq.m` | TR algebra |
| `quality_assess/` | PSNR/SSIM utilities (not required by the runner) |

## Reproducibility notes

- Patch buffers are allocated in `single` inside `Cub2Patch.m`; keep that.
- `coreten2tr.m` allocates `prod(S) x r1^2` doubles per call, i.e. **0.98 GB**
  for a 200×200×210 image with `K = 200`. That is the reason a 32 GB machine
  is required; do not "fix" it by shrinking `K` (see the main README).
