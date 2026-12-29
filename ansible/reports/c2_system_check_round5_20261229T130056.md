# C.2 GitLab CE System Check Report (round5)

- **Timestamp**: 2026-12-29T13:00:56Z
- **Version**: `gitlab-ce 19.7.0`
- **Container**: `gitlab-ce` (`running` / `healthy`, image=`gitlab/gitlab-ce:19.7.0-ce.0`)
- **Omnibus Services**: `15 running, 0 down`
- **DB Migrations (`down`)**: `0`
- **Batched Background Migrations**: `{"total": 30, "paused": 0, "active": 16, "finished": 14, "failed": 0, "finalizing": 0}`

## C.2.1 `docker ps`
```text
NAMES       IMAGE                          STATUS                   PORTS
gitlab-ce   gitlab/gitlab-ce:19.7.0-ce.0   Up 5 minutes (healthy)   443/tcp, 0.0.0.0:2222->22/tcp, [::]:2222->22/tcp, 0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
```

## C.2.2 `docker exec gitlab-ce gitlab-ctl status`
```text
run: alertmanager: (pid 1649) 39s; run: log: (pid 1277) 96s
run: gitaly: (pid 1609) 40s; run: log: (pid 624) 316s
run: gitlab-exporter: (pid 1607) 41s; run: log: (pid 1183) 113s
run: gitlab-kas: (pid 934) 302s; run: log: (pid 953) 298s
run: gitlab-workhorse: (pid 1578) 42s; run: log: (pid 1113) 124s
run: logrotate: (pid 530) 331s; run: log: (pid 544) 330s
run: nginx: (pid 1596) 41s; run: log: (pid 1146) 119s
run: postgres-exporter: (pid 1665) 39s; run: log: (pid 1324) 90s
run: postgresql: (pid 633) 313s; run: log: (pid 654) 310s
run: prometheus: (pid 1636) 40s; run: log: (pid 1244) 102s
run: puma: (pid 1033) 140s; run: log: (pid 1051) 137s
run: redis: (pid 550) 325s; run: log: (pid 582) 322s
run: redis-exporter: (pid 1621) 40s; run: log: (pid 1217) 106s
run: sidekiq: (pid 1054) 134s; run: log: (pid 1073) 131s
run: sshd: (pid 44) 346s; run: log: (pid 43) 346s
```
