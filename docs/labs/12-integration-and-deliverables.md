# B4-1 제12장 실습. 통합 검증 및 제출 자료 정리

> 기존 관제 통합 분기 재시험 6/6 PASS. 실제 사용자 환경 및 최종 평가 NOT_VERIFIED.

[교안](../chapters/12-integration-and-deliverables.md) · [평가 안내](../evaluation/EVALUATION_GUIDE.md)

## 실습 12.1 — 제출물 증거 목록 작성

제1~11장 실제 기록을 모아 다음 양식을 복사한다. 값은 사용자 환경에서 확인하여 채우며 빈 항목은 미검증으로 둔다.

```markdown
# 요구사항 수행 내역서
- 환경 / 날짜 / Git 커밋:
- 변경 전 상태 및 복구 방법:
- 증거 1 SSH:
- 증거 2 방화벽:
- 증거 3 계정/그룹:
- 증거 4 디렉터리/ACL:
- 증거 5 Boot Sequence / READY:
- 증거 6 monitor.sh 실제 출력:
- 증거 7 monitor.log 최근 기록:
- 증거 8 crontab 및 자동 기록:
- 실패 및 조치 / 미확인 항목:
```

실제 화면 및 명령 출력은 비밀을 가리고 원본 경로·실행 시각과 연결한다.

## 실습 12.2 — 기존 코드의 재시험

새 임시 폴더를 만든 뒤 [제10장 실습](10-cron-and-operational-verification.md)의 health.sh, resources.sh, log_writer.sh, monitor.sh, test_monitor_integration.sh 생성 블록을 그대로 복사한다. 기존 VM 파일은 덮어쓰지 않는다.

```bash
bash --version
bash -n monitor.sh
bash test_monitor_integration.sh
sha256sum health.sh resources.sh log_writer.sh monitor.sh test_monitor_integration.sh
```

실제 격리 시험(2026-12-12, Bash 5.2.37): 6/6 PASS. 누적 2회, 방화벽 경고 후 기록, 포트 실패, 프로세스 실패, 수집 실패, 기록 실패. 앞 장과 동일한 코드를 재실행했다.
- health.sh: 51c69545420acf5f8cee118c0e4ca7a0a5d35864feb59432680985fe16bd3af5
- resources.sh: 65fb3833c650f907d1a4d0e25aa297080959a0bce0caeea38ef80009524f947d
- log_writer.sh: fd4cd581f694a2e4ed7bf3cf5659e0c488b6856770375e90d2972a68cadca251
- monitor.sh: 42854c70fbf775dbc34c70f1caf8050573233f5621439dce214cc3b161ea2384
- test_monitor_integration.sh: 47f3aa38e7c0825d93e6209158852bdbc4ff84ecea0be3c096ab99e069a4e157

## 실습 12.3 — 실제 VM 증거 및 설명

제3~10장 실제 실습이 완료된 경우에만 해당 장의 읽기 전용 확인 명령을 수행한다. 운영 호스트에서는 설정 변경을 하지 않는다. 실제 앱과 cron 동작을 관측하고 수동 실행과 자동 실행을 구분한다. Nginx 전환 및 디스크 급증 대응은 기술 설명으로 준비한다.

## 실습 12.4 — 복구·인계·제출 전 확인

- [ ] 공식 증거 8종 모두 실제 출처·시각과 연결
- [ ] monitor.sh 및 보조 파일 실행 방법과 권한 확인
- [ ] 평가 질의·설명·근거·재현을 직접 설명
- [ ] 원본 증거 보존 및 전용 VM 복구 확인
- [ ] 4-2에 필요한 관제 자료 인계 계획

실제 환경·증거·보고서 제출·사용자 숙달: NOT_VERIFIED. 제12장 이후 추가 장을 작성하지 않는다.
