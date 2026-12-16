# ChasingBirds: Multi-Modal Diffusion Model for Joint Text and Image to Audio Generation

Generate clean, isolated bird vocalizations conditioned on either a bird's **common name (text)** or an **image** of a bird.

## Overview

Wild bird sound recordings often suffer from background noise (wind, overlapping species) and class imbalance. Instead of relying on denoising or source separation, this project fine-tunes **AudioLDM** (`audioldm-s-full`, 181M parameters, with frozen VAE and HiFi-GAN vocoder) on curated bird datasets and integrates **AudioCLIP** to align text, image, and audio embeddings in a shared space for multi-modal bird audio synthesis.

### Key Components

- **Text-to-Audio (`AudioLDM`):** Fine-tuned the 181M-parameter `audioldm-s-full` model (keeping the VAE and HiFi-GAN vocoder frozen) on iNaturalist Sounds (`iNat_s`) and BirdSet / Xeno-canto (`XCM`, `XCL`), using bird **common names** as prompts. Common names were chosen over scientific names because taxonomic updates introduce synonyms in iNaturalist metadata.
- **Image-to-Audio (`AudioCLIP`):** Native AudioLDM uses CLAP (audio) and RoBERTa (text), which lack an image encoder. Replacing them with **AudioCLIP** (CLIP text/image encoders + ESResNeXt audio encoder) aligns all three modalities in a shared embedding space. After 36 epochs of fine-tuning AudioCLIP on `iNat_i-XCL_mod`, text-audio species matching accuracy improved from **0.26%** to **80.12%**, enabling image-conditioned audio generation at inference time.

## Architecture Overview

The pipeline replaces AudioLDM's native CLAP/RoBERTa encoders with **AudioCLIP** so the Latent Diffusion Model (LDM) can be trained on audio embeddings (`Eˣ`) and conditioned at inference time on either bird images (`Eᶻ`) or bird common-name text (`Eʸ`):

```mermaid
flowchart LR
    subgraph Training["Training (Fine-Tuning LDM)"]
        AX["Bird Audio x"] --> STFT["STFT + MelFB"]
        STFT --> VAEE["VAE Encoder (Frozen)"]
        VAEE -->|z₀| LDM
        AX --> AC_A["AudioCLIP: ESResNeXt"]
        AC_A -->|Audio Embedding Eˣ| LDM["Latent Diffusion UNet (Fine-tuned)"]
    end

    subgraph Inference["Sampling / Inference"]
        IMG["Bird Image z"] --> AC_I["AudioCLIP: CLIP Image-Head"]
        TXT["Bird Common Name y"] --> AC_T["AudioCLIP: CLIP Text-Head"]
        AC_I -->|Image Embedding Eᶻ| LDM_I["Latent Diffusion UNet (DDIM + CFG)"]
        AC_T -->|Text Embedding Eʸ| LDM_I
        NOISE["Gaussian Noise z_N"] --> LDM_I
        LDM_I -->|Denoised Latent ẑ₀| VAED["VAE Decoder (Frozen)"]
        VAED -->|Mel-Spectrogram X̂| VOC["HiFi-GAN Vocoder (Frozen)"]
        VOC --> OUT["Generated Bird Audio x̂"]
    end
```

---

## Datasets (After Preparation)

To ensure each species had enough examples to generalize, species with fewer than 50 recordings were filtered out. For Xeno-canto (`XCM`, `XCL`), OGG files were converted to WAV, trimmed to annotated vocalization timestamps, merged per species, and split into 10-second chunks (matching AudioLDM's input length). `XCL` was additionally filtered to quality rating `B` or better and restricted to `call`/`song` recordings, which is why `XCL_mod` has fewer total clips than `XCM_mod` despite starting larger.

| Dataset          | Species | Recordings | Images | Description                                                |
| :--------------- | :-----: | :--------: | :----: | :--------------------------------------------------------- |
| `iNat_s`         |  1.2k   |    152k    |   -    | iNaturalist Sounds (filtered for ≥50 clips/species)        |
| `XCM_mod`        |   355   |    430k    |   -    | Xeno-canto Medium (trimmed & split into 10s WAVs)          |
| `XCL_mod`        |   561   |    350k    |   -    | Xeno-canto Large (quality ≥ B, calls/songs only, 10s WAVs) |
| `iNat_i-XCL_mod` |   545   |    157k    |  157k  | iNaturalist Images paired with `XCL_mod` via common name   |

---

## Results

### Quantitative Audio Generation Metrics

Evaluated using `audioldm_eval` against ground-truth validation audio:

- **FAD VGGish (↓):** Fréchet Audio Distance using VGGish embeddings — measures perceptual similarity to real audio (lower is better).
- **FD PANNs (↓):** Fréchet Distance using PANNs embeddings — measures distribution-level similarity (lower is better).
- **IS (↑):** Inception Score using PANNs features — measures sample quality and diversity (higher is better).

| Model                   | FAD VGGish ↓ | FD PANNs ↓ |   IS ↑   | Notes                                                       |
| :---------------------- | :----------: | :--------: | :------: | :---------------------------------------------------------- |
| `audioldm-s` (baseline) |     3.06     |     -      |   2.39   | Pretrained on AudioCaps (no bird fine-tuning)               |
| `iNat_s v1.0`           |     8.66     |    38.5    | **3.16** | Best `iNat_s` metrics, but generated audio was mostly noise |
| `iNat_s v1.1`           |    13.66     |    72.6    |   2.08   | Reduced DDIM steps (50) & guidance scale (2.0)              |
| `iNat_s v1.2`           |    11.54     |   59.84    |   2.19   | Val/test splits sampled from train distribution             |
| `iNat_s v1.3`           |     9.85     |   47.92    |   2.37   | Trained for 20k steps                                       |
| `XCM_mod v1.0`          |     3.05     |   24.28    |   2.27   | Clearer bird calls/songs; beat baseline FAD                 |
| `XCL_mod v1.1`          |     2.45     |   28.88    |   2.66   | Higher audio quality from `XCL` filtering                   |
| `iNat_i-XCL_mod v2.1`   |     2.51     | **19.24**  |   2.66   | Uses frozen CLIP embeddings instead of RoBERTa              |
| `iNat_i-XCL_mod v3.1`   |   **2.3**    |   28.88    |   2.72   | **Best overall:** uses XCL-finetuned AudioCLIP embeddings   |

### Downstream Classification (Perch Top-5 Accuracy)

To test whether generated audio preserves species-specific acoustic features, we evaluated generated samples using **Perch** (a bird species classifier pretrained on Xeno-canto), checking if the true species appeared in the top-5 predictions:

| Audio Data                          | Top-5 Accuracy (%) ↑ |
| :---------------------------------- | :------------------: |
| `XCM_mod` (validation ground truth) |          80          |
| `XCM_mod v1.0` (generated)          |         1.52         |
| `XCL_mod` (validation ground truth) |          88          |
| `XCL_mod v1.1` (generated)          |         0.84         |

### Key Takeaways

- **Data quality matters:** Models trained on noisy `iNat_s` recordings produced mostly noise or generic bird sounds (its high IS of 3.16 is an artifact of AudioCaps-based PANNs statistics). Switching to quality-filtered `XCM_mod` and `XCL_mod` substantially reduced background noise and improved FAD/FD scores.
- **AudioCLIP conditioning:** Aligning image, text, and audio embeddings with AudioCLIP (`iNat_i-XCL_mod v3.1`) achieved the best FAD VGGish score (**2.3**) and enabled image-conditioned bird audio generation.
- **Why Perch accuracy is low:** While generated spectrograms and listening tests show recognizable bird calls, severe class imbalance (50 to ~6k clips per species), subtle generation artifacts, and occasional silent stretches caused by 10-second chunking significantly hurt downstream classifier accuracy.

---

## Repository Structure

- [`AudioLDM-training-finetuning/`](AudioLDM-training-finetuning/) — Core training, inference, and evaluation codebase:
  - `audioldm_train/train/` — Latent diffusion and autoencoder training scripts
  - `audioldm_train/infer.py` & `audioldm_train/infer_from_images.py` — Text- and image-conditioned inference
  - `audioldm_train/eval*.py` & `audioldm_train/audioldm_eval/` — Evaluation pipeline
  - `audioldm_train/modules/AudioCLIP/` — Integrated AudioCLIP model and `iNaturalist` dataloader
  - `audioldm_train/Notebooks/` — Dataset filtering, merging, and metadata generation notebooks
  - `audioldm_train/config/` — Experiment YAML configurations
  - `scripts/` — Training, inference, and evaluation shell scripts
