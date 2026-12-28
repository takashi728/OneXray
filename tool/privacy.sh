#!/usr/bin/env bash
# Run from the repository root in a full clone of the fork.
set -euo pipefail

case ${1:---check} in
  --apply)
    git diff --quiet || { echo "Unstaged changes present." >&2; exit 1; }
    # Reapply only hunks whose complete original file patch still fits.
    for patch in b8794daa1b105847f08b24df40f066e96afd3729 \
      f7c643a216cbc753771ae48491cc145c51c9d562 \
      39bcae82af7b77799c4ed298eccd8a03e0c6ce8d \
      b94b95879945fdf0bb7c71be90a8a3a244579577; do
      git cat-file -e "$patch^{commit}"
      while IFS= read -r file; do
        if git diff "$patch^" "$patch" -- "$file" | git apply --index --check 2>/dev/null; then
          git diff "$patch^" "$patch" -- "$file" | git apply --index
        fi
      done < <(git diff --name-only "$patch^" "$patch")
    done
    ;;
  --check) ;;
  *) echo "Usage: $0 [--apply|--check]" >&2; exit 2 ;;
esac

git grep --cached -Fq 'android:allowBackup="false"' -- android/app/src/main/AndroidManifest.xml
for setting in subscriptionEnabled geoDataEnable; do
  git grep --cached -Fq "var $setting = false;" -- lib/service/advanced/xray/data_update/state.dart
done

reject() {
  local pattern=$1
  shift
  if git grep --cached -inE "$pattern" -- "$@"; then
    echo "Privacy or RAW policy violation. Review the matches above." >&2
    exit 1
  else
    [[ $? == 1 ]] || exit 1
  fi
}
reject 'ip-check-perf|suggestRegion.*HttpClient|maxRawConfigs|prototypeRawJsonLimit|RawEditorException\(.limit.|allRawRowsWithData.*length *>=|\.startAutomatic\(|\.shouldRunAutomaticCheck\(' lib
reject 'firebase[-_.:]?(analytics|crashlytics)|sentry[-_.:]|appcenter[-_.:]|posthog|mixpanel|amplitude[-_.:]|appsflyer|com.google.android.gms.permission.AD_ID|facebook[-_.:]sdk|umeng|bugsnag|adjust_sdk|flurry|segment_analytics' lib android linux pubspec.yaml pubspec.lock
