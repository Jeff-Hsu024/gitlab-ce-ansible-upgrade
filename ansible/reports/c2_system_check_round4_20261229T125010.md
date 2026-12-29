# C.2 GitLab CE System Check Report (round4)

- **Timestamp**: 2026-12-29T12:50:10Z
- **Version**: `gitlab-ce 19.7.0`
- **Container**: `gitlab-ce` (`running` / `healthy`, image=`gitlab/gitlab-ce:19.7.0-ce.0`)
- **Omnibus Services**: `15 running, 0 down`
- **DB Migrations (`down`)**: `0`
- **Batched Background Migrations**: `{"total": 30, "paused": 0, "active": 16, "finished": 14, "failed": 0, "finalizing": 0}`

## C.2.1 `docker ps`
```text
NAMES       IMAGE                          STATUS                   PORTS
gitlab-ce   gitlab/gitlab-ce:19.7.0-ce.0   Up 6 minutes (healthy)   443/tcp, 0.0.0.0:2222->22/tcp, [::]:2222->22/tcp, 0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
```

## C.2.2 `docker exec gitlab-ce gitlab-ctl status`
```text
run: alertmanager: (pid 1628) 45s; run: log: (pid 1268) 109s
run: gitaly: (pid 1589) 46s; run: log: (pid 614) 330s
run: gitlab-exporter: (pid 1588) 46s; run: log: (pid 1174) 125s
run: gitlab-kas: (pid 928) 314s; run: log: (pid 956) 311s
run: gitlab-workhorse: (pid 1554) 47s; run: log: (pid 1101) 139s
run: logrotate: (pid 530) 343s; run: log: (pid 544) 342s
run: nginx: (pid 1577) 47s; run: log: (pid 1151) 131s
run: postgres-exporter: (pid 1640) 45s; run: log: (pid 1314) 101s
run: postgresql: (pid 628) 325s; run: log: (pid 641) 324s
run: prometheus: (pid 1616) 45s; run: log: (pid 1233) 115s
run: puma: (pid 1027) 152s; run: log: (pid 1045) 149s
run: redis: (pid 550) 337s; run: log: (pid 566) 336s
run: redis-exporter: (pid 1603) 46s; run: log: (pid 1207) 121s
run: sidekiq: (pid 1048) 146s; run: log: (pid 1063) 145s
run: sshd: (pid 44) 358s; run: log: (pid 43) 358s
```
