# B4-1 제9장. 로그 누적 및 용량 관리

> 교안 V1.0 · 공식 원문 4.4.6~4.4.7. Bash 독립 시험 8/8 PASS. 실제 VM은 NOT_VERIFIED.

[제8장](08-resource-metrics-and-thresholds.md) · [미션 원문](../mission.md) · [실습](../labs/09-log-append-and-rotation.md)

## 학습 목표

- 공식 로그 형식과 누적 기록을 설명한다.
- 크기·보존 개수의 경계를 시험한다.
- 권한·잠금·회전 실패 시 운영 대응을 설명한다.

## 9.1 시간·PID·자원 수치 로그 형식

공식 경로는 /var/log/agent-app/monitor.log이며 형식은 다음과 같다.

```text
[YYYY-MM-DD HH:MM:SS] PID:... CPU:..% MEM:..% DISK_USED:..%
```

PID(프로세스 식별번호), CPU(중앙처리장치), MEM(메모리), DISK_USED(루트 디스크 사용률)를 기록한다. 제7장 정상 상태 확인과 제8장 측정 결과를 연결한다. VM의 시간대를 별도로 기록한다. 값이 없으면 가짜 0을 기록하지 않는다. 경고는 콘솔로 구분한다.

## 9.2 리다이렉션 >와 >>의 차이

리다이렉션(Redirection)은 명령 출력을 파일로 보낸다. >는 파일을 새로 쓰므로 기존 내용을 지우고, >>는 끝에 추가한다. 반복 관제에는 >>가 필요하다. 회전(Rotation)은 기존 로그를 보관 파일로 이동하고 새 로그를 만드는 과정이다.

## 9.3 monitor.log 권한·누적·10MB/10개 회전 검증

공식 요구는 최대 10MB/10개다. 예제는 10MiB=10,485,760바이트, 현재 포함 총 10개(현재+.1~.9)를 선택한다. 단위 정의는 평가자와 확인한다. 새 줄 포함 크기가 한도를 초과할 때만 회전하며 한도와 같으면 유지한다. 단일 줄 초과는 거부한다.

```mermaid
flowchart LR
 A[측정 결과] --> B[flock 잠금]
 B --> C{새 줄 포함 크기 초과}
 C -->|아니오| D[로그 추가]
 C -->|예| E[회전]
 E --> D
```

flock은 같은 잠금을 사용하는 기록자끼리의 동시 변경을 막는다. 잠금 파일은 보존 개수에 포함하지 않는다. 제5장 agent-core 그룹 및 setgid/ACL 정책을 유지하고 agent-admin 실행 권한을 실제 stat/getfacl로 확인한다. 새 파일 umask는 007이다.

## 9.4 로그 급증 대응과 운영상 한계

디스크 여유, 권한, 잠금·회전 오류를 확인한다. 운영 로그를 무조건 삭제하지 않는다. 예제는 새 전용 디렉터리와 고정 보존 정책을 전제로 하며 기존 초과 크기 보관본, 외부 기록자, 링크 교체 경쟁, 회전 중 실패 복구는 보장하지 않는다. 운영에서는 logrotate, 용량 경보, 수집 제한, 파일시스템 할당량 및 복구 정책을 검토한다. Nginx 등으로 변경 시 실제 프로세스·포트·로그·임계값을 재설계한다. cron은 제10장이다.

## 평가 연결

[B4-1-E06](../evaluation/EVALUATION_GUIDE.md#b4-1-e06) · [B4-1-E08](../evaluation/EVALUATION_GUIDE.md#b4-1-e08) · [B4-1-E10](../evaluation/EVALUATION_GUIDE.md#b4-1-e10) · [B4-1-E12](../evaluation/EVALUATION_GUIDE.md#b4-1-e12) · [B4-1-E16](../evaluation/EVALUATION_GUIDE.md#b4-1-e16) · [B4-1-E17](../evaluation/EVALUATION_GUIDE.md#b4-1-e17) · [B4-1-E19](../evaluation/EVALUATION_GUIDE.md#b4-1-e19). [추적표](../evaluation/traceability.md) 유지.

## 이해 확인

1. >>의 의미는? — 기존 기록 끝에 추가한다.
2. 한도와 같으면? — 초과가 아니므로 회전하지 않는다.
3. 잠금 목적은? — 동시 기록·회전 충돌 방지다.
4. 실제 운영 권한까지 검증했는가? — 아니다.

## 다음 장

제10장. cron 자동 실행과 운영 검증.
