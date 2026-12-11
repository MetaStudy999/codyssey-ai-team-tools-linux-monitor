# B4-1 제공 애플리케이션 자료

[제6장 상세 따라하기](../docs/CH06-APPLICATION-RUNTIME.md) | [전체 목차](../README.md)

## 원본 파일 등록 위치

- 대상 경로: `assets/agent-app.zip`
- 등록 상태: 원본 ZIP의 바이너리 업로드 대기 중. 이 문서는 실제 첨부 ZIP의 검사 결과이며, ZIP 자체가 저장되었다는 뜻은 아니다.
- 원본 파일은 재압축하거나 수정하지 않고 그대로 보존한다.
- 교육기관 제공 자료이므로 공개 저장소에 재배포할 권한을 확인하고 등록한다.

## 원본 ZIP 검사 결과

| 항목 | 결과 |
|---|---|
| 이름 | agent-app.zip |
| 크기 | 13,847,175 bytes |
| CRC 검사 | 정상 |
| SHA-256 | b0489f1035369b4a8785cd84f2f0ff99f2b04f76d4caa1eca07229abb48a7732 |
| 내부 항목 | 4개 |

| ZIP 내부 경로 | 크기(bytes) | 실제 파일 종류 |
|---|---:|---|
| agent-app-linux-x86 | 6,498,144 | Linux ELF64 x86-64, PyInstaller(Python 3.10 내장) |
| agent-app-linux-arm64 | 7,537,848 | Linux ELF64 AArch64, PyInstaller(Python 3.12 내장) |
| __MACOSX/._agent-app-linux-x86 | 354 | macOS 메타데이터 |
| __MACOSX/._agent-app-linux-arm64 | 219 | macOS 메타데이터 |

## 실행 파일 SHA-256

```text
cdbae8c066e734916b7cd25dc9e651818acf63b2e6817125ede5e85a4de0ff5a  agent-app-linux-x86
b3bf0b29fd06fcb932e6cf42ae14bcefd40ef73ea979d54411ed9265616785a6  agent-app-linux-arm64
```

두 실행 파일의 PyInstaller 내장 코드에서 Boot Sequence, Agent READY, 환경 변수 검사, ResourceStressor 관련 코드 및 문자열을 확인했다. 실제 실행이나 자원 부하량은 검증하지 않았다. 기존 운영 환경에서는 실행하지 말고 전용 실습 머신에서만 실행한다.

## 원본 파일 등록 및 확인

GitHub의 assets 폴더에서 Add file → Upload files로 원본 ZIP을 업로드하고 main 브랜치에 커밋한다. 교육기관의 재배포 허가가 있을 때만 진행한다.

원본 ZIP을 등록한 뒤 로컬 Git 저장소를 갱신하고, 저장소 루트에서 다음을 실행한다.

```bash
printf '%s  %s\n' 'b0489f1035369b4a8785cd84f2f0ff99f2b04f76d4caa1eca07229abb48a7732' assets/agent-app.zip | sha256sum -c -
unzip -t assets/agent-app.zip
```

해시 검사와 CRC 검사에 성공하면 검사한 원본과 동일한 파일이다. 등록이 확인된 뒤 이 문서의 등록 상태를 갱신한다. 이후 설치와 실행은 제6장에 따라 진행한다.
