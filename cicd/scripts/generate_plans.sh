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
  echo "Expected=${CONFIG_FILE}"
  exit 1
fi


if ! jq -e \
  'type == "object"
   and length > 0
   and all(
     to_entries[];
     (.key | type == "string" and length > 0)
     and
     (.value | type == "array" and length > 0)
     and
     all(.value[]; type == "string" and length > 0)
   )' \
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
    echo "Received=${ENVIRONMENT}"
    exit 1
    ;;

esac


# ----------------------------------------------------------
# Validate release files created by create_release.sh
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
    echo "ERROR - Required release file is missing or empty"
    echo "${required_file}"
    exit 1
  fi

  echo "Verified ${required_file}"

done


# ----------------------------------------------------------
# Verify packaged release checksums
# ----------------------------------------------------------

echo "========================================"
echo "VERIFY PACKAGED RELEASE CHECKSUMS"
echo "========================================"


if ! (
  cd output

  sha256sum \
    --check \
    deployspec.yml.sha256

  sha256sum \
    --check \
    deploy.sh.sha256
)
then
  echo "ERROR - Deployment file checksum verification failed"
  exit 1
fi


if ! (
  cd output/desired

  sha256sum \
    --check \
    desired-schema.zip.sha256
)
then
  echo "ERROR - Desired schema checksum verification failed"
  exit 1
fi


echo "Packaged deployspec.yml checksum verified"
echo "Packaged deploy.sh checksum verified"
echo "Packaged desired schema checksum verified"


# ----------------------------------------------------------
# Read release prefix
# ----------------------------------------------------------

RELEASE_PREFIX="$(
  xargs < output/release-prefix.txt
)"


if [ -z "${RELEASE_PREFIX}" ]; then
  echo "ERROR - Release prefix is empty"
  exit 1
fi


case "${RELEASE_PREFIX}" in

  releases/*)
    ;;

  *)
    echo "ERROR - Invalid release prefix"
    echo "Value=${RELEASE_PREFIX}"
    exit 1
    ;;

esac


S3_RELEASE_URI="s3://${RELEASE_BUCKET}/${RELEASE_PREFIX}"


echo "Environment=${ENVIRONMENT}"
echo "Release bucket=${RELEASE_BUCKET}"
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


echo "Temporary workspace=${TEMP_ROOT}"


DATABASE_COUNT=0
SCHEMA_TOTAL=0


# ----------------------------------------------------------
# Prepare the complete desired state
#
# Every .sql file under the schema directory is included.
#
# The top-level directory controls the broad dependency
# category. Files within the same category are sorted by
# their repository-relative path.
#
# Recognized ordering:
#
# 005000 extensions
# 010000 types/domains/enums
# 020000 sequences
# 025000 root-level SQL
# 030000 tables
# 040000 constraints
# 050000 indexes
# 060000 functions
# 070000 procedures
# 080000 triggers
# 090000 views
# 100000 materialized views
# 110000 policies/RLS
# 120000 grants/privileges
# 125000 unknown folders
# 130000 data/seed files
#
# The generated CREATE SCHEMA is only used in the temporary
# database created by pg-schema-diff. The actual environment
# schema must already exist and is not created by CI/CD.
# ----------------------------------------------------------

prepare_desired_state()
{
  local SOURCE_DIR="$1"
  local TARGET_DIR="$2"
  local SCHEMA_NAME="$3"

  local ORDER_FILE
  local FILE
  local RELATIVE_FILE
  local TOP_FOLDER
  local CATEGORY_NUMBER
  local COUNTER=0
  local SQL_COUNT=0
  local TARGET_FILE

  rm -rf "${TARGET_DIR}"

  mkdir -p "${TARGET_DIR}"

  printf 'CREATE SCHEMA "%s";\n' \
    "${SCHEMA_NAME}" \
    > "${TARGET_DIR}/000000_000000_schema.sql"

  ORDER_FILE="${TARGET_DIR}/.ordered-files"

  : > "${ORDER_FILE}"

  while IFS= read -r FILE
  do

    if [ -z "${FILE}" ]; then
      continue
    fi

    RELATIVE_FILE="${FILE#${SOURCE_DIR}/}"

    TOP_FOLDER="${RELATIVE_FILE%%/*}"

    if [ "${TOP_FOLDER}" = "${RELATIVE_FILE}" ]; then
      TOP_FOLDER="root"
    fi

    case "${TOP_FOLDER}" in

      extensions|extension)
        CATEGORY_NUMBER="005000"
        ;;

      types|type|domains|domain|enums|enum)
        CATEGORY_NUMBER="010000"
        ;;

      sequences|sequence)
        CATEGORY_NUMBER="020000"
        ;;

      root)
        CATEGORY_NUMBER="025000"
        ;;

      tables|table)
        CATEGORY_NUMBER="030000"
        ;;

      constraints|constraint)
        CATEGORY_NUMBER="040000"
        ;;

      indexes|index)
        CATEGORY_NUMBER="050000"
        ;;

      functions|function)
        CATEGORY_NUMBER="060000"
        ;;

      procedures|procedure)
        CATEGORY_NUMBER="070000"
        ;;

      triggers|trigger)
        CATEGORY_NUMBER="080000"
        ;;

      views|view)
        CATEGORY_NUMBER="090000"
        ;;

      materialized_views|materialized-views|materializedviews)
        CATEGORY_NUMBER="100000"
        ;;

      policies|policy|rls)
        CATEGORY_NUMBER="110000"
        ;;

      grants|grant|privileges|privilege)
        CATEGORY_NUMBER="120000"
        ;;

      data|seed|seeds|data_migrations|data-migrations)
        CATEGORY_NUMBER="130000"
        ;;

      *)
        CATEGORY_NUMBER="125000"
        ;;

    esac

    printf '%s|%s|%s\n' \
      "${CATEGORY_NUMBER}" \
      "${RELATIVE_FILE}" \
      "${FILE}" \
      >> "${ORDER_FILE}"

  done < <(
    find "${SOURCE_DIR}" \
      -type f \
      -name "*.sql" \
      -print |
    LC_ALL=C sort
  )

  if [ ! -s "${ORDER_FILE}" ]; then
    echo "ERROR - No SQL files found"
    echo "Source=${SOURCE_DIR}"
    exit 1
  fi

  while IFS='|' read -r CATEGORY_NUMBER RELATIVE_FILE FILE
  do

    if [ -z "${FILE}" ]; then
      continue
    fi

    COUNTER=$((COUNTER + 1))
    SQL_COUNT=$((SQL_COUNT + 1))

    TARGET_FILE="$(
      printf '%s/%s_%06d.sql' \
        "${TARGET_DIR}" \
        "${CATEGORY_NUMBER}" \
        "${COUNTER}"
    )"

    cp \
      "${FILE}" \
      "${TARGET_FILE}"

    echo "Ordered SQL:"
    echo "  Category=${CATEGORY_NUMBER}"
    echo "  Source=${RELATIVE_FILE}"
    echo "  Target=${TARGET_FILE}"

  done < <(
    LC_ALL=C sort \
      -t '|' \
      -k1,1 \
      -k2,2 \
      "${ORDER_FILE}"
  )

  rm -f "${ORDER_FILE}"

  if [ "${SQL_COUNT}" -eq 0 ]; then
    echo "ERROR - No SQL files were prepared"
    echo "Source=${SOURCE_DIR}"
    exit 1
  fi

  echo "Prepared desired SQL count=${SQL_COUNT}"

  echo "Final desired-state execution order:"

  find "${TARGET_DIR}" \
    -maxdepth 1 \
    -type f \
    -name "*.sql" \
    -print |
  LC_ALL=C sort
}


# ----------------------------------------------------------
# Verify a SHA-256 checksum
# ----------------------------------------------------------

verify_sql_checksum()
{
  local SQL_FILE="$1"
  local HASH_FILE="$2"

  local EXPECTED_SHA
  local ACTUAL_SHA

  if [ ! -f "${SQL_FILE}" ]; then
    echo "ERROR - SQL file is missing"
    echo "${SQL_FILE}"
    exit 1
  fi

  if [ ! -s "${HASH_FILE}" ]; then
    echo "ERROR - Checksum file is missing or empty"
    echo "${HASH_FILE}"
    exit 1
  fi

  EXPECTED_SHA="$(
    awk '{print $1}' \
      "${HASH_FILE}"
  )"

  ACTUAL_SHA="$(
    sha256sum \
      "${SQL_FILE}" |
    awk '{print $1}'
  )"

  if ! [[ "${EXPECTED_SHA}" =~ ^[0-9a-fA-F]{64}$ ]]; then
    echo "ERROR - Invalid expected SHA256"
    echo "File=${HASH_FILE}"
    echo "Value=${EXPECTED_SHA}"
    exit 1
  fi

  if [ "${EXPECTED_SHA}" != "${ACTUAL_SHA}" ]; then
    echo "ERROR - SQL checksum mismatch"
    echo "File=${SQL_FILE}"
    echo "Expected=${EXPECTED_SHA}"
    echo "Actual=${ACTUAL_SHA}"
    exit 1
  fi
}


# ----------------------------------------------------------
# Block schema deletion
#
# Schema creation and deletion are outside CI/CD scope.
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
# Prevent a generated plan for one configured schema from
# modifying another configured schema in the same database.
#
# This is intentionally a protective check. It assumes
# cross-schema dependencies are outside the current POC.
# ----------------------------------------------------------

verify_no_other_schema_reference()
{
  local SQL_FILE="$1"
  local DATABASE_NAME="$2"
  local CURRENT_SCHEMA="$3"

  local OTHER_SCHEMA

  while IFS= read -r OTHER_SCHEMA
  do

    if [ -z "${OTHER_SCHEMA}" ]; then
      continue
    fi

    if [ "${OTHER_SCHEMA}" = "${CURRENT_SCHEMA}" ]; then
      continue
    fi

    if grep -qF \
      "\"${OTHER_SCHEMA}\"" \
      "${SQL_FILE}"
    then

      echo "ERROR - Generated SQL references another managed schema"
      echo "Database=${DATABASE_NAME}"
      echo "Current schema=${CURRENT_SCHEMA}"
      echo "Unexpected schema=${OTHER_SCHEMA}"
      echo "File=${SQL_FILE}"

      grep -nF \
        "\"${OTHER_SCHEMA}\"" \
        "${SQL_FILE}" \
        || true

      exit 1

    fi

  done < <(
    jq -r \
      --arg database "${DATABASE_NAME}" \
      '.[$database][]' \
      "${CONFIG_FILE}"
  )
}


# ----------------------------------------------------------
# Process every configured database
# ----------------------------------------------------------

while IFS= read -r DATABASE
do

  if [ -z "${DATABASE}" ]; then
    continue
  fi

  if ! [[ "${DATABASE}" =~ ^[A-Za-z_][A-Za-z0-9_\$]*$ ]]; then
    echo "ERROR - Unsupported database identifier"
    echo "Database=${DATABASE}"
    exit 1
  fi

  DATABASE_COUNT=$((DATABASE_COUNT + 1))

  echo "========================================"
  echo "PROCESS DATABASE ${DATABASE}"
  echo "========================================"

  SCHEMA_COUNT="$(
    jq -r \
      --arg database "${DATABASE}" \
      '.[$database] | length' \
      "${CONFIG_FILE}"
  )"

  if ! [[ "${SCHEMA_COUNT}" =~ ^[0-9]+$ ]]; then
    echo "ERROR - Invalid schema count"
    echo "Database=${DATABASE}"
    exit 1
  fi

  if [ "${SCHEMA_COUNT}" -eq 0 ]; then
    echo "ERROR - No schemas configured"
    echo "Database=${DATABASE}"
    exit 1
  fi

  echo "========================================"
  echo "TEST DATABASE CONNECTIVITY"
  echo "========================================"

  psql \
    --host="${PGHOST}" \
    --port="${PGPORT}" \
    --username="${PGUSER}" \
    --dbname="${DATABASE}" \
    --set ON_ERROR_STOP=1 \
    --command="SELECT current_database(), current_user;"

  echo "Database connectivity successful"

  # This value contains the password.
  # Do not enable shell tracing.

  DB_DSN="postgres://${PGUSER}:${PGPASSWORD}@${PGHOST}:${PGPORT}/${DATABASE}"

  # --------------------------------------------------------
  # Process every configured schema
  # --------------------------------------------------------

  while IFS= read -r SCHEMA
  do

    if [ -z "${SCHEMA}" ]; then
      echo "ERROR - Empty schema configured"
      echo "Database=${DATABASE}"
      exit 1
    fi

    if ! [[ "${SCHEMA}" =~ ^[A-Za-z_][A-Za-z0-9_\$]*$ ]]; then
      echo "ERROR - Unsupported schema identifier"
      echo "Schema=${SCHEMA}"
      exit 1
    fi

    SCHEMA_TOTAL=$((SCHEMA_TOTAL + 1))

    echo "========================================"
    echo "PROCESS ${DATABASE}.${SCHEMA}"
    echo "========================================"

    REPOSITORY_DESIRED_DIR="Aurora-PostgreSQL-DB/${DATABASE}/${SCHEMA}"

    if [ ! -d "${REPOSITORY_DESIRED_DIR}" ]; then
      echo "ERROR - Desired schema directory is missing"
      echo "${REPOSITORY_DESIRED_DIR}"
      exit 1
    fi

    DESIRED_SQL_COUNT="$(
      find "${REPOSITORY_DESIRED_DIR}" \
        -type f \
        -name "*.sql" |
      wc -l
    )"

    if [ "${DESIRED_SQL_COUNT}" -eq 0 ]; then
      echo "ERROR - No SQL files found"
      echo "Directory=${REPOSITORY_DESIRED_DIR}"
      exit 1
    fi

    echo "Repository SQL file count=${DESIRED_SQL_COUNT}"

    # ------------------------------------------------------
    # Verify live schema exists
    # ------------------------------------------------------

    echo "========================================"
    echo "VERIFY LIVE SCHEMA EXISTS"
    echo "========================================"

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
          SELECT EXISTS
          (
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
      echo "ERROR - Schema does not exist"
      echo "Database=${DATABASE}"
      echo "Schema=${SCHEMA}"
      echo "Schema creation must be completed manually"
      exit 1
    fi

    echo "Schema exists: ${DATABASE}.${SCHEMA}"

    # ------------------------------------------------------
    # Prepare complete ordered desired state
    # ------------------------------------------------------

    echo "========================================"
    echo "PREPARE COMPLETE ORDERED DESIRED STATE"
    echo "========================================"

    TEMP_DESIRED_DIR="${TEMP_ROOT}/desired/${DATABASE}/${SCHEMA}"

    prepare_desired_state \
      "${REPOSITORY_DESIRED_DIR}" \
      "${TEMP_DESIRED_DIR}" \
      "${SCHEMA}"

    # ------------------------------------------------------
    # Prepare output directories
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
      echo "Database=${DATABASE}"
      echo "Schema=${SCHEMA}"
      exit 1
    fi

    (
      cd "${BASELINE_DIR}"

      sha256sum \
        schema.sql \
        > schema.sql.sha256

      sha256sum \
        --check \
        schema.sql.sha256
    )

    verify_sql_checksum \
      "${BASELINE_FILE}" \
      "${BASELINE_HASH_FILE}"

    BASELINE_SHA="$(
      awk '{print $1}' \
        "${BASELINE_HASH_FILE}"
    )"

    echo "Baseline SHA256=${BASELINE_SHA}"

    # ------------------------------------------------------
    # Generate forward migration
    # ------------------------------------------------------

    echo "========================================"
    echo "GENERATE FORWARD MIGRATION"
    echo "========================================"

    FORWARD_FILE="${FORWARD_DIR}/migration.sql"

    FORWARD_HASH_FILE="${FORWARD_FILE}.sha256"

    echo "Source=Live ${DATABASE}.${SCHEMA}"
    echo "Destination=${TEMP_DESIRED_DIR}"
    echo "Included schema=${SCHEMA}"
    echo "Output=${FORWARD_FILE}"

    pg-schema-diff plan \
      --from-dsn="${DB_DSN}" \
      --to-dir="${TEMP_DESIRED_DIR}" \
      --include-schema="${SCHEMA}" \
      > "${FORWARD_FILE}"

    if [ ! -f "${FORWARD_FILE}" ]; then
      echo "ERROR - Forward migration was not created"
      exit 1
    fi

    verify_no_schema_drop \
      "${FORWARD_FILE}"

    verify_no_other_schema_reference \
      "${FORWARD_FILE}" \
      "${DATABASE}" \
      "${SCHEMA}"

    (
      cd "${FORWARD_DIR}"

      sha256sum \
        migration.sql \
        > migration.sql.sha256

      sha256sum \
        --check \
        migration.sql.sha256
    )

    verify_sql_checksum \
      "${FORWARD_FILE}" \
      "${FORWARD_HASH_FILE}"

    FORWARD_SHA="$(
      awk '{print $1}' \
        "${FORWARD_HASH_FILE}"
    )"

    echo "Forward SHA256=${FORWARD_SHA}"

    if [ -s "${FORWARD_FILE}" ]; then
      echo "Forward changes detected"
    else
      echo "No forward changes detected"
    fi

    # ------------------------------------------------------
    # Normalize baseline for rollback planning
    # ------------------------------------------------------

    echo "========================================"
    echo "PREPARE ROLLBACK BASELINE"
    echo "========================================"

    TEMP_BASELINE_DIR="${TEMP_ROOT}/baseline/${DATABASE}/${SCHEMA}"

    NORMALIZED_BASELINE_FILE="${TEMP_BASELINE_DIR}/schema.sql"

    rm -rf "${TEMP_BASELINE_DIR}"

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
      grep \
        -nE \
        '^[[:space:]]*\\' \
        "${NORMALIZED_BASELINE_FILE}" \
        || true
    )"

    if [ -n "${REMAINING_META_COMMANDS}" ]; then
      echo "ERROR - Unsupported psql meta-commands remain"
      echo "${REMAINING_META_COMMANDS}"
      exit 1
    fi

    echo "Rollback baseline normalized"

    # ------------------------------------------------------
    # Generate rollback migration
    # ------------------------------------------------------

    echo "========================================"
    echo "GENERATE ROLLBACK MIGRATION"
    echo "========================================"

    ROLLBACK_FILE="${ROLLBACK_DIR}/rollback.sql"

    ROLLBACK_HASH_FILE="${ROLLBACK_FILE}.sha256"

    echo "Source=${TEMP_DESIRED_DIR}"
    echo "Destination=${TEMP_BASELINE_DIR}"
    echo "Included schema=${SCHEMA}"
    echo "Output=${ROLLBACK_FILE}"

    pg-schema-diff plan \
      --from-dir="${TEMP_DESIRED_DIR}" \
      --to-dir="${TEMP_BASELINE_DIR}" \
      --temp-db-dsn="${DB_DSN}" \
      --include-schema="${SCHEMA}" \
      > "${ROLLBACK_FILE}"

    if [ ! -f "${ROLLBACK_FILE}" ]; then
      echo "ERROR - Rollback migration was not created"
      exit 1
    fi

    verify_no_schema_drop \
      "${ROLLBACK_FILE}"

    verify_no_other_schema_reference \
      "${ROLLBACK_FILE}" \
      "${DATABASE}" \
      "${SCHEMA}"

    (
      cd "${ROLLBACK_DIR}"

      sha256sum \
        rollback.sql \
        > rollback.sql.sha256

      sha256sum \
        --check \
        rollback.sql.sha256
    )

    verify_sql_checksum \
      "${ROLLBACK_FILE}" \
      "${ROLLBACK_HASH_FILE}"

    ROLLBACK_SHA="$(
      awk '{print $1}' \
        "${ROLLBACK_HASH_FILE}"
    )"

    echo "Rollback SHA256=${ROLLBACK_SHA}"

    if [ -s "${ROLLBACK_FILE}" ]; then
      echo "Rollback SQL generated"
    else
      echo "No rollback SQL required"
    fi

    # ------------------------------------------------------
    # Verify complete local schema release
    # ------------------------------------------------------

    echo "========================================"
    echo "VERIFY LOCAL SCHEMA RELEASE"
    echo "========================================"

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

      echo "Verified ${required_file}"

    done

    echo "Completed ${DATABASE}.${SCHEMA}"

  done < <(
    jq -r \
      --arg database "${DATABASE}" \
      '.[$database][]' \
      "${CONFIG_FILE}"
  )

done < <(
  jq -r \
    'keys[]' \
    "${CONFIG_FILE}"
)


# ----------------------------------------------------------
# Validate processing counts
# ----------------------------------------------------------

if [ "${DATABASE_COUNT}" -eq 0 ]; then
  echo "ERROR - No databases were processed"
  exit 1
fi


if [ "${SCHEMA_TOTAL}" -eq 0 ]; then
  echo "ERROR - No schemas were processed"
  exit 1
fi


echo "========================================"
echo "LOCAL PLAN GENERATION COMPLETE"
echo "========================================"


echo "Databases=${DATABASE_COUNT}"
echo "Schemas=${SCHEMA_TOTAL}"


echo "Generated plan files:"


find "output/${ENVIRONMENT}" \
  -type f \
  -print |
LC_ALL=C sort


# ----------------------------------------------------------
# Verify complete local release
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

      echo "Verified ${required_file}"

    done

  done < <(
    jq -r \
      --arg database "${DATABASE}" \
      '.[$database][]' \
      "${CONFIG_FILE}"
  )

done < <(
  jq -r \
    'keys[]' \
    "${CONFIG_FILE}"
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

  echo "Verified s3://${RELEASE_BUCKET}/${release_object}"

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


if ! (
  cd "${VERIFY_DIR}"

  sha256sum \
    --check \
    deployspec.yml.sha256

  sha256sum \
    --check \
    deploy.sh.sha256
)
then
  echo "ERROR - S3 deployment-file checksum verification failed"
  exit 1
fi


echo "Uploaded deployment checksums verified"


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

      echo "Verified s3://${RELEASE_BUCKET}/${object_key}"

    done

  done < <(
    jq -r \
      --arg database "${DATABASE}" \
      '.[$database][]' \
      "${CONFIG_FILE}"
  )

done < <(
  jq -r \
    'keys[]' \
    "${CONFIG_FILE}"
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
