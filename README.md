# Harbor

Small always-on relay service packaged as a single Docker container:
a path-routing edge server, a core relay process with per-region
listeners, and a periodic pool refresher.

## Deploy (Render)

1. Create a **Web Service** from this repository, runtime **Docker**,
   instance type **Free**.
2. Set environment variables (values are secrets — never commit them):

   | Variable | Required | Notes |
   |---|---|---|
   | `APP_UUID` | yes | client credential (UUID) |
   | `FEED_TOKEN` | yes | random token for the subscription path |
   | `PUBLIC_HOST` | no | public hostname; defaults to `RENDER_EXTERNAL_HOSTNAME` |

   `PORT` is injected by Render (default 10000) and honored automatically.
3. Health check path: `/` (returns a plain status page).

Notes: the free instance sleeps after ~15 minutes idle and wakes on the
next request (cold start). Secrets are rendered into runtime config under
`/tmp` at boot from the templates in `etc/app/`; the repository itself
contains no credentials.
