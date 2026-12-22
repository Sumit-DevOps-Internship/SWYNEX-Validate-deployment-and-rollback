#!/usr/bin/env bash
set -Eeuo pipefail

# Local simulation only. Docker is not required.
# candidate-invalid.csv is synthetic and exists solely for rollback testing.
deployment=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(dirname -- "$deployment")
validator="$root/validation/validate_data.py"
baseline="$root/data/input/practice-data.csv"
candidate="$deployment/releases/candidate-invalid.csv"
active="$deployment/active/practice-data.csv"

fail() {
    echo "$*" >&2
    exit 1
}

python3 --version >/dev/null || fail "Python 3 is required."
command -v sha256sum >/dev/null || fail "sha256sum is required."
for file in "$validator" "$baseline" "$candidate"; do
    [[ -f "$file" && -r "$file" ]] || fail "Missing or unreadable file: $file"
done

[[ ! -L "$deployment/active" ]] || fail "Refusing a linked active directory."
mkdir -p -- "$deployment/active"
temp=$(mktemp -d "$deployment/.deploy.XXXXXXXX")
trap 'rm -f -- "$temp/staged" "$temp/previous"; rmdir -- "$temp"' EXIT

# Stage each copy before replacing the active file.
activate() {
    cp -- "$1" "$temp/staged" && mv -fT -- "$temp/staged" "$active"
}

checksum() {
    sha256sum < "$active" | cut -d ' ' -f 1
}

validate_active() {
    local status=0
    python3 "$validator" "$active" || status=$?
    echo "Validator exit code: $status"
    return "$status"
}

echo "Establishing the baseline"
activate "$baseline" || fail "Baseline activation failed."
validate_active || fail "Baseline validation failed. Deployment stopped."
baseline_hash=$(checksum) || fail "Cannot checksum the baseline."
echo "Baseline SHA-256: $baseline_hash"
cp -- "$active" "$temp/previous" || fail "Cannot save the known-good file."

echo "Activating the candidate"
activate "$candidate" || fail "Candidate activation failed."
if candidate_hash=$(checksum); then
    echo "Candidate SHA-256: $candidate_hash"
    if validate_active; then
        echo "Deployment successful. Candidate remains active."
        exit 0
    fi
    echo "Candidate validation failed." >&2
else
    echo "Cannot checksum the candidate." >&2
fi

echo "Restoring the previous known-good file"
activate "$temp/previous" || fail "Rollback failed: cannot restore the file."
validate_active || fail "Rollback failed: restored file failed validation."
restored_hash=$(checksum) || fail "Rollback failed: cannot checksum restored file."
echo "Restored SHA-256: $restored_hash"
[[ "$restored_hash" == "$baseline_hash" ]] || fail "Rollback failed: checksum mismatch."
[[ -n "$candidate_hash" && "$candidate_hash" != "$baseline_hash" ]] ||
    fail "Rollback verification failed: no distinct candidate checksum."
echo "Rollback successful. Restored file passed validation and matches the baseline."
