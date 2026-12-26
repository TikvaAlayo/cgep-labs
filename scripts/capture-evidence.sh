
#!/usr/bin/env bash

set -euo pipefail

WORKSPACE=""
RUN_ID=""
VAULT=""
PROFILE="default"

# 1. Receive the inputs
while [[ $# -gt 0 ]]; do
  case "$1" in
    --workspace) WORKSPACE="$2"; shift 2 ;;
    --run-id) RUN_ID="$2"; shift 2 ;;
    --vault) VAULT="$2"; shift 2 ;;
    --profile) PROFILE="$2"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [[ -z "$WORKSPACE" || -z "$VAULT" ||
      ! "$RUN_ID" =~ ^[a-zA-Z0-9_-]+$ ]]; then
  echo "Missing or invalid inputs" >&2
  exit 2
fi

# 2. Create temporary evidence storage
umask 077
WORK=$(mktemp -d)
trap 'rm -rf -- "$WORK"' EXIT

CAPTURED_AT=$(date -u +%Y-%m-%dT%H:%M:%SZ)
BUNDLE_DIR="$WORK/bundle-$RUN_ID"
mkdir -p "$BUNDLE_DIR"

# 3. Collect Terraform and Git evidence
(cd "$WORKSPACE" && terraform show -json tfplan) \
  > "$BUNDLE_DIR/plan.json"

(cd "$WORKSPACE" && terraform state pull) \
  > "$BUNDLE_DIR/state.json"

(cd "$WORKSPACE" && git log -1 --pretty=full) \
  > "$BUNDLE_DIR/commit.txt"

terraform version > "$BUNDLE_DIR/version.txt"

# 4. Generate evidence fingerprints
{
  printf '['
  SEPARATOR=""

  for FILE in "$BUNDLE_DIR"/*; do
    [[ "$(basename "$FILE")" == "manifest.json" ]] && continue
    HASH=$(sha256sum "$FILE" | awk '{print $1}')
    SIZE=$(wc -c < "$FILE" | tr -d ' ')

    printf '%s\n' "$SEPARATOR"
    printf '{"filename":"%s","sha256":"%s","size":%s,"captured_at_utc":"%s"}' \
      "$(basename "$FILE")" "$HASH" "$SIZE" "$CAPTURED_AT"

    SEPARATOR=","
  done

  printf '\n]\n'
} > "$BUNDLE_DIR/manifest.json"

# 5. Compress the evidence
ARCHIVE="$WORK/bundle-$RUN_ID.tar.gz"

tar -czf "$ARCHIVE" -C "$WORK" "bundle-$RUN_ID"

# Convert the local path for Windows AWS CLI
UPLOAD_FILE="$ARCHIVE"

if command -v cygpath >/dev/null 2>&1; then
  UPLOAD_FILE=$(cygpath -m "$ARCHIVE")
fi

# 6. Upload to the protected Evidence Vault
KEY="runs/$RUN_ID/bundle.tar.gz"

VERSION_ID=$(MSYS2_ARG_CONV_EXCL='*' aws s3api put-object \
  --bucket "$VAULT" \
  --key "$KEY" \
  --body "$UPLOAD_FILE" \
  --checksum-algorithm SHA256 \
  --profile "$PROFILE" \
  --query VersionId \
  --output text \
  --no-cli-pager | tr -d '\r')

if [[ -z "$VERSION_ID" || "$VERSION_ID" == "None" ]]; then
  echo "Upload did not return a version ID" >&2
  exit 1
fi

# 7. Generate the upload receipt
printf '{"run_id":"%s","vault":"%s","key":"%s","version_id":"%s","captured_at_utc":"%s"}\n' \
  "$RUN_ID" "$VAULT" "$KEY" "$VERSION_ID" "$CAPTURED_AT"
