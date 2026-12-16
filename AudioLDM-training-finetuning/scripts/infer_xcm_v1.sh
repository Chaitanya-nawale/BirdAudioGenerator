#!/usr/bin/zsh

### Job Parameters
#SBATCH --account=YOUR_ACCOUNT
#SBATCH --partition=c23g
#SBATCH --ntasks=1
#SBATCH -J tr_inat_s
#SBATCH --gres=gpu:1
#SBATCH --time=05:00:00
#SBATCH --output=/path/to/BirdAudioGenerator/AudioLDM-training-finetuning/logs/infer_xcm_v1%j.log
#SBATCH --mem=120G

cd /path/to/BirdAudioGenerator/AudioLDM-training-finetuning

source /path/to/venvs/xcm/bin/activate

python3 audioldm_train/infer.py --config_yaml audioldm_train/config/2023_08_23_reproduce_audioldm/audioldm_original_xcm_v1.yaml --reload_from_ckpt /path/to/BirdAudioGenerator/AudioLDM-training-finetuning/log/latent_diffusion/2023_08_23_reproduce_audioldm/audioldm_original_xcm_v1/checkpoints/checkpoint-fad-133.00-global_step=69999.ckpt --list_inference tests/captionlist/inference_xcm_v1.lst
