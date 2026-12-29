# gbm-multi-framework
these codes are gbm multi-tier framework codes.
# gbm-multi-framework

**Separating disease-state discrimination from survival evidence and its reproducibility: a multi-tier machine-learning protocol applied to normal, primary and recurrent glioblastoma**

This repository contains the six R analysis scripts supporting our *Briefings in Bioinformatics* (Problem Solving Protocol) manuscript, covering IDH-wildtype glioblastoma (GBM) across normal (N), primary (P), and recurrent (R) states and a pan-cancer TCGA benchmark (LIHC, LUAD, LUSC, BRCA).

---

## Repository Contents

### GBM Main Pipeline
| Script | Comparison / Track | Revision | Key Notes |
| :--- | :--- | :--- | :--- |
| `11-3_5_개량6_261031r.R` | Normal vs. Primary (N-P) | `261031r` | Reference-primary alignment (`half`), linear ensemble champion |
| `12-3_5_개량6_261031r.R` | Normal vs. Recurrent (N-R) | `261031r` | Reference-primary alignment (`half`), linear ensemble champion |
| `13-3_5_개량6_261103s.R` | Primary vs. Recurrent (P-R) | `261103s` | Reference-primary alignment (`match`), `SYM-GUARD` (`HGNChelper 0.8.16`) |

### TCGA Pan-Cancer Benchmark
| Script | Comparison / Track | Revision | Key Notes |
| :--- | :--- | :--- | :--- |
| `11-3_5_타암종_Benchmark_개량11_261031r.R` | Normal vs. Primary (N-P) | `261031r` | Single-cohort TCGA (`LIHC`, `LUAD`, `LUSC`, `BRCA`) |
| `12-3_5_타암종_Benchmark_개량11_261031r.R` | Normal vs. Recurrent (N-R) | `261031r` | Stops at `[NR-GATE]` (insufficient recurrent samples in TCGA) |
| `13-3_5_타암종_Benchmark_개량11_261031r.R` | Primary vs. Recurrent (P-R) | `261031r` | Stops at `[PR-GATE]` (insufficient recurrent samples in TCGA) |

> **Note:** Version `261103s` applies `SYM-GUARD` to reconcile outdated gene symbols before gene-length matching (recovering previously dropped genes in `GSE139533`). All other pipeline steps follow revision `261031r`.

---

## Methodological Overview

1. **Multi-cohort assembly & WHO 2021 gating:** Harmonizes gene symbols (`HGNChelper`) and scales RNA-seq data to $\log_2(\text{TPM} + 1)$.
2. **Reference-primary alignment (`ALIGN-P`):** Aligns each GBM training cohort to its own reference primary tumours without group covariates (random seed `20261031`). Reference primaries are excluded from downstream analyses.
3. **First-tier linear ensemble tournament:** Evaluates 223 feature-selection × classifier combinations (5-fold patient-level cross-validation stratified by cohort × group, seed `123`). Champion ensembles are restricted to linear models (`Elites`, `Diverse`, `FS-Diverse`, `Simplicity`).
4. **Gatekeeper discordance filter:** Applies univariable Cox regression with Benjamini–Hochberg (BH) correction across champion genes, removes directionally paradoxical genes, and logs `STRICT` / `RELAXED` / `DISABLED` fallback modes.
5. **Second-tier survival-evidence stratification (`2ND-TIER`):** Evaluates 100 complementary patient half-sample pairs (200 halves, seed `20261026`) to label candidates as `Tier S` (BH $P < 0.05$), `Tier R` (selection frequency $\ge 0.6$, direction consistency $\ge 0.9$), or `Tier C`, alongside three-state trajectory descriptors (F1–F16).
6. **Leakage-controlled validation:** Repeats differential expression, feature selection, and tuning inside nested CV, leave-one-cohort-out (LOCO) evaluation, and within-cohort restricted label permutation.

---

## Data Sources

All datasets analysed are publicly available (no raw patient data are distributed in this repository):
- **GDC Data Portal:** TCGA-GBM, CPTAC-3, TCGA-LIHC, TCGA-LUAD, TCGA-LUSC, TCGA-BRCA (https://portal.gdc.cancer.gov)
- **CGGA:** CGGA-325, CGGA-693, CGGA normal brain (http://www.cgga.org.cn)
- **GEO:** GSE301596, GSE121720, GSE263588, GSE139533, GSE155434 (https://www.ncbi.nlm.nih.gov/geo/)

---

## Software Environment & Setup

- **R environment:** R only (the legacy Python bridge was removed in `PY-OFF`; no conda environment is required).
- **Key R packages:** `tidyverse`, `data.table`, `limma`, `sva`, `caret`, `glmnet`, `randomForest`, `xgboost` (wrapped via `XGB_COMPAT` for `xgboost 3.x` compatibility), `mboost`, `pls`, `MASS`, `naivebayes`, `gbm`, `nnet`, `kknn`, `pROC`, `survival`, `WGCNA`, `clusterProfiler`, `ReactomePA`, `DOSE`, `org.Hs.eg.db`, `GEOquery`, `HGNChelper`, `writexl`, `transport`, `moments`.
- **Gene symbol map:** `13-3_5_개량6_261103s.R` pins `HGNChelper` version `0.8.16`. To bypass the version check intentionally, run `options(sym_guard.allow_other_map = TRUE)` before sourcing.
- **Local paths:** Update the hard-coded Windows drive paths (e.g., `D:/TCGA-GBM`, `D:/cgga/325`, `D:/GEO_Manual_Downloads`, `main_output_dir`) inside each script to match your local directory layout before execution.
- **Execution:** Run each script in a fresh R session via `source("<script>.R", echo = TRUE, encoding = "UTF-8")`.

---

## Citation & Archive

A permanent archival snapshot of this repository is deposited in Zenodo: `https://doi.org/10.5281/zenodo.[RESERVED_DOI]`.

## License

MIT License.
