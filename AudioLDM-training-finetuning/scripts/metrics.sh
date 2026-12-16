#!/usr/bin/zsh

### Job Parameters
#SBATCH --account=YOUR_ACCOUNT
#SBATCH --ntasks=1
#SBATCH -J eval_inat_vae_v1-3
#SBATCH --gres=gpu:1
#SBATCH --time=03:00:00
#SBATCH --output=/path/to/BirdAudioGenerator/AudioLDM-training-finetuning/logs/metrics-%J.log
#SBATCH --mem=64G


cd /path/to/BirdAudioGenerator/AudioLDM-training-finetuning

source /path/to/venvs/xcm/bin/activate

python3 /path/to/BirdAudioGenerator/AudioLDM-training-finetuning/audioldm_train/audioldm_eval/eval_v2.py
