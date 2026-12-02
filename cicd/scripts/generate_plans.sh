#!/usr/bin/env bash

set -euo pipefail

echo "========================================"
echo "GENERATE DATABASE PLANS"
echo "========================================"

CONFIG_FILE="cicd/db/database-config.json"

# ----------------------------------------------------------
# Validate required inputs
# ----------------------------------------------------------

if [ ! -f "${CONFIG_FILE}" ]; then
  echo "ERROR - Database configuration file not found"
  exit 1
fi

if ! jq -e \
  'type == "object" and length > 0' \
  "${CONFIG_FILE}" \
  >/dev/null
then
  echo "ERROR - Database configuration is invalid"
  exit 1
fi

for required_variable in \
  ENVIRONMENT \
  RELEASE_BUCKET \
  PGHOST \
  PGPORT \
  PGUSER \
  PGPASSWORD
do
  if [ -z "${!required_variable:-}" ]; then
    echo "ERROR - ${required_variable} is required"
    exit 1
  fi
done

ENVIRONMENT="$(
  printf '%s' "${ENVIRONMENT}" |
  xargs |
  tr '[:lower:]' '[:upper:]'
)"

RELEASE_BUCKET="$(
  printf '%s' "${RELEASE_BUCKET}" |
  xargs
)"

export ENVIRONMENT
export RELEASE_BUCKET

case "${ENVIRONMENT}" in
  T1|T2)
    ;;
  *)
    echo "ERROR - ENVIRONMENT must be T1 or T2"
    exit 1
    ;;
esac

# ----------------------------------------------------------
# Validate release files
# ----------------------------------------------------------

echo "========================================"
echo "VALIDATE RELEASE FILES"
echo "========================================"

for required_file in \
  output/release-prefix.txt \
  output/manifest.json \
  output/deployspec.yml \
  output/deployspec.yml.sha256 \
  output/deploy.sh \
  output/deploy.sh.sha256 \
  output/desired/desired-schema.zip \
  output/desired/desired-schema.zip.sha256
do
  if [ ! -s "${required_file}" ]; then
    echo "ERROR - Required release file missing or empty"
    echo "${required_file}"
    exit 1
  fi
done

# ----------------------------------------------------------
# Verify packaged deployment files
# ----------------------------------------------------------

echo "========================================"
echo "VERIFY DEPLOYMENT FILE CHECKSUMS"
echo "========================================"

(
  cd output

  sha256sum --check deployspec.yml.sha256
  sha256sum --check deploy.sh.sha256
  cd desired
  sha256sum --check desired-schema.zip.sha256
)

RELEASE_PREFIX="$(
  xargs < output/release-prefix.txt
)"

if [ -z "${RELEASE_PREFIX}" ]; then
  echo "ERROR - Release prefix is empty"
  exit 1
fi

S3_RELEASE_URI="s3://${RELEASE_BUCKET}/${RELEASE_PREFIX}"

echo "Environment=${ENVIRONMENT}"
echo "Release prefix=${RELEASE_PREFIX}"
echo "Release location=${S3_RELEASE_URI}"

# ----------------------------------------------------------
# Temporary workspace
# ----------------------------------------------------------

TEMP_ROOT="$(
  mktemp -d
)"

cleanup()
{
  rm -rf "${TEMP_ROOT}"
}

trap cleanup EXIT

DATABASE_COUNT=0
SCHEMA_TOTAL=0

# ----------------------------------------------------------
# Helper: Prepare ordered desired SQL
#
# Repository:
#   tables/
#   indexes/
#   functions/
#   views/
#
# Temporary desired directory:
#   000000_schema.sql
#   010000_0001.sql
#   010000_0002.sql
#   020000_0001.sql
#   030000_0001.sql
#   040000_0001.sql
#
# Files are flattened to establish execution order.
# ----------------------------------------------------------

prepare_desired_state()
{
  local SOURCE_DIR="$1"
  local TARGET_DIR="$2"
  local SCHEMA_NAME="$3"

  local CATEGORY
  local CATEGORY_NUMBER
  local FILE
  local COUNTER
  local TARGET_FILE
  local SQL_COUNT=0

  rm -rf "${TARGET_DIR}"
  mkdir -p "${TARGET_DIR}"

  # Temporary schema bootstrap.
  # This is only for reconstructing desired state.
  # The live database schema must already exist.

  printf 'CREATE SCHEMA "%s";\n' \
    "${SCHEMA_NAME}" \
    > "${TARGET_DIR}/000000_schema.sql"

  for CATEGORY in \
    tables \
    indexes \
    functions \
    views
  do

    case "${CATEGORY}" in
      tables)
        CATEGORY_NUMBER="010000"
        ;;
      indexes)
        CATEGORY_NUMBER="020000"
        ;;
      functions)
        CATEGORY_NUMBER="030000"
        ;;
      views)
        CATEGORY_NUMBER="040000"
        ;;
    esac

    if [ ! -d "${SOURCE_DIR}/${CATEGORY}" ]; then
      continue
    fi

    COUNTER=0

    while IFS= read -r FILE
    do
      COUNTER=$((COUNTER + 1))
      SQL_COUNT=$((SQL_COUNT + 1))

      TARGET_FILE="$(
        printf '%s/%s_%04d.sql' \
          "${TARGET_DIR}" \
          "${CATEGORY_NUMBER}" \
          "${COUNTER}"
      )"

      cp \
        "${FILE}" \
        "${TARGET_FILE}"

      echo "Ordered SQL:"
      echo "${FILE}"
      echo "  -> ${TARGET_FILE}"

    done < <(
      find "${SOURCE_DIR}/${CATEGORY}" \
        -type f \
        -name "*.sql" \
        -print |
      LC_ALL=C sort
    )

  done

  if [ "${SQL_COUNT}" -eq 0 ]; then
    echo "ERROR - No supported SQL files found"
    echo "Source=${SOURCE_DIR}"
    exit 1
  fi

  echo "Prepared desired SQL count=${SQL_COUNT}"

  echo "Ordered desired files:"

  find "${TARGET_DIR}" \
    -maxdepth 1 \
    -type f \
    -name "*.sql" \
    -print |
  LC_ALL=C sort
}

# ----------------------------------------------------------
# Helper: Verify SQL checksum
# ----------------------------------------------------------

verify_sql_checksum()
{
  local SQL_FILE="$1"
  local HASH_FILE="$2"

  local EXPECTED_SHA
  local ACTUAL_SHA

  EXPECTED_SHA="$(
    awk '{print $1}' "${HASH_FILE}"
  )"

  ACTUAL_SHA="$(
    sha256sum "${SQL_FILE}" |
    awk '{print $1}'
  )"

  if [ "${EXPECTED_SHA}" != "${ACTUAL_SHA}" ]; then
    echo "ERROR - SQL checksum mismatch"
    echo "File=${SQL_FILE}"
    exit 1
  fi
}

# ----------------------------------------------------------
# Helper: Prevent schema deletion
# ----------------------------------------------------------

verify_no_schema_drop()
{
  local SQL_FILE="$1"

  if grep -qiE \
    'DROP[[:space:]]+SCHEMA([[:space:]]+IF[[:space:]]+EXISTS)?[[:space:]]+' \
    "${SQL_FILE}"
  then
    echo "ERROR - Migration attempts to drop a schema"
    echo "File=${SQL_FILE}"

    grep -niE \
      'DROP[[:space:]]+SCHEMA([[:space:]]+IF[[:space:]]+EXISTS)?[[:space:]]+' \
      "${SQL_FILE}" \
      || true

    exit 1
  fi
}

# ----------------------------------------------------------
# Process configured databases
# ----------------------------------------------------------

while IFS= read -r DATABASE
do

  if [ -z "${DATABASE}" ]; then
    continue
  fi

  DATABASE_COUNT=$((DATABASE_COUNT + 1))

  echo "========================================"
  echo "PROCESS DATABASE ${DATABASE}"
  echo "========================================"

  if ! [[ "${DATABASE}" =~ ^[A-Za-z_][A-Za-z0-9_\$]*$ ]]; then
    echo "ERROR - Invalid database identifier"
    exit 1
  fi

  SCHEMA_COUNT="$(
    jq -r \
      --arg database "${DATABASE}" \
      '.[$database] | length' \
      "${CONFIG_FILE}"
  )"

  if [ "${SCHEMA_COUNT}" -eq 0 ]; then
    echo "ERROR - No schemas configured for ${DATABASE}"
    exit 1
  fi

  # --------------------------------------------------------
  # Test database connection
  # --------------------------------------------------------

  psql \
    --host="${PGHOST}" \
    --port="${PGPORT}" \
    --username="${PGUSER}" \
    --dbname="${DATABASE}" \
    --set ON_ERROR_STOP=1 \
    --command="SELECT current_database(), current_user;"

  # Password-bearing DSN. Never enable shell tracing.

  DB_DSN="postgres://${PGUSER}:${PGPASSWORD}@${PGHOST}:${PGPORT}/${DATABASE}"

  # --------------------------------------------------------
  # Process configured schemas
  # --------------------------------------------------------

  while IFS= read -r SCHEMA
  do

    if [ -z "${SCHEMA}" ]; then
      echo "ERROR - Empty schema configured"
      exit 1
    fi

    if ! [[ "${SCHEMA}" =~ ^[A-Za-z_][A-Za-z0-9_\$]*$ ]]; then
      echo "ERROR - Invalid schema identifier"
      exit 1
    fi

    SCHEMA_TOTAL=$((SCHEMA_TOTAL + 1))

    echo "========================================"
    echo "PROCESS ${DATABASE}.${SCHEMA}"
    echo "========================================"

    REPOSITORY_DESIRED_DIR="Aurora-PostgreSQL-DB/${DATABASE}/${SCHEMA}"

    if [ ! -d "${REPOSITORY_DESIRED_DIR}" ]; then
      echo "ERROR - Desired schema directory missing"
      echo "${REPOSITORY_DESIRED_DIR}"
      exit 1
    fi

    # ------------------------------------------------------
    # Verify live schema exists
    # ------------------------------------------------------

    SCHEMA_EXISTS="$(
      psql \
        --host="${PGHOST}" \
        --port="${PGPORT}" \
        --username="${PGUSER}" \
        --dbname="${DATABASE}" \
        --set ON_ERROR_STOP=1 \
        --tuples-only \
        --no-align \
        --command="
          SELECT EXISTS (
            SELECT 1
            FROM pg_namespace
            WHERE nspname = '${SCHEMA}'
          );
        "
    )"

    SCHEMA_EXISTS="$(
      printf '%s' "${SCHEMA_EXISTS}" |
      xargs
    )"

    if [ "${SCHEMA_EXISTS}" != "t" ]; then
      echo "ERROR - Schema ${DATABASE}.${SCHEMA} does not exist"
      echo "Schema creation must be performed manually"
      exit 1
    fi

    # ------------------------------------------------------
    # Prepare ordered desired state
    # ------------------------------------------------------

    echo "========================================"
    echo "PREPARE ORDERED DESIRED STATE"
    echo "========================================"

    TEMP_DESIRED_DIR="${TEMP_ROOT}/desired/${DATABASE}/${SCHEMA}"

    prepare_desired_state \
      "${REPOSITORY_DESIRED_DIR}" \
      "${TEMP_DESIRED_DIR}" \
      "${SCHEMA}"

    # ------------------------------------------------------
    # Output directories
    # ------------------------------------------------------

    BASE_DIR="output/${ENVIRONMENT}"

    BASELINE_DIR="${BASE_DIR}/baseline/${DATABASE}/${SCHEMA}"
    FORWARD_DIR="${BASE_DIR}/forward/${DATABASE}/${SCHEMA}"
    ROLLBACK_DIR="${BASE_DIR}/rollback/${DATABASE}/${SCHEMA}"
    REVIEW_DIR="${BASE_DIR}/review/${DATABASE}/${SCHEMA}"

    mkdir -p \
      "${BASELINE_DIR}" \
      "${FORWARD_DIR}" \
      "${ROLLBACK_DIR}" \
      "${REVIEW_DIR}"

    # ------------------------------------------------------
    # Capture baseline
    # ------------------------------------------------------

    echo "========================================"
    echo "CAPTURE BASELINE"
    echo "========================================"

    BASELINE_FILE="${BASELINE_DIR}/schema.sql"
    BASELINE_HASH_FILE="${BASELINE_FILE}.sha256"

    SCHEMA_PATTERN="\"${SCHEMA}\""

    pg_dump \
      --host="${PGHOST}" \
      --port="${PGPORT}" \
      --username="${PGUSER}" \
      --dbname="${DATABASE}" \
      --schema="${SCHEMA_PATTERN}" \
      --schema-only \
      --no-owner \
      --no-privileges \
      --file="${BASELINE_FILE}"

    if [ ! -s "${BASELINE_FILE}" ]; then
      echo "ERROR - Baseline dump is empty"
      exit 1
    fi

    (
      cd "${BASELINE_DIR}"

      sha256sum schema.sql > schema.sql.sha256
      sha256sum --check schema.sql.sha256
    )

    BASELINE_SHA="$(
      awk '{print $1}' "${BASELINE_HASH_FILE}"
    )"

    # ------------------------------------------------------
    # Generate forward migration
    # ------------------------------------------------------

    echo "========================================"
    echo "GENERATE FORWARD MIGRATION"
    echo "========================================"

    FORWARD_FILE="${FORWARD_DIR}/migration.sql"
    FORWARD_HASH_FILE="${FORWARD_FILE}.sha256"

    pg-schema-diff plan \
      --from-dsn="${DB_DSN}" \
      --to-dir="${TEMP_DESIRED_DIR}" \
      --include-schema="${SCHEMA}" \
      > "${FORWARD_FILE}"

    if [ ! -f "${FORWARD_FILE}" ]; then
      echo "ERROR - Forward migration not created"
      exit 1
    fi

    verify_no_schema_drop "${FORWARD_FILE}"

    # Prevent one schema plan from changing another
    # configured schema.

    while IFS= read -r OTHER_SCHEMA
    do

      if [ "${OTHER_SCHEMA}" = "${SCHEMA}" ]; then
        continue
      fi

      if grep -qF \
        "\"${OTHER_SCHEMA}\"" \
        "${FORWARD_FILE}"
      then
        echo "ERROR - Forward migration references another schema"
        echo "Current=${SCHEMA}"
        echo "Other=${OTHER_SCHEMA}"
        exit 1
      fi

    done < <(
      jq -r \
        --arg database "${DATABASE}" \
        '.[$database][]' \
        "${CONFIG_FILE}"
    )

    (
      cd "${FORWARD_DIR}"

      sha256sum migration.sql > migration.sql.sha256
      sha256sum --check migration.sql.sha256
    )

    FORWARD_SHA="$(
      awk '{print $1}' "${FORWARD_HASH_FILE}"
    )"

    echo "Forward SHA256=${FORWARD_SHA}"

    if [ -s "${FORWARD_FILE}" ]; then
      echo "Forward changes detected"
    else
      echo "No forward changes detected"
    fi

    # ------------------------------------------------------
    # Normalize baseline for rollback
    # ------------------------------------------------------

    echo "========================================"
    echo "PREPARE ROLLBACK BASELINE"
    echo "========================================"

    TEMP_BASELINE_DIR="${TEMP_ROOT}/baseline/${DATABASE}/${SCHEMA}"

    NORMALIZED_BASELINE_FILE="${TEMP_BASELINE_DIR}/schema.sql"

    mkdir -p "${TEMP_BASELINE_DIR}"

    sed \
      -e '/^[[:space:]]*\\restrict\([[:space:]].*\)\{0,1\}[[:space:]]*$/d' \
      -e '/^[[:space:]]*\\unrestrict\([[:space:]].*\)\{0,1\}[[:space:]]*$/d' \
      "${BASELINE_FILE}" \
      > "${NORMALIZED_BASELINE_FILE}"

    if [ ! -s "${NORMALIZED_BASELINE_FILE}" ]; then
      echo "ERROR - Normalized baseline is empty"
      exit 1
    fi

    REMAINING_META_COMMANDS="$(
      grep -nE \
        '^[[:space:]]*\\' \
        "${NORMALIZED_BASELINE_FILE}" \
        || true
    )"

    if [ -n "${REMAINING_META_COMMANDS}" ]; then
      echo "ERROR - Unsupported psql meta-commands remain"
      echo "${REMAINING_META_COMMANDS}"
      exit 1
    fi

    # ------------------------------------------------------
    # Generate rollback
    # ------------------------------------------------------

    echo "========================================"
    echo "GENERATE ROLLBACK MIGRATION"
    echo "========================================"

    ROLLBACK_FILE="${ROLLBACK_DIR}/rollback.sql"
    ROLLBACK_HASH_FILE="${ROLLBACK_FILE}.sha256"

    pg-schema-diff plan \
      --from-dir="${TEMP_DESIRED_DIR}" \
      --to-dir="${TEMP_BASELINE_DIR}" \
      --temp-db-dsn="${DB_DSN}" \
      --include-schema="${SCHEMA}" \
      > "${ROLLBACK_FILE}"

    if [ ! -f "${ROLLBACK_FILE}" ]; then
      echo "ERROR - Rollback migration not created"
      exit 1
    fi

    verify_no_schema_drop "${ROLLBACK_FILE}"

    while IFS= read -r OTHER_SCHEMA
    do

      if [ "${OTHER_SCHEMA}" = "${SCHEMA}" ]; then
        continue
      fi

      if grep -qF \
        "\"${OTHER_SCHEMA}\"" \
        "${ROLLBACK_FILE}"
      then
        echo "ERROR - Rollback references another schema"
        echo "Current=${SCHEMA}"
        echo "Other=${OTHER_SCHEMA}"
        exit 1
      fi

    done < <(
      jq -r \
        --arg database "${DATABASE}" \
        '.[$database][]' \
        "${CONFIG_FILE}"
    )

    (
      cd "${ROLLBACK_DIR}"

      sha256sum rollback.sql > rollback.sql.sha256
      sha256sum --check rollback.sql.sha256
    )

    ROLLBACK_SHA="$(
      awk '{print $1}' "${ROLLBACK_HASH_FILE}"
    )"

    echo "Rollback SHA256=${ROLLBACK_SHA}"

    # ------------------------------------------------------
    # Verify local schema release
    # ------------------------------------------------------

    for required_file in \
      "${BASELINE_FILE}" \
      "${BASELINE_HASH_FILE}" \
      "${FORWARD_FILE}" \
      "${FORWARD_HASH_FILE}" \
      "${ROLLBACK_FILE}" \
      "${ROLLBACK_HASH_FILE}"
    do
      if [ ! -f "${required_file}" ]; then
        echo "ERROR - Missing release artifact"
        echo "${required_file}"
        exit 1
      fi
    done

    echo "Completed ${DATABASE}.${SCHEMA}"

  done < <(
    jq -r \
      --arg database "${DATABASE}" \
      '.[$database][]' \
      "${CONFIG_FILE}"
  )

done < <(
  jq -r 'keys[]' "${CONFIG_FILE}"
)

# ----------------------------------------------------------
# Validate processing counts
# ----------------------------------------------------------

if [ "${DATABASE_COUNT}" -eq 0 ]; then
  echo "ERROR - No databases processed"
  exit 1
fi

if [ "${SCHEMA_TOTAL}" -eq 0 ]; then
  echo "ERROR - No schemas processed"
  exit 1
fi

echo "========================================"
echo "LOCAL PLAN GENERATION COMPLETE"
echo "========================================"

echo "Databases=${DATABASE_COUNT}"
echo "Schemas=${SCHEMA_TOTAL}"

find "output/${ENVIRONMENT}" \
  -type f \
  -print |
sort

# ----------------------------------------------------------
# Verify local release
# ----------------------------------------------------------

echo "========================================"
echo "VERIFY COMPLETE LOCAL RELEASE"
echo "========================================"

while IFS= read -r DATABASE
do
  while IFS= read -r SCHEMA
  do

    LOCAL_SCHEMA_ROOT="output/${ENVIRONMENT}"

    for required_file in \
      "${LOCAL_SCHEMA_ROOT}/baseline/${DATABASE}/${SCHEMA}/schema.sql" \
      "${LOCAL_SCHEMA_ROOT}/baseline/${DATABASE}/${SCHEMA}/schema.sql.sha256" \
      "${LOCAL_SCHEMA_ROOT}/forward/${DATABASE}/${SCHEMA}/migration.sql" \
      "${LOCAL_SCHEMA_ROOT}/forward/${DATABASE}/${SCHEMA}/migration.sql.sha256" \
      "${LOCAL_SCHEMA_ROOT}/rollback/${DATABASE}/${SCHEMA}/rollback.sql" \
      "${LOCAL_SCHEMA_ROOT}/rollback/${DATABASE}/${SCHEMA}/rollback.sql.sha256"
    do
      if [ ! -f "${required_file}" ]; then
        echo "ERROR - Missing local release file"
        echo "${required_file}"
        exit 1
      fi
    done

  done < <(
    jq -r \
      --arg database "${DATABASE}" \
      '.[$database][]' \
      "${CONFIG_FILE}"
  )
done < <(
  jq -r 'keys[]' "${CONFIG_FILE}"
)

# ----------------------------------------------------------
# Upload deployment files
# ----------------------------------------------------------

echo "========================================"
echo "UPLOAD DEPLOYMENT FILES"
echo "========================================"

aws s3 cp \
  output/deployspec.yml \
  "${S3_RELEASE_URI}/deployspec.yml"

aws s3 cp \
  output/deployspec.yml.sha256 \
  "${S3_RELEASE_URI}/deployspec.yml.sha256"

aws s3 cp \
  output/deploy.sh \
  "${S3_RELEASE_URI}/deploy.sh"

aws s3 cp \
  output/deploy.sh.sha256 \
  "${S3_RELEASE_URI}/deploy.sh.sha256"

# ----------------------------------------------------------
# Upload desired schema
# ----------------------------------------------------------

echo "========================================"
echo "UPLOAD DESIRED SCHEMA"
echo "========================================"

aws s3 cp \
  output/desired/desired-schema.zip \
  "${S3_RELEASE_URI}/desired/desired-schema.zip"

aws s3 cp \
  output/desired/desired-schema.zip.sha256 \
  "${S3_RELEASE_URI}/desired/desired-schema.zip.sha256"

# ----------------------------------------------------------
# Upload manifest
# ----------------------------------------------------------

echo "========================================"
echo "UPLOAD MANIFEST"
echo "========================================"

aws s3 cp \
  output/manifest.json \
  "${S3_RELEASE_URI}/manifest.json"

# ----------------------------------------------------------
# Upload environment release
# ----------------------------------------------------------

echo "========================================"
echo "UPLOAD ENVIRONMENT RELEASE ARTIFACTS"
echo "========================================"

aws s3 cp \
  "output/${ENVIRONMENT}/" \
  "${S3_RELEASE_URI}/${ENVIRONMENT}/" \
  --recursive

# ----------------------------------------------------------
# Verify release-level S3 objects
# ----------------------------------------------------------

echo "========================================"
echo "VERIFY S3 RELEASE ARTIFACTS"
echo "========================================"

for release_object in \
  "${RELEASE_PREFIX}/manifest.json" \
  "${RELEASE_PREFIX}/deployspec.yml" \
  "${RELEASE_PREFIX}/deployspec.yml.sha256" \
  "${RELEASE_PREFIX}/deploy.sh" \
  "${RELEASE_PREFIX}/deploy.sh.sha256" \
  "${RELEASE_PREFIX}/desired/desired-schema.zip" \
  "${RELEASE_PREFIX}/desired/desired-schema.zip.sha256"
do

  aws s3api head-object \
    --bucket "${RELEASE_BUCKET}" \
    --key "${release_object}" \
    >/dev/null

  echo "Verified ${release_object}"

done

# ----------------------------------------------------------
# Verify uploaded deployment checksums
# ----------------------------------------------------------

echo "========================================"
echo "VERIFY S3 DEPLOYMENT FILE CHECKSUMS"
echo "========================================"

VERIFY_DIR="${TEMP_ROOT}/deployment-verification"

mkdir -p "${VERIFY_DIR}"

for artifact in \
  deployspec.yml \
  deployspec.yml.sha256 \
  deploy.sh \
  deploy.sh.sha256
do

  aws s3 cp \
    "${S3_RELEASE_URI}/${artifact}" \
    "${VERIFY_DIR}/${artifact}"

done

(
  cd "${VERIFY_DIR}"

  sha256sum --check deployspec.yml.sha256
  sha256sum --check deploy.sh.sha256
)

# ----------------------------------------------------------
# Verify every database/schema S3 artifact
# ----------------------------------------------------------

echo "========================================"
echo "VERIFY DATABASE S3 ARTIFACTS"
echo "========================================"

while IFS= read -r DATABASE
do
  while IFS= read -r SCHEMA
  do

    for object_key in \
      "${RELEASE_PREFIX}/${ENVIRONMENT}/baseline/${DATABASE}/${SCHEMA}/schema.sql" \
      "${RELEASE_PREFIX}/${ENVIRONMENT}/baseline/${DATABASE}/${SCHEMA}/schema.sql.sha256" \
      "${RELEASE_PREFIX}/${ENVIRONMENT}/forward/${DATABASE}/${SCHEMA}/migration.sql" \
      "${RELEASE_PREFIX}/${ENVIRONMENT}/forward/${DATABASE}/${SCHEMA}/migration.sql.sha256" \
      "${RELEASE_PREFIX}/${ENVIRONMENT}/rollback/${DATABASE}/${SCHEMA}/rollback.sql" \
      "${RELEASE_PREFIX}/${ENVIRONMENT}/rollback/${DATABASE}/${SCHEMA}/rollback.sql.sha256"
    do

      aws s3api head-object \
        --bucket "${RELEASE_BUCKET}" \
        --key "${object_key}" \
        >/dev/null

      echo "Verified ${object_key}"

    done

  done < <(
    jq -r \
      --arg database "${DATABASE}" \
      '.[$database][]' \
      "${CONFIG_FILE}"
  )
done < <(
  jq -r 'keys[]' "${CONFIG_FILE}"
)

# ----------------------------------------------------------
# Final S3 release content
# ----------------------------------------------------------

echo "========================================"
echo "FINAL S3 RELEASE CONTENT"
echo "========================================"

aws s3 ls \
  "${S3_RELEASE_URI}/" \
  --recursive

echo "========================================"
echo "DATABASE PLAN GENERATION SUCCESSFUL"
echo "========================================"

echo "Environment=${ENVIRONMENT}"
echo "Databases=${DATABASE_COUNT}"
echo "Schemas=${SCHEMA_TOTAL}"
echo "Deployspec=${S3_RELEASE_URI}/deployspec.yml"
echo "Deploy script=${S3_RELEASE_URI}/deploy.sh"
echo "Release=${S3_RELEASE_URI}/"
