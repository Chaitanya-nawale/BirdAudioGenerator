#!/usr/bin/zsh

### Job Parameters
#SBATCH --account=YOUR_ACCOUNT
#SBATCH --partition=c23g
#SBATCH -J tr_ldm_xcl_v1
#SBATCH --gres=gpu:1
#SBATCH --mem-per-gpu=96G
#SBATCH --cpus-per-gpu=16
#SBATCH --time=52:00:00
#SBATCH --output=logs/ldm_xcl_v1_1_%j.log

cd /path/to/BirdAudioGenerator/AudioLDM-training-finetuning

source /path/to/BirdAudioGenerator/AudioLDM-training-finetuning/.venv/bin/activate

PYTHONPATH=. python3 audioldm_train/train/latent_diffusion.py -c audioldm_train/config/2023_08_23_reproduce_audioldm/audioldm_original_xcl_v1_1.yaml --reload_from_ckpt data/checkpoints/audioldm-s-full