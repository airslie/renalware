# Deploio develop environment

A test copy of Renalware with demo data for a customer, at `renalware-develop.renuoapp.ch`.
Deploio project: `renuotest-renalware`. Branch: `feature/deploio-develop`.

## Parts

- Web app: built from `Dockerfile`, one replica, port 3000, health check `/up`
- Worker: `bundle exec good_job start`
- Deploy job: `bundle exec rails db:prepare`. On an empty database this also loads the demo data.
- Postgres database, shared by the app and its cache
- Private bucket for uploads, because Deploio disks are not permanent

## Settings

Secrets are kept in Deploio and 1Password, never in this repository.

- Logins: `DEMO_PASSWORD`, `DEMO_RENUO_*` and `DEMO_CLIENT_*` (`USERNAME`, `EMAIL`, `PASSWORD`)
- Name: `SITE_NAME`, `HOSPITAL_NAME`, `RENAL_UNIT_ON_LETTERS`
- Mail: `MAIL_DELIVERY_METHOD=smtp`, `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_USERNAME`,
  `SMTP_PASSWORD`, `SMTP_DOMAIN`, `DEFAULT_FROM_EMAIL_ADDRESS`
- Files: `ACTIVE_STORAGE_SERVICE=s3`, `S3_ENDPOINT`, `S3_REGION`, `S3_BUCKET`,
  `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`
- HTTPS: `FORCE_SSL=true`

Do not set `ALLOW_EXTERNAL_MAIL`. Any value, even `false`, lets the app email real practices.
