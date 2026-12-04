# BoxWise — Play Store Release Checklist

- [x] `applicationId`: `com.bhrikuty.boxwise`
- [x] `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`, Java 17
- [x] Release signing via `key.properties` + `boxwise-upload.jks` (gitignored)
- [x] R8 code shrinking + `isShrinkResources = true` + `mapping.txt`
- [x] Minimal permissions (`CAMERA` only; Photo Picker used instead of `READ_MEDIA_IMAGES`)
- [x] Room SQLite persistence + ML Kit on-device Image Labeling + offline fuzzy search + pinch-to-zoom + Move-Day mode + Pre-Move Checklist
- [x] Adaptive launcher icon (`ic_launcher`, `ic_launcher_round`, `monochrome`) + `512×512` Play icon
- [x] Unit tests (`BoxWiseUnitTests.kt`)
- [x] CI workflow (`.github/workflows/ci.yml`) + Play Release workflow (`.github/workflows/release-android.yml`)
- [ ] Create/connect GitHub repo (e.g. `sanamsitoula/boxwise`) and push `main` + add the 5 GitHub Secrets
- [ ] Enable GitHub Pages for `docs/` so `docs/privacy.html` is live HTTPS
- [ ] Create `com.bhrikuty.boxwise` in Play Console, declare ML Kit diagnostics telemetry in Data Safety, upload first `app-release.aab` manually once, and grant `dokodocs-play-release@bhrikuty.iam.gserviceaccount.com` access
