# B4-1 제5장. 디렉터리와 접근 제어

> 교안 V1.0 · 공식 원문 기준. 실습 권장안과 실제 결과를 구분한다.

[제4장](04-users-and-groups.md) · [원문](../mission.md) · [제5장 실습](../labs/05-directory-and-access-control.md)

## 학습 목표
- AGENT_HOME 및 공식 디렉터리의 역할과 그룹을 설명한다.
- 소유권·모드·setgid·ACL의 차이를 설명한다.
- 세 계정으로 공유 및 제한 영역의 실제 읽기/쓰기 정책을 검증한다.

준비: 제1~4장, 전용 격리 Linux, 일반 계정 및 복구 조건.

## 5.1 AGENT_HOME 및 upload_files/api_keys/로그 디렉터리

공식 원문 4.2.3~4.2.4의 디렉터리 정책이다. AGENT_HOME의 실제 절대경로는 선택 가능하다. 본 실습은 기존 사용자 홈 접근 정책을 변경하지 않기 위해 /srv/agent-app을 신규 전용 경로로 선택한다. 원문에 제시한 /home/agent-admin/agent-app은 예시이다.

| 경로 | 그룹 | 업무 |
|---|---|---|
| $AGENT_HOME/upload_files | agent-common | 세 계정의 공유 읽기/쓰기 |
| $AGENT_HOME/api_keys | agent-core | admin/dev만 읽기/쓰기 |
| /var/log/agent-app | agent-core | admin/dev만 읽기/쓰기 |

Root는 운영체제 최고 관리자이므로 일반 사용자 권한 시험의 예외이다. 관리용 상위 경로의 탐색 권한도 필요하다. agent-test가 AGENT_HOME을 통과해 upload_files에 접근할 수 있지만 api_keys에는 접근하지 못해야 한다.

```text
/srv/agent-app          agent-admin:agent-common 2750
├── upload_files       agent-admin:agent-common 2770
└── api_keys           agent-admin:agent-core   2770
/var/log/agent-app      agent-admin:agent-core   2770
```

공식 과제는 그룹 읽기/쓰기를 요구한다. 위 소유자·모드 수치는 이를 만족시키기 위한 설계 선택이다. 실제 앱과 monitor.sh의 소유/실행 정책은 제6~7장에 이어서 적용한다.

## 5.2 소유자·그룹·모드·ACL의 차이

| 개념 | 의미 |
|---|---|
| chown | 소유자 및 그룹 변경 |
| chmod | 기본 사용자/그룹/기타 권한 변경 |
| r/w/x | 읽기(4), 쓰기(2), 실행 또는 디렉터리 통과(1) |
| setgid(2000) | 새 파일/디렉터리가 부모 디렉터리의 그룹을 상속 |
| ACL(Access Control List) | 기본 모드 외 세밀한 접근 권한과 기본 상속 규칙 |

파일의 x는 실행, 디렉터리의 x는 경로 통과다. 2770은 setgid + 소유자 rwx + 그룹 rwx + 기타 권한 없음이다. 2750은 그룹에 읽기·통과를 허용하되 쓰기는 금지한다. setgid만으로 새 파일의 그룹 쓰기까지 보장하지 않는다. 생성 모드와 umask, 기본 ACL(Default ACL), ACL mask(유효 권한 상한)를 함께 확인한다. 기본 ACL도 프로그램이 명시적으로 0600을 요청하면 그룹 쓰기를 강제하지 못한다. 실제 앱의 키·로그 생성 권한은 후속 장에서 검증한다.

## 5.3 공유/보안 영역 R/W 및 테스트 계정 차단 검증

```mermaid
flowchart LR
 A[admin과 dev] --> B[common 공유 R/W]
 T[test] --> B
 A --> C[core 키와 로그 R/W]
 T -. 접근 거부 .-> C
```

R/W는 읽기/쓰기(Read/Write)이다. ls -ld 또는 stat은 모드와 그룹을 보여주고 getfacl은 ACL과 유효 권한을 보여준다. 표시만으로 충분하지 않으므로 가상 파일을 실제 계정으로 읽고 쓰는 시험을 한다. 다른 사용자의 테스트 파일 읽기/쓰기와 새로운 파일 생성 가능 여부를 구분한다. 접근 실패가 권한 문제인지 경로·사용자 전환 실패인지 확인한다. 실제 키의 내용을 출력하지 않는다.

E03은 그룹 구성, E14는 제한 영역의 최소 권한 이유, E11은 이후 monitor.sh의 agent-dev 소유·agent-core 그룹·750 및 agent-admin 실행과 연결한다. 이 장의 디렉터리 시험만으로 cron 실행까지 검증했다고 판단하지 않는다.

## 평가 연결

[B4-1-E03](../evaluation/EVALUATION_GUIDE.md#b4-1-e03) · [B4-1-E11](../evaluation/EVALUATION_GUIDE.md#b4-1-e11) · [B4-1-E14](../evaluation/EVALUATION_GUIDE.md#b4-1-e14)

[추적표](../evaluation/traceability.md). 실제 증거 확보 후 갱신한다. 현재 NOT_VERIFIED.

## 이해 확인

1. setgid만으로 쓰기 권한을 보장하는가? — 아니다. 생성 모드와 기본 ACL 및 mask를 확인한다.
2. 디렉터리 x의 의미는? — 경로를 통과하고 알려진 항목에 접근할 수 있는 권한이다.
3. 왜 test를 core에서 제외하는가? — 키와 로그의 업무상 불필요한 접근을 차단한다.
4. stat만으로 접근 시험이 완료되는가? — 아니다. 실제 계정의 읽기/쓰기 결과가 필요하다.

## 다음 장

제6장. 제공 앱 실행 및 부트 점검. 실제 환경의 선행 조건을 확인한 후 진행한다.
