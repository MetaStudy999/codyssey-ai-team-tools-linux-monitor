# B4-1 통합 개선 로드맵 (KP01~KP10)

기준: 2026-12-16, 기존 개발 브랜치의 543b5d87959b5e8393d955706219f5fa8ca74c2d.
공식 12장·19문항·필수 11개, 제공 앱·기존 자료·운영 로그를 보존한다.
이 계획의 KP 번호는 기존 미션 01~10 진행 단계와 별개인 개선 작업 ID다.

| 단계 | 목표 및 결과 | 상태 |
|---|---|---|
| KP01 | [통합 설계와 함수 책임](docs/architecture/design.md) 확정, 공식 제약 유지 | DONE (문서) |
| KP02 | 기존 실행 경로·backup 보존, config·시험·운영 안내의 역할 분리 | DONE (저장소) |
| KP03 | 관제/런처 핵심 로직 변경 없이 한글 설명과 함수 지도 보완 | DONE (코드 주석·문서) |
| KP04 | [설정 예시](config/mission.env.example) 및 읽기 전용 사전 점검, 불일치 거부 시험 | DONE (도구·격리 시험); 실제 운영 적용 미확인 |
| KP05 | [통합 운영 절차](docs/operations.md)와 기존 일정을 보존한 선택 진단 도구 | DONE (도구·문서); 사용자 VM 설치 NOT_VERIFIED |
| KP06 | 경고/오류 별도 시스템 로그 전달, 기존 종료 코드 보존, 권한·복구 안내 | DONE (모의 및 실제 GitHub 호스팅 Ubuntu journal 시험); 사용자 VM 전달 NOT_VERIFIED |
| KP07 | 기존 8건·신규 6건 시험과 Bash 문법 검사, 읽기 전용 CI 구성 | DONE (격리 시험 및 [GitHub Actions 성공](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49580758108)) |
| KP08 | 기존 교안 12장/실습 12장 보존, 평가·함수·장별 지식 지도 | DONE (문서) |
| KP09 | [19문항 코드·발표 연결표](docs/evaluation/code-map.md), 발표 10장 보존 | DONE (문서); 사용자 설명·시연 NOT_VERIFIED |
| KP10 | 기존/신규 시험 16건 및 실제 journal 확인, 변경 범위와 최종 인수 절차 | 기술 검증 DONE ([main GitHub Actions](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49631987702)); 사용자 VM·직접 설명·공식 평가 NOT_VERIFIED |

## 변경하지 않는 공식 계약

- Bash 관제, 실행자 agent-admin, 관제 파일 agent-dev:agent-core 및 750.
- SSH 20022, 앱 TCP 15034, CPU/MEM/DISK 20/10/80 초과 경고.
- /var/log/agent-app/monitor.log의 형식·10,000,000바이트·최대 10개, 매분 cron.
- 앱/포트 비정상 종료 코드 1, 측정 오류 2; 경고는 기록을 계속한다.
- 자동 설치·정책 변경·배포·기존 로그 삭제·백업 이동은 이번 적용에서 제외한다.

## 제출 및 다음 작업

[제출용 수행 내역서](docs/submission/final-report.md) · [발표·평가 최종 점검](docs/submission/presentation-review.md). main 병합 및 16건 자동 시험을 마쳤으며 사용자 재현·평가가 남았다.

1. [최종 인수 및 발표 점검](docs/evaluation/final-handoff.md)을 사용하여 승인된 격리 VM에서 [실습·운영 절차](docs/operations.md)를 1회 재현한다.
2. 신규 선택 진단 도구의 실제 시스템 로그 전달은 [GitHub Actions #2](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/actions/runs/49628682047)에서 가상 관제 출력과 실제 logger/journal을 사용해 확인했다. 사용자 VM에서의 적용·전달은 별도로 확인한다. 기존 일정은 그대로 유지하며 자동 적용하지 않는다.
3. [19문항 리허설](docs/evaluation/rehearsal.md)로 E09~E19 설명·시연을 확인한 후 최종 사용자 인수를 기록한다.
4. 통계 report.sh와 시간 기반 압축·삭제는 공식 선택 과제다. 운영 정책과 실제 대상 경로의 별도 검증 전에는 제품 기능으로 추가하지 않는다.
