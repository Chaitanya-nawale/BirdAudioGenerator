#!/usr/bin/zsh

### Job Parameters
#SBATCH --account=YOUR_ACCOUNT
#SBATCH -J tr_ldm_xcm_v1
#SBATCH --gres=gpu:2
#SBATCH --mem-per-gpu=96G
#SBATCH --cpus-per-gpu=16
#SBATCH --time=52:00:00
#SBATCH --output=logs/ldm_xcm_v1_1_%j.log

cd /path/to/BirdAudioGenerator/AudioLDM-training-finetuning

source /path/to/venvs/xcm/bin/activate

python3 audioldm_train/train/latent_diffusion.py -c audioldm_train/config/2023_08_23_reproduce_audioldm/audioldm_original_xcm_v1_1.yaml --reload_from_ckpt data/checkpoints/audioldm-s-full