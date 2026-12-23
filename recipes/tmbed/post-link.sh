#!/bin/bash

cat <<EOM >> "${PREFIX}/.messages.txt"

TMbed requires the ProtT5-XL-U50 encoder model, which is not
included in this package. To download it, run:

    tmbed download --model-dir /path/to/models

Then pass the same directory to "tmbed embed" and "tmbed predict" with
--model-dir. Without this option, the model is saved in the conda environment.
If the HF_HOME environment variable is set, --model-dir is ignored and the
Hugging Face cache is used instead.

TMbed runs on GPU if PyTorch supports it. To make sure that a GPU build of
PyTorch is installed, run:

    conda install tmbed pytorch-gpu

EOM
