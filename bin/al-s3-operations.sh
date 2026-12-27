#!/usr/bin/env bash

PROGNAME="${0##*/}"

S3_PRODUCTION_CONFIG="${HOME}/.s3cfg.al-production"
S3_STAGING_CONFIG="${HOME}/.s3cfg.al-staging"
S3_PRODUCTION_CURRENT_BUCKET="s3://apartmentlines-production-current"
S3_STAGING_CURRENT_BUCKET="s3://apartmentlines-staging-current"
LOCAL_DOWNLOADS_DIR="${HOME}/Downloads"

function usage() {
  echo "
Usage: ${PROGNAME} help | update-staging-databases

 Operations on Apartment Lines S3 storage.

  update-staging-databases: Copies Apartment Lines current production databases to staging.
  help: This help.

With no arguments, show this help.
"
}

op="${1}"

update_staging_databases() {
  local DATABASES="apartmentlines.sql.gz apartmentlines_drupal.sql.gz asterisk_realtime.sql.gz"
  local database download_path upload_status
  echo "Updating the following databases from production to staging: ${DATABASES}"
  for database in ${DATABASES}; do
    download_path="${LOCAL_DOWNLOADS_DIR}/${database}"
    echo "Downloading ${database} from ${S3_PRODUCTION_CURRENT_BUCKET}..."
    s3cmd -c "${S3_PRODUCTION_CONFIG}" get "${S3_PRODUCTION_CURRENT_BUCKET}/${database}" "${download_path}" || return 1
    echo "Uploading ${database} to ${S3_STAGING_CURRENT_BUCKET}..."
    s3cmd -c "${S3_STAGING_CONFIG}" put "${download_path}" "${S3_STAGING_CURRENT_BUCKET}/${database}"
    upload_status=${?}
    echo "Cleaning up ${download_path}..."
    rm -v -- "${download_path}" || return 1
    if (( upload_status != 0 )); then
      return "${upload_status}"
    fi
  done
}

case ${op} in
  update-staging-databases)
    update_staging_databases
    ;;
  help)
    usage
    ;;
  *)
    usage
    exit 1
    ;;
esac
