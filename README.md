# AyuGramDesktopBuild

Ad-hoc signed macOS builds of [AyuGram Desktop](https://github.com/AyuGram/AyuGramDesktop), with dSYMs, built on ARM64 Linux runners with [xcodebuild-linux-action-arm64](https://github.com/owngoal-dev/xcodebuild-linux-action-arm64).

After copying the app to Applications:

```sh
xattr -dr com.apple.quarantine /Applications/AyuGram.app
```
