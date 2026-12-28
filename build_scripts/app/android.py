import os
import shutil
from pathlib import Path

from app.builder import Builder
from app.command_line import flutter_command, run_command


class AndroidBuilder(Builder):
    def build_app(self):
        apk_only = os.environ.get("ONEXRAY_APK_ONLY") == "true"
        run_command(
            [
                flutter_command(),
                "build",
                "apk" if apk_only else "appbundle",
                "--target-platform",
                "android-arm64,android-x64",
            ],
            cwd=self.root_dir,
        )
        if apk_only:
            shutil.copy2(
                Path(self.root_dir) / "build/app/outputs/flutter-apk/app-release.apk",
                Path(self.output_dir) / "OneXray-android-universal.apk",
            )
            return
        run_command(
            ["fastlane", "deploy", "--verbose"],
            cwd=self.project_dir,
            env={"ONEXRAY_BUILD_NUMBER": str(self.build_number)},
        )
        shutil.copy2(
            Path(self.root_dir) / "build/app/outputs/bundle/release/app-release.aab",
            self.output_dir,
        )
