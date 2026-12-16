#!/usr/bin/zsh

### Job Parameters
#SBATCH --account=YOUR_ACCOUNT
#SBATCH --ntasks=1
#SBATCH -J eval_xcl_v1
#SBATCH --gres=gpu:1
#SBATCH --time=03:00:00
#SBATCH --output=/path/to/BirdAudioGenerator/AudioLDM-training-finetuning/logs/eval_xcl_v1_%j.log
#SBATCH --mem=64G

cd /path/to/BirdAudioGenerator/AudioLDM-training-finetuning/audioldm_train

source /path/to/BirdAudioGenerator/AudioLDM-training-finetuning/.venv/bin/activate

PYTHONPATH=/path/to/BirdAudioGenerator/AudioLDM-training-finetuning/audioldm_train python3 eval_xcl.py --log_path /path/to/BirdAudioGenerator/AudioLDM-training-finetuning/log/latent_diffusion/2023_08_23_reproduce_audioldm --exp_name audioldm_original_xcl_v1_1