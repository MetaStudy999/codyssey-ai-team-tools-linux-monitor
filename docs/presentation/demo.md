# B4-1 핵심 시연

## 저장된 실제 기록으로 시연

2026-12-12 전용 Ubuntu VM의 [검증 원본](../evidence/verification.md#전용-vm-시험-결과)을 연다. 화면 상단에 “저장된 VM 기록 · UTC”를 표시한다. 아래 순서의 로그를 새 실행 결과처럼 소개하지 않는다.

| 순서 | 표시할 자료 | 설명할 내용 |
|---|---|---|
| 1 | [부트 5단계 및 리슨](../evidence/verification.md#계정권한-및-앱-부트) | `Agent READY`, 비루트 `agent-admin`, `0.0.0.0:15034`의 PID 1576을 연결한다. |
| 2 | [SSH·UFW 접속 결과](../evidence/verification.md#ssh-20022-및-root-접속-차단) | SSH 20022 일반 계정 성공·Root 거부, UFW 적용 후 제3 포트 15035 차단을 짚는다. |
| 3 | [관제와 경고](../evidence/verification.md#관제-출력과-자원-경고) | 디스크 84% 경고가 나왔고 그 표본도 정상 형식으로 남았다. |
| 4 | [매분 실행과 로그 3줄](../evidence/verification.md#매분-cron과-관제-로그) | 05:05:50 등록, 05:06:01 cron 실행, 05:06:06 표본, 17초 뒤 2→3줄 관측을 연결한다. |
| 5 | [상태 검사 실패](../evidence/verification.md#관제의-정상실패-분기) · [회전 시험](../evidence/verification.md#회전-경계와-동시-기록) | 이전 격리 시험의 종료 코드 1과 실제 임시 파일 10개 회전 근거를 제시한다. |

발표의 90초에는 1·3·4를 우선 보여 준다. SSH·UFW와 실패·회전은 후속 질문이 있을 때 열 수 있게 준비한다. [발표 대본](script.md)

질의응답 시 [평가·함수·발표 연결 지도](../evaluation/code-map.md)를 사용한다. 추가 설정 점검 및 선택 진단 도구의 실행은 [운영 안내](../operations.md)로 별도 확인하고 기존 저장된 VM 결과와 혼동하지 않는다.

## 승인 전용 VM에서 현재 상태 확인

복구 콘솔과 스냅샷이 있고 사용 권한이 확인된 전용 VM에서만 실행한다. 앱·역할·일정이 아직 준비되지 않았다면 [설치 및 복구 절차](../progress.md#전용-실습-vm-실행-및-b4-2-인계)와 [키 파일·앱 기동 명령](../evidence/verification.md#공식-키-파일을-사용한-앱-실행)을 사용한다. 준비할 수 없으면 위 저장 기록 경로로 진행한다.

1. VM의 두 번째 콘솔에서 아래 명령으로 리슨과 설정을 조회한다. PID는 현재 실행을 기준으로 읽는다. 시연 중 SSH·방화벽 설정을 고치거나 일부러 서비스를 끄지 않는다.

   ```bash
   sudo -n ss -4 -H -ltnp 'sport = :15034'
   stat -c '%U:%G %a %n' /srv/agent-app/bin/monitor.sh
   sudo -n crontab -u agent-admin -l
   ```

2. 앱이 실행 중이고 일정을 확인했으면 UTC 시각, 줄 수, 최신 표본을 기록한다. 수동 관제 실행을 하지 않은 상태에서 약 1분 뒤 다시 확인한다. 필요하면 2분까지 관측한다.

   ```bash
   date -u -Is
   sudo -n -u agent-admin wc -l /var/log/agent-app/monitor.log
   sudo -n -u agent-admin tail -n 3 /var/log/agent-app/monitor.log
   sudo -n journalctl -u cron --since '2 minutes ago' --no-pager
   ```

3. 같은 시간대의 `agent-admin` cron 실행과 새 표본이 모두 있는지 대조한다. 회전한 경우 최신 시각을 활성 파일과 존재하는 `.1`에서 확인한다. 포트·로그·권한이 맞지 않거나 발표 시간에 새 표본이 없으면 현재 실행은 미확인으로 두고 저장 기록을 제시한다.

## B4-2에 넘길 기록

실행 커밋, 환경과 시간대, 리슨 주소·PID, cron 계정과 일정, 로그 경로 및 회전분을 함께 전달한다. 실제 기록은 [B4-2 인계 및 남은 확인](../progress.md#b4-2-인계-및-남은-확인)에서 이어 본다.
