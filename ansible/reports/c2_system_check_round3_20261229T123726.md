# C.2 GitLab CE System Check Report (round3)

- **Timestamp**: 2026-12-29T12:37:26Z
- **Version**: `gitlab-ce 19.7.0`
- **Container**: `gitlab-ce` (`running` / `healthy`, image=`gitlab/gitlab-ce:19.7.0-ce.0`)
- **Omnibus Services**: `15 running, 0 down`
- **DB Migrations (`down`)**: `0`
- **Batched Background Migrations**: `{"total": 30, "paused": 0, "active": 16, "finished": 14, "failed": 0, "finalizing": 0}`

## C.2.1 `docker ps`
```text
NAMES       IMAGE                          STATUS                   PORTS
gitlab-ce   gitlab/gitlab-ce:19.7.0-ce.0   Up 7 minutes (healthy)   443/tcp, 0.0.0.0:2222->22/tcp, [::]:2222->22/tcp, 0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
```

## C.2.2 `docker exec gitlab-ce gitlab-ctl status`
```text
run: alertmanager: (pid 1554) 82s; run: log: (pid 1271) 162s
run: gitaly: (pid 1527) 83s; run: log: (pid 621) 423s
run: gitlab-exporter: (pid 1516) 83s; run: log: (pid 1183) 180s
run: gitlab-kas: (pid 941) 404s; run: log: (pid 960) 403s
run: gitlab-workhorse: (pid 1487) 85s; run: log: (pid 1100) 194s
run: logrotate: (pid 530) 439s; run: log: (pid 545) 435s
run: nginx: (pid 1500) 84s; run: log: (pid 1160) 186s
run: postgres-exporter: (pid 1570) 82s; run: log: (pid 1293) 157s
run: postgresql: (pid 635) 415s; run: log: (pid 648) 414s
run: prometheus: (pid 1543) 83s; run: log: (pid 1231) 170s
run: puma: (pid 1040) 207s; run: log: (pid 1054) 206s
run: redis: (pid 551) 433s; run: log: (pid 568) 429s
run: redis-exporter: (pid 1521) 83s; run: log: (pid 1203) 176s
run: sidekiq: (pid 1060) 201s; run: log: (pid 1076) 200s
run: sshd: (pid 44) 459s; run: log: (pid 43) 459s
```
