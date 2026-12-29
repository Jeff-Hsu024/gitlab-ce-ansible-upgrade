# C.2 GitLab CE System Check Report (pre_upgrade)

- **Timestamp**: 2026-12-29T11:30:58Z
- **Version**: `gitlab-ce 19.5.11`
- **Container**: `gitlab-ce` (`running` / `healthy`, image=`gitlab/gitlab-ce:19.5.11-ce.0`)
- **Omnibus Services**: `15 running, 0 down`
- **DB Migrations (`down`)**: `0`
- **Batched Background Migrations**: `{"total": 0, "finished": 0, "active": 0, "paused": 0, "finalizing": 0, "failed": 0}`

## C.2.1 `docker ps`
```text
NAMES       IMAGE                           STATUS                    PORTS
gitlab-ce   gitlab/gitlab-ce:19.5.11-ce.0   Up 57 minutes (healthy)   443/tcp, 0.0.0.0:2222->22/tcp, [::]:2222->22/tcp, 0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
```

## C.2.2 `docker exec gitlab-ce gitlab-ctl status`
```text
run: alertmanager: (pid 2356) 3127s; run: log: (pid 1984) 3192s
run: gitaly: (pid 2297) 3130s; run: log: (pid 1136) 3431s
run: gitlab-exporter: (pid 2308) 3130s; run: log: (pid 1873) 3212s
run: gitlab-kas: (pid 1557) 3406s; run: log: (pid 1575) 3405s
run: gitlab-workhorse: (pid 2269) 3131s; run: log: (pid 1773) 3225s
run: logrotate: (pid 1027) 3446s; run: log: (pid 1050) 3443s
run: nginx: (pid 2286) 3130s; run: log: (pid 1818) 3220s
run: postgres-exporter: (pid 2369) 3126s; run: log: (pid 2036) 3186s
run: postgresql: (pid 1174) 3417s; run: log: (pid 1191) 3414s
run: prometheus: (pid 2332) 3129s; run: log: (pid 1947) 3199s
run: puma: (pid 1657) 3239s; run: log: (pid 1671) 3238s
run: redis: (pid 1057) 3440s; run: log: (pid 1081) 3437s
run: redis-exporter: (pid 2313) 3129s; run: log: (pid 1903) 3205s
run: sidekiq: (pid 1687) 3233s; run: log: (pid 1718) 3230s
run: sshd: (pid 41) 3466s; run: log: (pid 40) 3466s
```
