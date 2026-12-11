# B4-1 진행 관리

- 기준: 2026-12-12 문서 표준화 V1.3.0. [미션](mission.md) · [평가 원문](evaluation/criteria.md) · [추적표](evaluation/traceability.md) · [README](../README.md).
- 과거 14장 고정 조건 취소, 신규 12장으로 재설계. 공식 미션·평가 원문 및 백업 보존. 제공 ZIP 존재; 파일/앱 실행 미검증. 문서 완료와 실제 기능·학습자 이해도는 별개.

| 단계 | 상태 | 근거 |
|---|---|---|
| 01 미션 원문 분석 | DONE | 제공 원문 확보 |
| 02 공식 평가 분석 | DONE | 19개 원문·ID 유지 |
| 03 평가 대응 사전 설계 | DONE | 19개 답변·근거·재현·심화 초안, 실제 시험 미실시 |
| 04 학습 목차 검토 및 연결 | DONE | 현행 12장 및 문항별 연결 |
| 05 장별 따라하기 교안 | COMPLETE | 현행 12장 중 제1~12장 작성 완료 (12/12); 기존 자료 유지 |
| 06 장별 실습 및 개발 | IN_PROGRESS | 실습 문서 12/12 작성 완료; 기존 관제 통합 분기 재시험 6/6 PASS; 실제 인수 NOT_VERIFIED |
| 07 실제 검증 및 근거 확보 | NOT_VERIFIED | 시험 0건 |
| 08 평가 대응 자료 최종 완성 | IN_PROGRESS | DRAFTED 19/19, 실제 증거·시연 미확인 |
| 09 발표 및 포트폴리오 제작 | TODO | 미작성 |
| 10 독립 모의 평가 및 최종 인수 | TODO | 사용자 수행 미실시 |

## 문서 표준화
초기 표준화 6종 반영 후 사용자 요청에 따라 AGENTS/README_TEMPLATE/README/mission-profile/progress 5종 갱신. 추적표·공식 원문·백업 유지. 구현·배포·실습은 이번 범위 아님. 다음 작업은 승인된 장별 교안 또는 요청 범위만 수행한다.

## 이전 이력
[표준화 전 진행 기록](https://github.com/MetaStudy999/codyssey-ai-team-tools-linux-monitor/blob/654b8d08c96e9ced1a44a528450f2635836d1b8a/docs/progress.md). [기존 자료](../backup/).

## 평가 우선 적용
[평가 현장 안내](evaluation/EVALUATION_GUIDE.md) · [추적표](evaluation/traceability.md). 사전 설계 19/19, DRAFTED 19/19, 실제 VERIFIED/REPRODUCED/REHEARSED/READY 각 0/19. 문서 범위만 변경했다. 다음 작업은 장별 교안·실습에서 해당 평가 자료를 보완한다.

## 현행 제1장 작성 기록

- [교안](chapters/01-mission-and-operations.md) · [실습](labs/01-mission-and-operations.md): 문서 작성 완료.
- 관련 기초 평가 ID: B4-1-E01, B4-1-E02, B4-1-E03, B4-1-E04, B4-1-E05, B4-1-E06, B4-1-E07, B4-1-E08, B4-1-E13, B4-1-E14, B4-1-E15, B4-1-E16. 기존 추적표 및 공식 원문 유지.
- 실제 명령 실행·미션 구현·시험 증거·학습자 숙달: NOT_VERIFIED. 다음: 제2장. 격리 Ubuntu 실습 환경 구축.

## 현행 제2장 작성 기록

- [교안](chapters/02-isolated-ubuntu-environment.md) · [실습](labs/02-isolated-ubuntu-environment.md): 작성 완료.
- 관련 기초·준비 평가 ID: B4-1-E01, B4-1-E02, B4-1-E04, B4-1-E05, B4-1-E07, B4-1-E11, B4-1-E13, B4-1-E18. 기존 추적표 및 공식 원문 유지.
- 실제 환경 설정·앱 실행·증거·학습자 숙달: NOT_VERIFIED. 다음: 제3장. SSH 보안과 방화벽 구성.

## 현행 제3장 작성 기록

- [교안](chapters/03-ssh-and-firewall.md) · [실습](labs/03-ssh-and-firewall.md): 작성 완료.
- 관련 평가 ID: B4-1-E01, B4-1-E02, B4-1-E13, B4-1-E18. 원문 및 추적표 유지.
- 실제 설정·실행·검증 증거·학습자 숙달: NOT_VERIFIED. 다음: 제4장. 역할 기반 사용자·그룹 구성.

## 현행 제4장 작성 기록

- [교안](chapters/04-users-and-groups.md) · [실습](labs/04-users-and-groups.md): 작성 완료.
- 관련 평가 ID: B4-1-E03, B4-1-E11, B4-1-E14. 원문·추적표 보존.
- 실제 사용자 환경 및 평가 증거 NOT_VERIFIED. 다음: 제5장. 디렉터리와 접근 제어.

## 현행 제5장 작성 기록

- [교안](chapters/05-directory-and-access-control.md) · [실습](labs/05-directory-and-access-control.md): 작성 완료.
- 관련 평가 ID: B4-1-E03, B4-1-E11, B4-1-E14. 원문·추적표 보존.
- 실제 사용자 환경 및 평가 증거 NOT_VERIFIED. 다음: 제6장. 제공 앱 실행 및 부트 점검.

## 현행 제6장 작성 기록

- [교안](chapters/06-agent-boot-check.md) · [실습](labs/06-agent-boot-check.md): 작성 완료.
- 관련 평가 ID: B4-1-E04, B4-1-E18. 원문·추적표 유지.
- 사용자 VM 실행 및 실제 증거 NOT_VERIFIED. 다음: 제7장. Bash 관제 스크립트와 정상 동작 확인.

## 현행 제7장 작성 기록

- [교안](chapters/07-bash-health-check.md) · [실습](labs/07-bash-health-check.md): 작성 완료.
- 관련 평가 ID: B4-1-E05, B4-1-E09, B4-1-E11, B4-1-E15, B4-1-E17, B4-1-E18. 원문·추적표 유지.
- 격리 Bash 분기 시험 4/4 PASS. 사용자 VM 및 평가 근거 NOT_VERIFIED. 다음: 제8장. CPU·메모리·디스크 측정과 임계값.

## 현행 제8장 작성 기록

- [교안](chapters/08-resource-metrics-and-thresholds.md) · [실습](labs/08-resource-metrics-and-thresholds.md): 작성 완료.
- Bash 독립 시험 8/8 PASS. 평가 ID: B4-1-E06, B4-1-E10, B4-1-E15, B4-1-E17. 공식 추적표 유지.
- 실제 사용자 환경 및 평가 증거 NOT_VERIFIED. 다음: 제9장. 로그 누적 및 용량 관리.

## 현행 제9장 작성 기록

- [교안](chapters/09-log-append-and-rotation.md) · [실습](labs/09-log-append-and-rotation.md): 작성 완료.
- 독립 시험 8/8 PASS, 실제 VM/통합·사용자 숙달 NOT_VERIFIED.
- 평가 ID: B4-1-E06, B4-1-E08, B4-1-E10, B4-1-E12, B4-1-E16, B4-1-E17, B4-1-E19. 공식 원문·추적표 유지. 다음: 제10장. cron 자동 실행과 운영 검증.

## 현행 제10장 작성 기록

- [교안](chapters/10-cron-and-operational-verification.md) · [실습](labs/10-cron-and-operational-verification.md): 작성 완료.
- 통합 모의 분기 6/6 PASS, E05/E07/E11 연결. 실제 cron·권한·사용자 숙달 NOT_VERIFIED.
- 다음: 제11장. 선택 과제: 통계 및 시간 기반 로그 보존.

## 현행 제11장 작성 기록

- [교안](chapters/11-optional-statistics-and-retention.md) · [실습](labs/11-optional-statistics-and-retention.md): 작성 완료.
- 선택 시험 7/7 PASS. E19 보충 연결, 활성 로그 제외 설계 및 운영 적용 한계 기록. 사용자 환경 NOT_VERIFIED.
- 다음: 제12장. 통합 검증 및 제출 자료 정리.

## 현행 제12장 작성 기록

- [교안](chapters/12-integration-and-deliverables.md) · [실습](labs/12-integration-and-deliverables.md): 작성 완료. 전체 12/12장 완료.
- 기존 관제 통합 분기 재시험 6/6 PASS. 평가 연결 B4-1-E17, B4-1-E19. 실제 제출·사용자 숙달 NOT_VERIFIED.
- 다음: 실제 검증 및 근거 확보(07). 추가 장을 작성하지 않는다.
