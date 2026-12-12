# B4-1 Linux Monitor 포트폴리오 요약

## 문제와 구현

서버 장애 시 앱의 실행 상태, 네트워크 리슨, 자원 압박을 시간순으로 대조할 수 있도록 Bash 관제를 구성했다. 관제는 실제 실행 파일의 PID와 TCP 15034 리슨을 맞추고, CPU·메모리·루트 디스크 사용률을 기록한다. 임계값을 넘으면 경고하고, 앱 상태 확인에 실패하면 종료 1을 반환한다. 기록과 회전을 잠금으로 보호하고 관제 로그를 10 MB·최대 10개로 관리한다. [관제 코드](../../bin/monitor.sh)

## 운영 정책과 관측 결과

전용 Ubuntu 24.04.5 LTS x86_64 VM에서 SSH 20022, Root 원격 접속 차단, UFW TCP 20022·15034 허용, 세 계정과 두 그룹의 접근 권한을 검증했다. `agent-test`의 업로드 읽기·쓰기는 허용됐고 키와 로그에서는 모두 거부됐다. 제공 앱과 동일 PID의 리슨을 확인한 뒤 `agent-admin`의 cron을 등록했다. 해당 실행에서 17초 후 관제 로그가 2줄에서 3줄로 증가했다. 필수 요구사항은 11/11, 기존 기능형 시험은 8/19를 확인했다. [실제 VM의 증거 8종](../evidence/verification.md#공식-증거-8종과-소스)

## 문제 해결과 한계

제공 바이너리의 키 디렉터리 요구를 처리하는 실행 스크립트를 추가해 공식 `t_secret.key`를 그대로 쓸 수 있게 했다. 초기 SSH 시험의 `/run/sshd` 누락은 전용 게스트 준비 절차를 보완한 후 새 VM에서 검증했다. 시간 기반 압축·삭제, Nginx 전환과 HTTP 상태 점검은 현행 필수 구현의 범위 밖이다. ARM64 앱 실행과 사용자 소유 VM의 재현은 미확인이다. [장애와 조치 기록](../evidence/verification.md) · [평가 상태](../evaluation/traceability.md)

## 실행 및 이력

- 검증 기준 구현은 [1a40d2c6](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/1a40d2c69cd187250b7e406920152463ae8ddf8d)이며 VM 결과와 B4-2 인계는 [a3088871](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/commit/a30888714713e7dbce29da3df3f3cbaeea078ada)에 기록했다.
- 제공 앱은 미션 제공 자료다. 관제·호환 실행·시험 및 문서 작업은 저장소 이력에 근거해 설명한다. 학습자 개인 수행과 기여는 직접 확인 후 기록한다.
- 실제 적용 또는 설명에 필요한 시작점은 [시연 및 실행 방법](demo.md)과 [B4-2 인계](../progress.md#b4-2-인계-및-남은-확인)다.
