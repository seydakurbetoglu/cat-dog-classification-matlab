[🇹🇷 Türkçe için tıklayın](README.tr.md)

# Cat vs Dog Classification in MATLAB: AlexNet, SqueezeNet and ANN

Course project for Deep Learning (Bitlis Eren University, spring 2025). It compares **transfer learning** with AlexNet and SqueezeNet against a plain fully connected network (`patternnet`) on the PetImages cats-and-dogs dataset, and includes a small MATLAB GUI that classifies a chosen image with the AlexNet model.

MATLAB R2023b, Deep Learning Toolbox and Image Processing Toolbox. All training ran on a single CPU (no GPU).

## Data

[PetImages](https://www.microsoft.com/en-us/download/details.aspx?id=54765) (Microsoft cats and dogs, two classes: `Cat` and `Dog`). The dataset is **not included**; download it and put the `PetImages` folder next to the scripts.

Preprocessing:
- unreadable images were detected with `imread` and removed
- labels come from the folder names
- classes were balanced by taking the same number of images from each class
- random 80 / 20 split (`splitEachLabel`, no fixed seed)
- grayscale images converted to RGB and resized (227×227 for AlexNet, 64×64 for the ANN)

## Models

| Model | Approach |
|---|---|
| AlexNet | ImageNet-pretrained, last layers replaced for 2 classes (transfer learning) |
| SqueezeNet | ImageNet-pretrained, last layers replaced for 2 classes (transfer learning) |
| ANN | 64×64×3 images flattened to 12,288 inputs, `patternnet([100 50])`, scaled conjugate gradient, cross-entropy |

According to MATLAB's training-progress windows, AlexNet and SqueezeNet were trained for 5 epochs (156 iterations per epoch, 780 in total) with a constant learning rate of 0.0001.

## Results

| Model | Reported accuracy | Where the number comes from |
|---|---|---|
| AlexNet | **96.68%** | "Validation accuracy" in MATLAB's training-progress window (about 108 min on one CPU) |
| SqueezeNet | **87.23%** | same (about 175 min on one CPU) |
| ANN | 50.00% (**invalid**, see below) | evaluation bug |

![AlexNet training progress](images/alexnet_training_progress.png)
![SqueezeNet training progress](images/squeezenet_training_progress.png)

### The ANN result of 50% is a bug, not a measurement

In the original evaluation line, `predicted` is a 1×N row vector and the test labels are an N×1 column vector, so `predicted == YTestNum` compared every prediction with every label (an N×N matrix). With balanced classes, each entry of the summed result is exactly N/2, so the "accuracy" is always exactly 50%, whatever the network predicts. The saved `model_dogruluklari.csv` shows it: 4,998 identical values of 50, one per test image. `train_ann.m` in this repository uses the corrected line, so the true accuracy of the ANN was **not re-measured** for the numbers above.

### Limitations

- The training scripts for AlexNet and SqueezeNet are **not included** (only the ANN script, `train_ann.m`, was kept), so the 96.68% and 87.23% cannot be reproduced from this repository. They come from the training-progress windows, which show validation accuracy on the held-out 20% split. A separate test set was not used.
- Only accuracy was evaluated. No confusion matrix, precision, recall or F1 was computed.
- One run per model, with a random split that was not seeded.
- The GUI uses AlexNet only.

## Files

```
train_ann.m     trains and evaluates the ANN (originally train_all_models.m, which only contains the ANN)
model_gui.m     MATLAB GUI (uifigure) for classifying an image with AlexNet
tahminEt.m      prediction callback used by the GUI
images/         training-progress screenshots
```

## Models are not included

The trained networks (AlexNet about 212 MB, SqueezeNet about 3.5 MB, ANN about 19 MB) are not part of the repository. The GUI needs `alexnet_kedi_kopek_modeli.mat` (variable `trainedNet`) in the same folder.

## Getting started

1. Put the `PetImages` folder next to the scripts.
2. To train the ANN, run `train_ann` in MATLAB. If `ann_kedi_kopek_modeli.mat` already exists, training is skipped.
3. To open the GUI, run `model_gui` (requires the AlexNet model file).

## AI usage

AI assistants were used to help write this documentation.
