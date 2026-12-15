# LubeLogger migration pilot

This shadow runs the same image digest as the source Docker container on `alpine-testing`. It is intentionally outside the Flux resource tree and has no external route. Its two `local-path` PVCs are node-local (`k3s-01`), not backups or portable storage.

## Network isolation and PostgreSQL rehearsal

- `isolation.yaml` denies all ingress and restricts egress strictly to CT 900 (`10.17.1.90/32` TCP `5432`). Use a local `kubectl port-forward` to inspect the app.
- `workload.yaml` injects `POSTGRES_CONNECTION` from an out-of-band `lubelogger-postgres` Secret (targeting database/role `lubelogger_pilot` on CT 900 over `SslMode=Require;Trust Server Certificate=true`). Do not commit connection strings or passwords to Git.

## Data restore and LiteDB-to-PostgreSQL import

The source holds LiteDB and app files under `/App/data`, with ASP.NET Data Protection keys in a separate volume at `/root/.aspnet/DataProtection-Keys`. Both PVCs were seeded from a consistent cold copy (`cartracker.db` remains intact on `lubelogger-data` for rollback), while LubeLogger runs against PostgreSQL 18 on CT 900 (`app` schema initialized automatically).

To import historical LiteDB records into PostgreSQL during rehearsal:

1. Port-forward locally: `kubectl -n lubelogger-pilot port-forward svc/lubelogger 18080:8080`.
2. Log in at `http://127.0.0.1:18080`, then navigate to `http://127.0.0.1:18080/migration` and run **Import to Postgres** with the backed-up `cartracker.db`.
3. Verify vehicles, service logs, attachments, and authentication, and run a `pg-logical-backup.service` backup on CT 900.

## Moving to 3-node floating storage

Keep `local-path` PVCs for single-node rehearsal only. Once records live on CT 900 PostgreSQL 18 and the three-node Longhorn cluster is ready, migrate both previously local Docker mounts: `/App/data` (config, images, documents) and `/root/.aspnet/DataProtection-Keys`. Because `storageClassName` is immutable on a PVC, create two fresh `ReadWriteOnce` PVCs with `storageClassName: longhorn` and restore the files before enabling multi-node scheduling. Set `strategy.type: Recreate` on the Deployment. Leave the source Docker instance unchanged until final freeze, fresh backup, and routing cutover.
