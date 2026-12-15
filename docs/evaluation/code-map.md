# B4-1 평가·소스코드·교안·발표 연결 지도

문항 원문은 [criteria.md](criteria.md), 상세 요구사항·시험·근거는 [traceability.md](traceability.md)를 기준으로 한다. 아래 ID는 내부 추적 번호이며 새로운 평가항목이나 공식 배점이 아니다.
함수 설명은 [설계 및 함수 지도](../architecture/design.md#3-함수-책임입출력-표준), 발표는 [기존 10장](../presentation/slides.md), 직접 수행은 [rehearsal.md](rehearsal.md)를 연결한다.

| EVAL-ID | 핵심 기능·설명 | 관련 장(교안/실습) | 발표 슬라이드 | 근거/재현 |
|---|---|---|---|---|
| E01 | SSH 20022·Root 거부 (설정/VM) | 3 | 02/05 | [E01](reproduction.md#b4-1-e01) |
| E02 | firewall_state 및 실제 UFW 규칙 | 3 | 02/05 | [E02](reproduction.md#b4-1-e02) |
| E03 | 역할별 계정·그룹·ACL | 4/5 | 02/03 | [E03](reproduction.md#b4-1-e03) |
| E04 | start-agent.sh·app_path | 6 | 05/07 | [E04](reproduction.md#b4-1-e04) |
| E05 | find_app_pids·find_listener_pid·main | 7/10 | 04/06 | [E05](reproduction.md#b4-1-e05) |
| E06 | append_log·main | 8/9 | 04/05 | [E06](reproduction.md#b4-1-e06) |
| E07 | agent-admin.crontab | 10 | 05/06 | [E07](reproduction.md#b4-1-e07) |
| E08 | append_log의 회전/개수 | 9 | 04/06 | [E08](reproduction.md#b4-1-e08) |
| E09 | find_app_pids·find_listener_pid | 7 | 02/04 | [E09](reproduction.md#b4-1-e09) |
| E10 | cpu_sample·cpu_percent·mem_percent·disk_percent·main | 8/9 | 04 | [E10](reproduction.md#b4-1-e10) |
| E11 | main의 실행 계정·권한 | 4/5/7/10 | 02/03 | [E11](reproduction.md#b4-1-e11) |
| E12 | append_log의 flock·회전 | 9 | 04/06 | [E12](reproduction.md#b4-1-e12) |
| E13 | SSH 정책·위협 모델 | 3 | 02 | [E13](reproduction.md#b4-1-e13) |
| E14 | start-agent.sh·키/로그 ACL | 4/5 | 02/07 | [E14](reproduction.md#b4-1-e14) |
| E15 | firewall_state·warn_if_over | 7/8 | 04/05 | [E15](reproduction.md#b4-1-e15) |
| E16 | append_log의 누적 쓰기 | 9 | 04 | [E16](reproduction.md#b4-1-e16) |
| E17 | app_path·포트·임계값의 확장 설계 | 7/8/9/12 | 08/10 | [E17](reproduction.md#b4-1-e17) |
| E18 | find_listener_pid·main의 실패 경로 | 3/6/7 | 04/10 | [E18](reproduction.md#b4-1-e18) |
| E19 | disk_percent·append_log·운영 대응 | 9/11/12 | 04/10 | [E19](reproduction.md#b4-1-e19) |

실행 링크: [관제](../../bin/monitor.sh), [앱 실행](../../bin/start-agent.sh), [자동 일정](../../deploy/agent-admin.crontab), [전용 VM 시험](../../tests/monitor-vm.sh), [학습 12장 바로가기](../../README.md#13-장별-따라하기).
E01~E08의 기존 검증은 당시 격리·전용 VM 범위다. E09~E19는 기술 자료가 있으나 사용자의 설명·시연과 공식 채점은 NOT_VERIFIED다.
