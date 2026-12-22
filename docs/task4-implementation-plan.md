# Task 4 implementation plan and execution report

Sections A–G preserve the approved design. Section H records the implementation and observed results.

## A. Objective

Demonstrate that a local deployment can recover from an invalid synthetic CSV. Recovery requires both successful validation and proof that the active file has returned to its previous contents.

## B. Approved architecture

One Bash script will copy files into a local active deployment directory and run the existing Python validator, `validation/validate_data.py`, against the active CSV. It will keep a separate copy of the previous known-good file outside the active directory. One clearly labeled synthetic candidate with a negative duration will trigger the failure scenario. SHA-256 checksums will identify the active file before deployment, during the failed attempt and after restoration.

## C. Deployment workflow

1. Copy `data/input/practice-data.csv` into the active directory as the baseline. Leave the supplied file unchanged.
2. Validate the active baseline. Stop if it fails. Otherwise, save a separate known-good copy and record the active baseline's SHA-256 checksum.
3. Replace the active file with the candidate and record its SHA-256 checksum.
4. Run the existing validator against the same active path and capture its output and exit code.
5. If validation succeeds, keep the candidate active and finish without rollback.
6. If validation fails, restore the saved known-good file to the active path.
7. Run the validator again against the restored active file and capture its output and exit code.
8. Calculate the restored file's SHA-256 checksum. Confirm recovery only if validation succeeds and the checksum matches the baseline. For the synthetic failure demonstration, also verify that the failed candidate's checksum differed from the baseline.

## D. Validation cases

| Test | Input | Expected result |
|---|---|---|
| T01 | Supplied `data/input/practice-data.csv` | PASS |
| T02 | Empty CSV at `validation/test-inputs/empty.csv` | FAIL |
| T03 | Clearly labeled synthetic candidate CSV with a negative duration | FAIL |

T02 and T03 expect rejection for the stated reason. T03 will also exercise rollback after candidate activation.

## E. Assumptions

- Bash, Python 3 and a SHA-256 checksum utility are available locally.
- The script can read the supplied data and write the active file and saved copy.
- Only one deployment runs at a time. The validator returns exit code 0 for valid input and 1 for rejected input.

## F. Limitations

This local file-based simulation covers replacement and restoration of one CSV. It does not deploy a production application or route live traffic.

## G. Evidence plan

The original plan called for the following evidence.

- Validator output and exit codes for T01, T02 and T03, with expected and observed results and a verdict for each case.
- A deployment and rollback log showing baseline validation, candidate activation, the rejection reason, restoration and validation of the restored active file.
- A comparison of SHA-256 checksums computed from the same active path before replacement, after candidate activation and after restoration.

## H. Implementation and recorded run

The [Bash script](../deployment/deploy_and_rollback.sh) reuses the Task 1 validator so the same header, field and duration rules apply at every stage. The separate synthetic candidate isolates a single invalid duration without changing the supplied practice data. T01 accepted 24 records (exit 0). T02 rejected the empty file (exit 1). Both matched the [expected results](../data/input/validation-template.csv).

### T03 execution

1. The script staged a copy of the supplied CSV, moved it to the active path, validated 24 records and recorded the baseline digest. It saved this validated file in a temporary directory outside the active directory.
2. The script replaced the active file with the candidate before checking it. The validator rejected −10 seconds on row 2 (exit 1). A successful validation would have kept the candidate active.
3. The nonzero result triggered automatic replacement from the saved copy. The restored file passed validation (exit 0). Its digest matched the baseline and differed from the candidate. The [script exited 0](../evidence/deployment/T03-exitcode.txt) after [verified recovery](../evidence/deployment/T03.log).

### Independent verification

A different valid CSV could also pass validation. SHA-256 checks whether the actual bytes returned to the baseline. The [independent validation](../evidence/deployment/final-active.log) accepted 24 records. The [independent digests](../evidence/deployment/sha256.log) agreed with the three stages in the script log.

| Files | Recorded SHA-256 |
|---|---|
| Original and restored active CSV | `355074ed67dbac320ee1608834d1d57f21ea0744fcce98f3858bbaa3af6535b5` |
| Synthetic candidate | `b6334b2dda95541d6b641049b2128e67221e7bf995de8be29e15840699b99a68` |

### Recovery boundaries

Any nonzero candidate validator result triggers recovery. Check the diagnostic to confirm the intended failure. Restoration or verification failure returns a nonzero status. The exit trap normally removes the temporary backup even on failure. Each invocation resets the active file before backing it up, so earlier runs cannot be recovered through this script.
