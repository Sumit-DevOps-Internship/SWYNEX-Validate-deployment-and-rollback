# SWYNEX Task 4 — Validate deployment and rollback

This local simulation tests whether a failed CSV deployment restores the exact file that passed validation. **All three cases passed.** The candidate failed validation as intended, and the restored file matched the original byte for byte.

## Repository guide

| Location | Purpose |
|---|---|
| [data/input](data/input/) | Supplied synthetic records, dictionary, mock JSON and [completed results](data/input/validation-template.csv) |
| [data/output](data/output/) | Earlier working copy, unused by the deployment script |
| [validation](validation/) | Existing Python validator and empty test fixture |
| [deployment](deployment/) | Bash script, candidate under `releases/` and generated CSV under `active/` |
| [evidence/deployment](evidence/deployment/) | Task 4 logs and exit codes |
| [docs](docs/) | [Plan and execution report](docs/task4-implementation-plan.md), [assumptions](docs/assumptions.md) and [decisions](docs/implementation-decisions.md) |

The supplied CSV contains 24 synthetic runs. The [rollback candidate](deployment/releases/candidate-invalid.csv) preserves all five fields and changes one value. For RUN-0001, duration changes from 41 seconds to −10. The validator rejects negative durations.

## Reproduce the recorded cases

Use Bash, Python 3 and GNU coreutils (including sha256sum and mv with -T). Run each block from the repository root in an interactive shell. Docker, credentials and third-party Python packages are unnecessary. These commands print results without updating the saved logs.

### T01 — Normal input

```bash
python3 validation/validate_data.py data/input/practice-data.csv
echo "$?"
```

### T02 — Empty input

```bash
python3 validation/validate_data.py validation/test-inputs/empty.csv
echo "$?"
```

Exit 1 is expected here. Check that the diagnostic identifies an empty file or missing header.

### T03 — Deploy the synthetic candidate and recover

**Use a disposable checkout or confirm the active CSV can be replaced.** Each run overwrites `deployment/active/practice-data.csv` with the supplied baseline before saving a temporary backup. Run one deployment at a time with write access to `deployment/`.

```bash
bash deployment/deploy_and_rollback.sh
echo "$?"
```

The script validates and hashes the active baseline, saves a copy, then replaces the active CSV with the candidate. A valid candidate stays active. On rejection, the script restores the saved copy, reruns validation and checks that the restored SHA-256 matches the baseline and differs from the candidate. Both acceptance and verified recovery can return 0. Read the log to distinguish them.

### Independently check the final state

```bash
python3 validation/validate_data.py deployment/active/practice-data.csv
sha256sum data/input/practice-data.csv deployment/active/practice-data.csv deployment/releases/candidate-invalid.csv
```

Expect 24 valid records. Compare the first two digests for equality and confirm the third differs. The checksum command alone only computes the digests.

## Recorded results and evidence

| Check | Observed result | Log | Exit code |
|---|---|---|---|
| T01 · PASS | Accepted 24 records | [T01](evidence/deployment/T01.log) | [0](evidence/deployment/T01-exitcode.txt) |
| T02 · PASS | Rejected empty input | [T02](evidence/deployment/T02.log) | [1](evidence/deployment/T02-exitcode.txt) |
| T03 · PASS | Rejected −10 at row 2 (validator exit 1), restored 24 valid records | [T03](evidence/deployment/T03.log) | [0 for script](evidence/deployment/T03-exitcode.txt) |
| Final validation | Accepted 24 records | [Active file](evidence/deployment/final-active.log) | [0](evidence/deployment/final-active-exitcode.txt) |
| SHA-256 | Original and active identical, candidate distinct | [Full digests](evidence/deployment/sha256.log) | [0](evidence/deployment/sha256-exitcode.txt) |

## Limits

This exercise replaces one local file. It covers neither production application deployment nor live traffic routing. The backup lasts only for the current run. An interruption can leave the candidate active. Earlier [container instructions](docs/containerization.md) and [validation results](validation/validation-results.csv) describe previous tasks.
