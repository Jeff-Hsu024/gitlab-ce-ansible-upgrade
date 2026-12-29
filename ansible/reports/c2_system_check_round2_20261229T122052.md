# C.2 GitLab CE System Check Report (round2)

- **Timestamp**: 2026-12-29T12:20:52Z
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
run: alertmanager: (pid 1596) 77s; run: log: (pid 1270) 144s
run: gitaly: (pid 1552) 79s; run: log: (pid 615) 397s
run: gitlab-exporter: (pid 1565) 79s; run: log: (pid 1184) 162s
run: gitlab-kas: (pid 929) 381s; run: log: (pid 957) 378s
run: gitlab-workhorse: (pid 1525) 80s; run: log: (pid 1127) 174s
run: logrotate: (pid 531) 410s; run: log: (pid 545) 409s
run: nginx: (pid 1543) 79s; run: log: (pid 1164) 168s
run: postgres-exporter: (pid 1610) 77s; run: log: (pid 1304) 138s
run: postgresql: (pid 629) 392s; run: log: (pid 650) 389s
run: prometheus: (pid 1585) 78s; run: log: (pid 1240) 150s
run: puma: (pid 1036) 189s; run: log: (pid 1050) 188s
run: redis: (pid 551) 404s; run: log: (pid 567) 403s
run: redis-exporter: (pid 1571) 78s; run: log: (pid 1208) 158s
run: sidekiq: (pid 1056) 183s; run: log: (pid 1075) 180s
run: sshd: (pid 45) 430s; run: log: (pid 44) 430s
```
