# B4-1 제4장. 역할 기반 사용자·그룹 구성

> 교안 V1.0 · 공식 원문 기준. 실제 사용자 환경 미검증.

[제3장](03-ssh-and-firewall.md) · [원문](../mission.md) · [제4장 실습](../labs/04-users-and-groups.md)

## 학습 목표
- UID와 GID, 기본 그룹과 보조 그룹을 구분한다.
- 공식 계정 3개와 그룹 2개를 안전하게 구성한다.
- id와 getent로 소속을 검증하고 최소 권한의 근거를 설명한다.

준비: 제1~3장, 전용 격리 Linux, 일반 계정 및 복구 조건.

## 4.1 Linux UID/GID와 최소 권한

사용자 식별번호(User ID, UID)는 사용자를, 그룹 식별번호(Group ID, GID)는 그룹을 구분한다. Linux는 이름을 숫자 식별자로 연결해 접근 권한을 판단한다. 기본 그룹은 파일 생성 등에 쓰이며 보조 그룹은 추가 접근 권한을 제공한다. UID 0은 Root 최고 관리자다. 최소 권한(Least Privilege)은 업무에 필요한 권한만 부여하는 원칙이다.

| 계정 | 공식 역할 | agent-common | agent-core |
|---|---|---|---|
| agent-admin | 운영 및 cron 실행 | O | O |
| agent-dev | monitor.sh 작성·운영 | O | O |
| agent-test | 품질 보증·시험 | O | X |

공식 원문 4.2.1~4.2.2를 따른다. 이름에 admin이 포함된다고 sudo 권한을 자동 부여하는 것은 아니다. 실제 디렉터리 권한과 ACL은 제5장, 스크립트 750 권한은 제7장에서 확인한다.

## 4.2 agent-admin/dev/test 및 agent-common/core 생성

```mermaid
flowchart LR
 A[agent-admin] --> C[agent-common]
 B[agent-dev] --> C
 T[agent-test] --> C
 A --> D[agent-core]
 B --> D
 C --> U[공유 upload_files]
 D --> K[키와 로그 제한 영역]
```

groupadd는 새 그룹을, useradd는 새 계정을 만들며 usermod -aG는 보조 그룹을 추가한다. -a 없이 -G를 사용하면 기존 보조 그룹을 교체할 수 있으므로 주의한다. 기존 같은 이름의 계정이 있다면 소유·그룹·홈 경로를 확인하고 충돌 시 중단한다. 자동으로 기존 계정을 삭제하거나 권한을 초기화하지 않는다. 본 장은 로그인 암호·SSH 키·sudo 권한을 설정하지 않는다.

## 4.3 id를 통한 그룹·역할 확인

id USER는 UID/GID와 그룹 목록을, id -nG USER는 그룹 이름을 보여준다. getent는 시스템 계정 데이터베이스를 조회한다. group의 멤버 필드만으로 기본 그룹까지 완전하게 판단할 수 없으므로 id를 함께 사용한다. 이미 열린 로그인 세션은 그룹 변경을 반영하지 않을 수 있어 새 세션을 열어 확인한다.

E03은 계정·그룹 실제 구성, E11은 dev 소유와 admin 실행 관계, E14는 core 제한 이유를 확인한다. 그룹 소속의 성공이 파일 읽기·쓰기 성공을 자동으로 증명하지는 않는다. 제5장 접근 시험과 연결한다.

## 평가 연결

[B4-1-E03](../evaluation/EVALUATION_GUIDE.md#b4-1-e03) · [B4-1-E11](../evaluation/EVALUATION_GUIDE.md#b4-1-e11) · [B4-1-E14](../evaluation/EVALUATION_GUIDE.md#b4-1-e14)

[추적표](../evaluation/traceability.md). 실제 증거를 확보한 이후 갱신한다. 현재 NOT_VERIFIED.

## 이해 확인

1. UID와 GID의 차이는? — 사용자와 그룹을 구별하는 숫자다.
2. agent-test는 core 소속인가? — 아니다. common만 공식 역할 그룹이다.
3. -aG에서 -a의 의미는? — 기존 보조 그룹을 보존하며 추가한다.
4. 그룹 소속 확인으로 ACL 검증도 끝났는가? — 아니다. 제5장에서 실제 접근 성공·거부를 확인한다.

## 다음 장

제5장. 디렉터리와 접근 제어. 실제 사용자 환경의 선행 조건 확인 후 진행한다.
