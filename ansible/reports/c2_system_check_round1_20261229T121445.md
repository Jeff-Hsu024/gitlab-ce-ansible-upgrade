# C.2 GitLab CE System Check Report (round1)

- **Timestamp**: 2026-12-29T12:14:45Z
- **Version**: `gitlab-ce 19.7.0`
- **Container**: `gitlab-ce` (`running` / `healthy`, image=`gitlab/gitlab-ce:19.7.0-ce.0`)
- **Omnibus Services**: `15 running, 0 down`
- **DB Migrations (`down`)**: `0`
- **Batched Background Migrations**: `{"total": 30, "paused": 0, "active": 12, "finished": 18, "failed": 0, "finalizing": 0}`

## C.2.1 `docker ps`
```text
NAMES       IMAGE                          STATUS                    PORTS
gitlab-ce   gitlab/gitlab-ce:19.7.0-ce.0   Up 13 minutes (healthy)   443/tcp, 0.0.0.0:2222->22/tcp, [::]:2222->22/tcp, 0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
```

## C.2.2 `docker exec gitlab-ce gitlab-ctl status`
```text
run: alertmanager: (pid 1592) 389s; run: log: (pid 1309) 466s
run: gitaly: (pid 1567) 389s; run: log: (pid 623) 789s
run: gitlab-exporter: (pid 1554) 390s; run: log: (pid 1219) 484s
run: gitlab-kas: (pid 944) 768s; run: log: (pid 962) 767s
run: gitlab-workhorse: (pid 1524) 391s; run: log: (pid 1126) 497s
run: logrotate: (pid 530) 804s; run: log: (pid 545) 801s
run: nginx: (pid 1538) 391s; run: log: (pid 1188) 491s
run: postgres-exporter: (pid 1606) 388s; run: log: (pid 1394) 460s
run: postgresql: (pid 632) 785s; run: log: (pid 653) 782s
run: prometheus: (pid 1578) 389s; run: log: (pid 1278) 472s
run: puma: (pid 1051) 511s; run: log: (pid 1065) 510s
run: redis: (pid 551) 798s; run: log: (pid 583) 795s
run: redis-exporter: (pid 1559) 390s; run: log: (pid 1242) 480s
run: sidekiq: (pid 1072) 505s; run: log: (pid 1087) 504s
run: sshd: (pid 44) 829s; run: log: (pid 43) 829s
```
