# Smart Squat

Mobile app (Flutter) for squat pose analysis using ML Kit / MediaPipe landmarks.

This repository contains a Flutter application that analyzes squats in real time using the device camera and Google's ML Kit pose detection. It maps normalized landmarks to the camera preview, draws a skeleton overlay, computes angles, and provides audio feedback.

## Quick Start

Prerequisites:

- Flutter SDK (stable) installed
- Android SDK (or Xcode for iOS) and a device/emulator

Install dependencies:

```bash
flutter pub get
```

Run on a connected device:

```bash
flutter run
```

## Important files

- Mapper utility: [lib/utils/coordinate_mapper.dart](lib/utils/coordinate_mapper.dart)
- Live UI + overlay painter: [lib/screens/learning_mode/live_analysis_screen.dart](lib/screens/learning_mode/live_analysis_screen.dart)
- Camera service: [lib/services/camera_service.dart](lib/services/camera_service.dart)
- Pose detection service: [lib/services/pose_detection_service.dart](lib/services/pose_detection_service.dart)

## Notes

- Large ML model files or task files in `assets/` may exceed GitHub's file size limits. Use Git LFS for large assets:

```bash
git lfs install
git lfs track "assets/**"
```

- Camera preview mapping uses `BoxFit.cover` scaling. If landmarks appear misaligned, test with the `Debug` toggle in the top-left of the live session to show numeric landmark values.

## Preparing to push

Create a repository on GitHub and run:

```bash
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin git@github.com:YOUR_USERNAME/REPO_NAME.git
git push -u origin main
```

Or with GitHub CLI:

```bash
gh repo create REPO_NAME --public --source=. --remote=origin --push
```

If you want, tell me your GitHub username and desired repo name and I will generate the exact push commands for you.

## License

Include license info here if needed.
