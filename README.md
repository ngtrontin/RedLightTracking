# Red Light Violation Detection (MATLAB)

A proof of concept that detects motorbikes running a red light in traffic video, then looks up the owner and logs the violation to a spreadsheet.

## What it does

1. Detects five classes with **Tiny YOLOv4**: `Car`, `Moto`, `Plate`, `Red`, `Green`.
2. Applies a rule: while a red light is detected, a motorbike whose bounding box is entirely outside a defined zone is flagged.
3. Matches a license plate against a vehicle database (`info.xlsx`).
4. Appends the owner details and timestamp to `vipham.xlsx`.

> **Current scope:** there is no license plate recognition (OCR) yet. The plate number used for the database lookup is hard-coded to demonstrate the end-to-end flow.

## Pipeline

```mermaid
flowchart LR
    A[Video] --> B[Ground Truth Labeler]
    B --> C[Tiny YOLOv4<br/>transfer learning]
    C --> D[Per-frame detection]
    D --> E{Red light and<br/>zone rule}
    E -->|violation| F[Database lookup]
    F --> G[vipham.xlsx]
```

## Training setup

| Setting | Value |
|---|---|
| Base model | `tiny-yolov4-coco` |
| Input size | 416 × 416 × 3 |
| Anchor boxes | 6, estimated from the training data |
| Optimizer | Adam, learning rate 0.001 |
| Batch size / epochs | 4 / 80 |
| Split | 80% train, 20% validation |
| Augmentation | HSV jitter, horizontal flip, scaling |

The model was trained on a small set of hand-labeled video frames, so it is suited to the demo scene only. No mAP or precision/recall evaluation has been run.

## Getting started

### Requirements

- MATLAB with Computer Vision Toolbox, Image Processing Toolbox and Deep Learning Toolbox
- Computer Vision Toolbox Model for YOLO v4 Object Detection

### Run the demo

1. Create `info.xlsx` with six columns in this order: name, ID number, date of birth, phone number, place of origin, license plate. Use sample data only.
2. Run:

```matlab
detectvideovuotdendo
```

### Retrain

Label frames with the Ground Truth Labeler, export the result to `vuotdendo.mat`, update the data path in `train.m`, then run it.

## Main files

| File | Purpose |
|---|---|
| `train.m` | Train the detector |
| `augmentData.m`, `preprocessData.m` | Augmentation and resizing |
| `detectvideovuotdendo.m` | Detection, violation rule, lookup and logging |
| `videodetect.m` | Stop-line variant of the violation rule |
| `isCompletelyOutside.m` | Zone check |
| `vipham.m` | Write a violation record |
| `splitvideo.m` | Trim video clips |
| `detectModelVuotdendo.mat` | Trained detector |

## Limitations and next steps

- Add plate localization and OCR to replace the hard-coded value.
- Track vehicles across frames and flag only those that **cross** the stop line while the light is red. The current zone rule can also flag vehicles that have not reached the zone.
- Calibrate the zone per camera instead of using fixed pixel coordinates.
- Expand the labeled data and report mAP on videos not used for training.
