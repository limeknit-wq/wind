> **FC(설계사) 모듈 작업 시**: `module-100-fc/CLAUDE.md` 를 먼저 읽을 것. 아래 관리자 화면(MegaNet 복제) 워크플로우와 분리됨.

이 프로젝트는 윈도우에서 사용하는 프로그램인 Meganet이란 프로그램을 그대로 구현하는 프로젝트다.
Meganet을 개발한 업체로부터 덤프파일을 받아서 데이터와 테이블은 완벽하게 복구했다.
나머지 비지니스 로직을 복구중이다.
fiddler를 이용해서 request, response 정보를 이용해 복구할것이다.
아직 POST 요청은 할 단계가 아님

## 프로젝트 경로 및 환경

백엔드 디렉토리 /Users/kimkinam/Desktop/megalife/megalife-back
프론트 디렉토리 /Users/kimkinam/Desktop/megalife/megalife-front
정리표 https://docs.google.com/spreadsheets/d/16NGnFFJA8-lKPD0CCHaFNbBeeTYlTewtTq5xwRmO37Y/edit?usp=sharing
- Google Sheets API 수정 가능
  - GCP 프로젝트 `subway-schedule-476a7`의 서비스 계정 사용
  - 서비스 계정 이메일: `firebase-adminsdk-fbsvc@subway-schedule-476a7.iam.gserviceaccount.com`
  - 키 파일: `~/service-account.json`
  - 해당 서비스 계정이 이 스프레드시트에 편집자로 공유되어 있음
  - GCP 콘솔에서 Google Sheets API 사용 설정 완료
  - Python 라이브러리: `gspread` + `google-auth` (--break-system-packages로 설치됨)
서버 실행: `cd /Users/kimkinam/Desktop/megalife/megalife_back && ./gradlew :app:bootRun` (포트 8080)

### EC2 베타 서버
- **인스턴스**: `beta-ec2-v2` (i-044307de8350b8066)
- **Elastic IP**: `3.36.250.153` (eipalloc-02cf527abf16b7f24, 고정)
- **SSH**: `ssh -i /Users/kimkinam/Desktop/megalife/megalife_back/beta-ec2-keypair.pem ec2-user@3.36.250.153`
- **실행 중인 jar**: `/home/ec2-user/app-0.0.1.jar` (멀티모듈 `megaliferootback`, 101MB, `-Xms1g -Xmx5g`)
- **구 jar (미사용)**: `/home/ec2-user/app/app.jar` (구 프로젝트 `megalifeback`, 76MB, 3월 9일)
- **기타 인스턴스**: `beta-vector-db` (52.79.197.220), 무명 (15.164.96.64)

### 개발 시 핫 리로드 (서버 재시작 없이 코드 반영)
- Spring Boot DevTools가 설정되어 있음 (`app/build.gradle`에 `developmentOnly 'org.springframework.boot:spring-boot-devtools'`)
- `bootRun`은 처음 한 번만 실행 (서버 띄우기)
- 코드 수정 후에는 **`./gradlew classes`** 만 실행하면 DevTools가 변경된 class 파일을 감지해서 자동 재시작 (2~3초)
- `bootRun`을 매번 다시 할 필요 없음
- 포트 매핑: 프론트 5173↔백엔드 8080, 프론트 5174↔백엔드 8081 (자동 매핑, `src/api/client.ts`)

---

## 자율 작업 가이드 (이 파일만으로 작업 가능하도록)

이 CLAUDE.md를 읽는 것만으로 다음 클로드 세션이 자율적으로 작업할 수 있어야 한다.
작업의 핵심은 **MegaNet 원본 화면을 100% 동일하게 재현**하는 것이다.

### 참조 자료 위치 (fiddler/ 디렉토리)
```
fiddler/
├── 1_인사조직/       (HR/조직 관련 화면)
├── 2_계약관리/       (계약 관련 화면)
└── 3_통계관리/       (통계/마감 관련 화면)
```
각 화면 디렉토리에 3종 파일:
- **`.png` (스크린샷)**: MegaNet 원본 UI — **필터 종류/배치/옵션값/라벨**의 정답
- **`.txt` (필드목록)**: 해당 화면 데이터 테이블의 **컬럼 헤더** 정의 (탭 구분)
- **`.saz` (트래픽)**: 실제 HTTP 요청/응답 — **데이터 건수 검증**용

### 파일명 규칙
파일명이 곧 필터 조건: `[메뉴경로]_필터_[조직]_[날짜범위]_[보험사]_[기타필터].확장자`
예: `통계관리_마감현황(본사DATA)_업적총괄_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.png`

---

## 프론트엔드 화면 구현 작업 절차

**작업 대상**: 프론트 소스 `/Users/kimkinam/Desktop/megalife/megalife-front/src/pages/`

### 1단계: 스크린샷(.png) 기반 필터 검증/수정

스크린샷은 MegaNet 원본 UI의 정답이다. 프론트엔드 페이지의 필터가 스크린샷과 불일치하면 수정해야 한다.

**검증 항목**:
1. **필터 종류**: 스크린샷에 있는 필터가 프론트에도 있는지 (예: 조직, 보험사, 계약구분, 관리구분, 조회기간, 계약상태, 수납상태, 상품구분, 납입방법, 재직구분, 사번 등)
2. **필터 옵션값**: 라디오/셀렉트의 옵션이 스크린샷과 동일한지
   - 예: 보험사 라디오 → 스크린샷에 "전체/생보/손보" 3개 있으면 동일하게
   - 예: 관리구분 → 스크린샷에 "수금사원/모집사원" 있으면 동일하게
3. **필터 배치/순서**: FilterRow 안에서의 배치가 스크린샷과 일치하는지
4. **기본 선택값**: 스크린샷에서 선택되어 있는 기본값과 프론트의 기본 state가 일치하는지
5. **필터 라벨**: 스크린샷의 라벨명("·조직", "·보험사", "·조회기간" 등)과 프론트 라벨 일치 여부

**주의사항**:
- 필터 value는 반드시 DB 실제 저장값 사용 (한글: '장기','일반' / 영문코드 금지)
- 프론트 상수 파일: `/src/constants/options.ts` — 가능하면 여기서 공통 옵션 가져올 것
- 페이지별 하드코딩된 옵션이 스크린샷과 불일치하면 스크린샷 기준으로 수정

### 1-1단계: 프론트-백엔드 파라미터 동기화 (필수)

**현재 문제**: 프론트에서 스크린샷 기준으로 필터를 추가/수정했지만, 백엔드 컨트롤러/서비스가 해당 파라미터를 아직 안 받는 경우가 많다.
프론트에서 보내는 파라미터가 백엔드에서 무시되면 필터가 작동하지 않는다.

**프론트 필터 수정 시 반드시 함께 확인할 것**:
1. 프론트 API 호출부 확인: `src/api/` 해당 API 파일에서 어떤 파라미터를 보내는지 확인
2. 백엔드 컨트롤러 확인: 해당 엔드포인트의 `@RequestParam` 목록과 대조
3. **프론트가 보내는데 백엔드가 안 받는 파라미터** → 백엔드 컨트롤러 + 서비스 + Specification에 추가
4. 백엔드 수정 범위:
   - **Controller**: `@RequestParam` 파라미터 추가
   - **Service**: 파라미터를 Specification/쿼리에 전달
   - **Specification** (JPA): 해당 필터 조건 추가 (equals, contains, between 등)
   - **DTO/Response**: 필요시 응답 필드 추가

**파라미터 이름은 스크린샷 기준**:
- 어떤 파라미터가 필요한지는 해당 화면의 `.png` 스크린샷에 보이는 필터가 정답
- 스크린샷에 있는 필터 → 프론트에 구현 → 백엔드에서도 받아서 처리
- 스크린샷에 없는 필터 → 프론트/백엔드 모두 불필요

### 2단계: 필드목록(.txt) 기반 테이블 컬럼 매칭

`.txt` 파일은 해당 화면의 데이터 그리드에 표시되어야 할 컬럼 목록이다.

**txt 파일 형식**:
- 탭 구분으로 컬럼 헤더 나열
- 다중 그리드 화면은 빈 줄로 섹션 구분 (예: 상단 목록 + 하단 상세)
- 괄호로 그룹 헤더 표시: `건수(생보계-생명보험)` → 상위 헤더 "생보계-생명보험" 아래 "건수"

**작업 방법**:
1. txt 파일에서 컬럼 목록 확인
2. 프론트 페이지의 테이블 컬럼 정의와 비교
3. 누락/초과/순서 불일치 컬럼 수정
4. 컬럼명(한글 헤더)이 txt와 일치하도록 맞춤
5. 백엔드 API 응답에 해당 필드가 있는지 확인 → 없으면 백엔드도 수정

### 3단계: SAZ 기반 데이터 건수 검증

아래 "Fiddler 검증 절차" 섹션 참조. 백엔드 비즈니스 로직이 구현된 화면에서 수행.

### 작업 우선순위
1. 스크린샷과 필터가 안 맞는 페이지 → **프론트 필터 수정 + 백엔드 파라미터 동기화** (가장 시급)
2. txt 컬럼과 테이블이 안 맞는 페이지 → 컬럼 수정
3. SAZ 건수 불일치 → 백엔드 비즈니스 로직 수정
4. 백엔드 미구현 화면 → 새로 구현

**주의**: 1번 작업 시 프론트만 고치고 백엔드를 안 고치면 필터가 동작하지 않는다. 반드시 프론트+백엔드 세트로 수정할 것.

### 작업 완료 후 기록
- 작업한 내용을 `meganet_clone_history/` 해당 모듈 파일에 기록
- 이 CLAUDE.md에 새로 발견한 필터 규칙/주의사항 추가

---

## 화면 구현 실전 워크플로우 (본사(전산,비품)관리 기준 검증 완료)

사용자가 fiddler 3종 파일(.png, .txt, .saz)을 주고 "이 화면 작업해" 라고 하면 아래 순서대로 진행한다.

### STEP 1: 참조 파일 분석

1. **스크린샷(.png)** 읽기 — 필터 종류/배치/옵션/기본값 확인
2. **필드목록(.txt)** 읽기 — 그리드 컬럼 헤더 목록 확인
3. **SAZ(.saz)** 추출 및 분석:
   - `unzip`으로 `/tmp`에 추출 → `raw/` 폴더의 `N_c.txt`(요청), `N_s.txt`(응답)
   - python3로 바이너리 파싱: `re.search(rb'TX_NAME\x00+([^\x00]+)', req)` 등
   - 응답 XML에서 `<Row>` 카운트 → 마지막 Row는 메타데이터(EXEC_CNT, SQL_ID 등)
   - 메타데이터 Row의 EXEC_CNT가 정답 건수
   - 첫 번째 데이터 Row에서 컬럼-값 매핑 확인 (코드매핑 테이블 SY_HRCODE 참조)

### STEP 2: 프론트엔드 수정

1. **프론트 페이지** (`src/pages/user/2_hr/.../*.tsx`):
   - 스크린샷 기준으로 필터 컴포넌트 구성 (RadioFilter/SelectFilter/MonthFilter 등)
   - 필터 옵션값은 DB 실제 저장값 사용 (예: 항목 A=PC, B=모니터)
   - 그리드 columns 정의를 txt 기준으로 매칭
   - fetchData()에서 코드→표시명 매핑 적용 (예: ITEM_MAP)
   - 날짜 포맷 변환 (YYYYMM → YYYY-MM)

2. **프론트 API** (`src/api/2_hr.ts`):
   - 해당 API 함수의 params 타입에 새 필터 파라미터 추가

### STEP 3: 백엔드 수정

1. **Controller** (`HrGenericController.java` 등):
   - 새 필터에 대응하는 `@RequestParam` 추가
   - Service 호출부에 파라미터 전달

2. **Service** (`HrGenericService.java` 등):
   - 메서드 시그니처에 파라미터 추가
   - Specification 내부에 `addEqual`/`addGte`/`addLte` 등으로 필터 조건 추가
   - 응답 Map에 누락 필드 추가 (예: registerDate, modifyDate)

3. **Entity 확인**: JPA 필드명과 DB 컬럼명 매핑 확인 (colUnnamed 같은 자동생성명 주의)

### STEP 4: 컴파일 및 테스트

1. `./gradlew :module-2-hr:compileJava` → 해당 모듈만 먼저 컴파일
2. 에러 수정 (다른 메서드의 파라미터 불일치 등 연쇄 에러 주의)
3. `./gradlew :app:compileJava` → 전체 앱 컴파일
4. `./gradlew :app:bootRun` → 서버 시작 (포트 8080)

### STEP 5: SAZ 기반 검증

1. **건수 비교**: SAZ의 EXEC_CNT vs 로컬 API의 totalElements
   ```bash
   curl -s "http://localhost:8080/api/v1/hr/generic/hq-equipment?categoryDetail=본사&startDate=200101&endDate=202604"
   ```

2. **필드 비교** (python3):
   - SAZ 응답 XML 파싱 → `{일련번호: {컬럼: 값}}` 딕셔너리
   - 로컬 API JSON 파싱 → `{serialNumber: {field: value}}` 딕셔너리
   - PK(일련번호/serialNumber) 기준으로 조인 후 필드별 비교
   - `&#32;` vs 공백 같은 인코딩 차이는 무시

3. **SAZ XML 파싱 주의사항**:
   - chunked encoding 마커 제거: `re.sub(rb'\r\n[0-9a-fA-F]+\r\n', b'', raw)`
   - 빈값은 self-closing tag: `<Col id="비고"/>` → 빈 문자열
   - 값이 있는 태그: `<Col id="구분">본사</Col>`
   - 메타데이터 Row는 보통 마지막 Row (EXEC_CNT, SQL_ID, TX_NAME 등 포함)

### 실전 결과 예시 (본사(전산,비품)관리)

| 항목 | SAZ | 로컬 | 결과 |
|------|-----|------|------|
| 건수 | EXEC_CNT=140 | totalElements=140 | 일치 |
| 필드비교 | 140건 x 12필드 | 1,680 비교 | 실질 차이 0 |
| 수정파일 | - | 4개 (tsx+api+controller+service) | 완료 |

---

## MegaNet 서버 직접 요청 검증 (권장 방식)

SAZ 파일에서 바이너리 요청 바디를 추출하여 원본 MegaNet 서버(`mega.megafn.com:4050`)에 직접 요청하는 방식.
세션 인증 없이도 응답이 오며, 실시간 최신 데이터를 받을 수 있다.

### 장점 (기존 SAZ 파싱 대비)
| 기존 (SAZ 응답 파싱) | 서버 직접 요청 |
|---|---|
| chunked encoding 마커 제거 필요 | 깨끗한 XML 직접 수신 |
| 캡처 시점 고정 데이터 | 실시간 최신 데이터 |
| 파라미터 변경 테스트 불가 | 바이너리 바디 수정 후 재요청 가능 |
| SAZ 없는 화면은 검증 불가 | 바이너리 바디만 만들면 아무 화면 호출 가능 |

### 검증 절차

1. **SAZ에서 요청 바디 추출**:
   ```bash
   mkdir -p /tmp/saz_test && unzip -o "파일.saz" -d /tmp/saz_test
   ```
   - `raw/N_c.txt` 파일에서 HTTP 헤더와 바이너리 바디 분리
   - python3로 바디 추출:
   ```python
   data = open('/tmp/saz_test/raw/1_c.txt', 'rb').read()
   header_end = data.find(b'\r\n\r\n')
   body = data[header_end+4:]
   with open('/tmp/saz_test/req_body.bin', 'wb') as f:
       f.write(body)
   ```

2. **MegaNet 서버에 직접 요청**:
   ```bash
   curl -s -o /tmp/saz_test/live_resp.bin \
     -X POST \
     -H "Content-Type: application/octet-stream" \
     -H "Referer: http://mega.megafn.com/mega/MegaNet/Pay/PayJungSanF.xfdl" \
     -H "User-Agent: XPLATFORM/9.2.2 Runtmie (compatible; Mozilla/4.0; MSIE7.0; System=Win64; Device=; OS=Windows 10; Screen=1920*1080*16M)" \
     --data-binary @/tmp/saz_test/req_body.bin \
     "http://mega.megafn.com:4050/fsp/XMain"
   ```
   - **Referer 헤더**: SAZ의 원본 `_c.txt`에서 Referer 값 그대로 사용 (서버가 form context 판별에 사용할 수 있음)
   - **세션 불필요**: JSESSIONID 만료되어도 데이터 응답 정상 확인됨

3. **응답 파싱 및 건수 확인**:
   ```python
   import re
   raw = open('/tmp/saz_test/live_resp.bin', 'rb').read()
   row_count = len(re.findall(rb'<Row>', raw))
   exec_cnt = re.search(rb'EXEC_CNT[^>]*>(\d+)<', raw)
   print(f"Row count: {row_count}, EXEC_CNT: {exec_cnt.group(1).decode()}")
   ```
   - 마지막 `<Row>`는 메타데이터 (EXEC_CNT, SQL_ID, TX_NAME 등)
   - EXEC_CNT가 실제 데이터 건수

4. **로컬 API와 비교**:
   - 동일 파라미터로 `localhost:8080` API 호출
   - MegaNet EXEC_CNT vs 로컬 totalElements 비교
   - 건수 불일치 시: 양쪽 응답에서 PK(보험사코드+증권번호 등) 추출 → 집합 연산으로 누락/초과 식별

5. **필드별 상세 비교** (필요 시):
   ```python
   # MegaNet 응답 XML 파싱
   rows = re.findall(rb'<Row>(.*?)</Row>', raw, re.DOTALL)
   for row in rows[:-1]:  # 마지막 메타데이터 Row 제외
       cols = re.findall(rb'<Col id="([^"]+)"(?:/>|>(.*?)</Col>)', row)
       record = {c[0].decode(): (c[1].decode() if c[1] else '') for c in cols}
   ```

6. **결과 기록**: 해당 모듈의 검증 기록 파일에 **반드시** 기록 (분석 완료 후 즉시)

### SAZ 내 세션 선택 가이드
- SAZ 하나에 여러 세션(1_c.txt, 2_c.txt, ...)이 있을 수 있음
- 각 세션의 TX_NAME으로 어떤 API 호출인지 판별:
  ```python
  body = data[header_end+4:]
  tx_matches = re.findall(rb'[a-zA-Z]\w+_s\b', body)  # TX_NAME은 보통 _s로 끝남
  ```
- 가장 큰 응답(`_s.txt` 파일 크기)이 메인 데이터 조회인 경우가 많음

### 파라미터 변경 테스트
SAZ 바이너리 바디의 파라미터를 수정하여 다른 조건으로 테스트 가능:
- XPLATFORM SSV 포맷이므로 문자열 값은 `00 15 00 [LEN]` + UTF-8 데이터
- 간단한 값 변경(같은 길이)은 직접 바이너리 패치 가능
- 길이가 달라지면 LEN 바이트와 전체 Content-Length 조정 필요

### 주요 차이 원인 패턴
- **로컬이 부족**: 조직필터에서 마감 스냅샷 미적용 → 전출/퇴직 사원 누락
- **로컬이 부족**: Employee.storeCode 빈값 사원 → directStore(직상점포) 병행 검색 필요
- **로컬이 초과**: 필터 조건 누락 또는 다른 비지니스 로직 차이
- **GA 테이블 필드명 주의**: 로컬 API의 partnerCompany = Fiddler의 보험사코드

조회 필터 위주로 비지니스 로직을 구현해야함
필터시 주의 사항을 앞으로 작업할때마다 여기에 지속적으로 기록해서 다음 클로드 작업시 반영하도록 할 것

### VOC 테이블 주의 (module-7-compliance)
- **올바른 테이블**: `리스크_보험사VOC민원` (RiskInsuranceCompanyVOCComplaint) — PK=접수번호, 관련사원코드=M4xxxxx
- **구형 테이블**: `리스크_보험사민원` (RiskInsuranceCompanyComplaint) — 사용 금지, 사원코드 옛 포맷
- VOC 비매칭 탭: `unmatchedOnly=true` → 매칭여부='N' 필터, org 필터 skip (관련사원 미지정)
- SAZ storeCode: `0000000010` (메가라이프 root) — `0000000009` 아님

### OrgFilterService 직상점포 병행 검색
- `resolveEmployeeCodesByStoreCode()`에서 점포코드 + 직상점포 양쪽 검색 필수
- 15,577명 사원이 점포코드=빈값, 직상점포=유효값 → 이걸 빠뜨리면 건수 부족

프론트엔드
- FilterField.tsx에 getStoreCode() 유틸 함수 추가 — 4단계 tuple [string,
  string, string, string]에서 가장 깊은 값 추출
- 93개 페이지: orgValues 상태 + OrgFilter UI 연결 + storeCode:
  getStoreCode(orgValues) API 파라미터 전달
- 8개 API 파일 (src/api/): 모든 inline params 타입에 storeCode?: string 추가
- 30개 UI 전용 페이지: OrgFilter UI만 연결 (백엔드 엔드포인트 미구현)

백엔드 (이전 세션)
- module-0-common에 OrgFilterService 인터페이스 생성 — Javadoc으로 사용법/코드
  예시 문서화
- module-2-hr의 OrganizationService가 구현체
- findDescendantStoreCodes(): BFS로 하위 조직 코드 전체 조회
- resolveEmployeeCodesByStoreCode(): 조직 → 소속 사원코드 Set 변환
- module-3-contract 등에서 OrgFilterService로 의존성 변경

orgStore.ts 트리 빌드 수정
- 루트 노드(메가(주)) 감지 로직 수정: directStoreCode가 map에 없는 값("0")을
  가리키는 경우 루트로 인식
- 1단계 드롭다운에 19개 회사 정상 노출 확인

## 조직 필터 + 마감 스냅샷 패턴 (앱 전체 적용 필수)

### 문제
- 현재 사원마스터(Employee.storeCode)만으로 조직 필터를 하면, 전출/퇴직된
  사원의 계약이 누락됨 (storeCode가 비어있거나 다른 조직으로 변경)
- MegaNet은 SY_마감_사원마스터 (월도별 스냅샷)을 기준으로 조회하므로 결과가 다름

### 해결 패턴
1. **마감 스냅샷 우선**: contractDateFrom에서 performanceMonth(YYYYMM) 도출
2. `SyClosingStoreMaster`(SY_마감_점포마스터)에서 해당 월도의 점포 계층을 BFS 탐색
3. `SyClosingEmployeeMaster`(SY_마감_사원마스터)에서 해당 점포 소속 사원코드 조회
4. **폴백**: 스냅샷 데이터가 없으면 기존 `OrgFilterService.resolveEmployeeCodesByStoreCode()` 사용

### MSSQL IN절 2100 파라미터 제한
- 사원코드 2000개씩 청크 분할하여 여러 번 쿼리 후 합집합
- 모집사원코드(recruit) + 수금사원코드(collection) 각각 별도 쿼리 후 merge
- composite key (보험사코드 + 증권번호)로 중복 제거

### 관련 테이블/엔티티
- `SY_마감_점포마스터` → SyClosingStoreMaster (module-9-system)
  - PK: performanceMonth + storeCode
  - directStoreCode로 점포 계층 구성
- `SY_마감_사원마스터` → SyClosingEmployeeMaster (module-9-system)
  - PK: performanceMonth + employeeCode
  - directStoreCode가 사원의 해당 월도 소속 점포

### Repository (module-9-system)
- SyClosingStoreMasterRepository: findByPerformanceMonth()
- SyClosingEmployeeMasterRepository: findByPerformanceMonthAndDirectStoreCodeIn()

### 참고 구현: ContractClosingService.java (module-3-contract)
- resolveEmployeeCodesByClosingSnapshot(): 마감 스냅샷 기반 사원코드 조회
- searchNewContractClosingAll(): 청크 분할 + recruit/collection OR 합집합

### 적용 시 주의사항
- module-3-contract/build.gradle에 `api project(':module-9-system')` 의존성 필요
- 날짜 범위가 있는 조회에서만 적용 (날짜 없으면 폴백)
- 모든 마감 관련 조회 페이지에 동일 패턴 적용 필요
- **resignedYn 필터 주의**: SY_마감_사원마스터의 퇴직여부는 'Y'/'N'이 아니라 'T'/'F' 값 사용
  - 반드시 `!"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn())` 으로 양쪽 체크
  - Employee(사원마스터)는 'Y'/'N' 사용, SyClosingEmployeeMaster(마감사원마스터)는 'T'/'F' 사용

### MSSQL IN절 청크 사이즈 정책
- **ContractService 계약마스터/GA 메인 쿼리**: `500` 청크 (대형 테이블 → MSSQL 옵티마이저가 인덱스 시크 선택)
- **ContractClosingService 신계약마감 쿼리**: `2000` 청크 (500일 때 33.3s → 2000일 때 ~1s)
- **Enrichment 쿼리 (사원명, 마감스냅샷)**: `2000` 청크 (작은 테이블 → 라운드트립 최소화)
- **소형 테이블 쿼리 (유지율, 확인서출력, 쉐어)**: `2000` 청크
- MSSQL 하드 리밋: 2100 파라미터 → 2000이 안전 최대치
- 계약마스터에 인덱스 추가됨: `idx_계약마스터_수금사원코드`, `idx_계약마스터_모집사원코드`, `idx_계약마스터_계약일자_수금사원`, `idx_계약마스터_계약일자_모집사원`, `idx_계약마스터_최종납입월도`
- **주의**: 500↔2000 변경 시 반드시 실측 벤치마크로 확인할 것 (MSSQL 쿼리 플랜이 청크 사이즈에 따라 극적으로 달라짐)

### ⚠️ 필터는 반드시 DB 레벨에서 처리 (원칙)
- **모든 필터 조건은 기본적으로 DB 쿼리(QueryDSL WHERE절)로 처리한다**
- Java stream().filter()로 데이터를 전부 메모리에 올린 뒤 걸러내는 방식 금지
- MSSQL IN절 2100 파라미터 제한 등 DB 레벨이 불가능한 경우에만 예외적으로 Java 필터 허용
- **참고 구현**: `module-5-commission/src/main/java/com/appdoggaebi/megaliferootback/commission/repository/CommissionSummaryEmployeeMegaNetQdslRepository.java`의 `searchForTransfer()` 메서드
  ```java
  // BooleanBuilder로 동적 WHERE 조건 구성 예시
  BooleanBuilder builder = new BooleanBuilder();
  builder.and(entity.performanceMonth.eq(performanceMonth));
  if (holdStatus != null) { builder.and(entity.holdPayment.gt(0L)); }
  if (employeeCode != null) { builder.and(entity.employeeCode.eq(employeeCode)); }
  if (employeeName != null) { builder.and(entity.employeeName.contains(employeeName)); }
  return queryFactory.selectFrom(entity).where(builder).fetch();
  ```

### DB 레벨 필터 전체 점검 결과 (2026-05-15)
6개 모듈 전체 `stream().filter()` 패턴 41건 점검 완료.

#### 수정 완료 (Java filter → DB WHERE절)
| 모듈 | 파일 | 수정 내용 |
|------|------|----------|
| module-7-compliance | `RmsService.findOrgResidualRiskResponse()` | evaluationGrade → `RmsSChResultQdslRepository.findByApplyMonthAndGrade()` |
| module-4-stats | `StatsService.getDailyReportDetail()` | contractDate범위, commissionType중복제거, insurerType, paymentMethod → `findCommissionDetails` 7-param 확장 |
| module-4-stats | `StatsService.getDailyReport()` (조직) | contractDate범위, commissionType중복제거, insurerType → 동일 |
| module-4-stats | `StatsService.getDailyReport()` (요약) | insurerCode, insurerType → `findContractsForRanking` 7-param 확장 |
| module-4-stats | `StatsService.getPerformanceSummary()` | insurerType, contractStatus, productType (당월+전월) → `findContractsForPerformance` 9-param 확장 |
| module-4-stats | `StatsService.getInsuranceStatus()` | insurerType, contractStatus, productType → 동일 |
| module-4-stats | `StatsService.getMonthlyPerformance()` | insurerType, contractStatus, paymentMethod, productType, employeeCode → 동일 |
| module-4-stats | `StatsService.getDeptRanking()` | insurerType, productType → `findContractsForRanking` 확장 |

#### StatsQueryRepository 추가 헬퍼 메서드
- **CDE용**: `cdeInsurerType("생보"→ISR1%, "손보"→ISR2%)`, `cdePaymentMethodEq()`
- **CM용**: `cmInsurerType()`, `cmContractStatusEq()`, `cmContractTypeEq()`, `cmPaymentCycleEq()`, `cmEmployeeCodeEq(수금 OR 모집)`
- **확장 메서드**: `findCommissionDetails` 7-param, `findContractsForPerformance` 9-param, `findContractsForRanking` 7-param

#### 정당한 Java 처리 (수정 불요)
| 패턴 | 해당 건수 | 이유 |
|------|----------|------|
| org filter `empCodes.contains()` | MonitoringService 6건, HrGenericService 3건 | MSSQL IN절 2100 제한 예외 |
| `employeeName` 필터 | StatsService 2건 | SyClosingEmployeeMaster/Employee JOIN 필요 |
| `employeeCode` 필터 (CM→CDE 변환 후) | StatsService 2건 (getPerformanceSummary, getInsuranceStatus) | `convertCMtoCDE` 사원코드 배정 로직 의존 |
| 생보/손보 분류 집계 | ~15건 | 필터 아님, 보고서 셀 계산용 분류 |
| null 방지 pre-filter | ~5건 | `StringUtils::hasText` → groupBy 전 null key 방지 |
| HrGenericService 집계 | 2건 | 카운트/합산 로직 |

#### 위반 없는 모듈
- module-5-commission, module-6-accounting: 깨끗
- module-3-contract: 기존 패턴 유지 (별도 세션에서 처리 완료)

### managementMode 기본값 = "1" (수금사원)
- MegaNet 기본 초기관리구분: MNG_GUBUN=1 (수금사원)
- managementMode=null → "1"로 기본 설정 (searchContractsAll, searchContractsGaAll)
- "1": 수금사원코드 기준만 조직필터, "2": 모집사원코드 기준만

### 수금이관 대응 패턴 (계약현황 등 적용)
- **문제**: 모집사원코드=NULL + 수금사원이 계약일자 시점 스냅샷에 없는 계약 누락
  - 수금이관으로 나중에 배정된 사원(M4326xx~)은 과거 스냅샷에 미존재
  - 해당 기간 계약 634건이 모집사원코드=NULL (DB 전체 기준)
- **해결**: 수금사원 매칭에 현재 Employee 테이블도 병행 사용
  - 모집사원: 마감 스냅샷 사원코드만 사용 (계약 시점의 조직 반영)
  - 수금사원: 마감 스냅샷 + 현재 orgFilterService 합집합 (수금이관 반영)
- **적용 파일**: ContractService.searchContractsAll(), searchContractsGaAll()

### contractType=NULL 포함 필터
- MegaNet은 contractType=장기 조회 시 계약구분=NULL인 건도 포함
- `ContractMasterSpecification.contractTypeEquals()`에서 `cb.or(equals, isNull)` 처리
- GA Specification도 동일 적용

### 원수사 미응답 건 제외 (DTO 레벨)
- **계약상세상태=01(미결) + 계약상태_원수사=빈값** → 제외 (93건 감소)
- **계약상세상태=06(반송) + 계약상태_원수사=빈값** → 제외 (2건 감소)
- GA 테이블에는 계약상태_원수사 컬럼 없음 → Spec 레벨 불가, DTO 레벨 필터 필수
- 적용 위치: ContractService.searchContractsResponse() 내 merged 후 stream filter

### 미유지(연체,실효) 조직필터 패턴
- **현재 Employee 테이블 기준** (마감 스냅샷 아님) — 미유지는 현재 수금 담당자 기준 조회
- **수금사원코드만 사용** (모집사원코드 미사용) — Fiddler 응답에 모집사원코드 컬럼 없음
- Employee.storeCode + Employee.directStore 양쪽 검색 필수
- 적용 파일: `ContractService.searchOverdueLapsedResponse()`

### 미유지(연체,실효) 수납상태 계산 로직 (계약마스터_통계_미유지V 기반)
- **저장 프로시저**: `P_OverdueORLapsedContract_미유지_연체실효`
- **VIEW**: `계약마스터_통계_미유지V` — 수납상태를 `datediff(month, 최종납입월도, getdate())`로 동적 계산
- **gap = (현재년월) - (최종납입월도)** (월 단위 차이)
  - 일반: gap==2→연체, gap==3→실효예정, gap>3→실효
  - **농협 예외**: ISR116(NH생명)/ISR212(농협손보)는 gap==3→연체, gap==4→실효예정, gap>4→실효
- **VIEW 필터 조건** (computeCollectionStatus에 전부 반영):
  - 계약상태=C01(유지) 필수 (C07/C06/C08은 '실효' 직접 반환)
  - 계약구분 NOT IN ('자동차','일반')
  - 납입주기='월납'
  - 계약상세상태 NOT IN ('05','07','08','09','10','11','14','16','17','18','19','20','21','22')
  - 최종납입월도 ISDATE 유효성 검사
- **사용 파라미터** (xfdl blueprint ds_input_OLC 기준):
  - 점포코드 → storeCode (F_ORG_TopDown JOIN)
  - 보험사코드 → insuranceCompanyCode (LIKE 매칭)
  - 수납상태 → collectionStatus (VIEW 계산값 필터, 한글: "연체"/"실효예정"/"실효")
  - 사원코드 → employeeCode (**수금사원코드** 필터 — 모집사원이 아님!)
  - 계약년월시작/종료 → contractMonthFrom/To (계약일자 YYYYMM BETWEEN)
  - 최종납입월도시작/종료 → lastPaymentMonthFrom/To (**실제 사용됨** — SAZ 33건 전부 범위 내 확인)
  - 계약자명, 피보험자명 → LIKE 필터
- **미사용 파라미터** (저장 프로시저에서 주석처리됨):
  - 기준년월 (referenceMonth) → 미사용
  - 증권번호 (policyNumber) → 미사용 (하지만 로컬에서는 편의상 구현)
  - 시작회차/종료회차 (lastPaymentInstallmentBetween) → 미사용
  - 상품종류 (productGroupContains) → 미사용
- **데이터 정합성 주의**: 미유지는 최종납입월도 기반 동적 계산이므로 DB 덤프 시점과 MegaNet 라이브 간 차이 발생 불가피 (결제 수신 시 최종납입월도 업데이트됨)
- **Fiddler 비교 시 주의**: getdate() 시점 차이로 수납상태가 변동 → 저장 프로시저 직접 실행으로 비교

### 신계약 마감조회 반송+미결 건 제외
- `contractDetailStatus='06'(반송)` AND (`contractStatusInsurer`='' 또는 '미결') → 제외
- 적용 파일: `ContractClosingService.searchNewContractClosingResponse()` — stream filter 추가

### 프론트엔드 필터 값은 반드시 DB 실제 값과 일치시킬 것
- RadioFilter/SelectFilter의 `value`는 DB 컬럼의 실제 저장값을 사용해야 함
- 예: 계약구분 → `'장기'`, `'일반'` (영문 `'longterm'`/`'general'` 사용 금지)
- `DailyReport.tsx`는 올바르게 한글 값 사용, `ContractStatusHQ.tsx` 등 5개 파일은 수정 완료
- 새 필터 추가 시 반드시 DB 값 확인 후 매핑할 것

### XPLATFORM SSV 바이너리 파싱 규칙
- 요청 바디는 `application/octet-stream` (XPLATFORM SSV 포맷)
- 행 마커: `6d 00 [rows LE 2B] [cols 1B]` (예: `6d 00 01 00 19` = 1행 25열)
- NULL 값: 2바이트 `00 00`
- 문자열 값: 4바이트 헤더 `00 15 00 [LEN]` + UTF-8 데이터 (빈 문자열 = LEN=0)
- 열 순서는 ColumnInfo 섹션의 Column 정의 순서와 동일

### 통계 화면 보험료 필드 매핑 규칙

수수료상세_사원(CommissionDetailEmployee) 필드와 MegaNet 통계 화면 컬럼 매핑:
- **월초보험료(초회보험료)** = `paidPremium` (납입보험료) — 그대로 합산
- **월납화보험료** = `paidPremium / 납입주기계수` — 계약마스터(ContractMaster.paymentCycle) 조회 필요
  - 월납: ÷1, 2월납: ÷2, 3월납: ÷3, 6월납: ÷6, 연납: ÷12, 일시납: 0 (제외)
  - 구현: `StatsService.calcMonthlyNormalized()` + `getPaymentCycleDivisor()`
- **환산보험료** = `convertedPremium` (DB 환산보험료) — 사업단DATA에서 실제값 사용 확인 (본사DATA에서는 0이었으나 사업단DATA에서 DB값 확인)
- **총보험료** = 월초보험료와 동일
- `settlementMonthPremium` (정산월초): 항상 0

### 통계 검증 공통 잔여 차이 (본사DATA, ISR101 기준)
- **이은경(M430069) ↔ 이호문(M430540)**: 2건/56,545원 귀속 차이 — MegaNet SP 내부 사원 귀속 로직
- **김미화(M432117)**: 1건/20,000,000원 추가 — MegaNet SP 내부 제외 조건 추정
- 위 2건 차이는 #1 영업일보, #3 업적총괄, #4 보험사별현황, #6 부문별업적순위에서 동일하게 나타남
- #5 월별업적현황은 김미화 포함(6건) → 건수/월초 완전일치 (월납화는 일시납=0 처리)

## Fiddler 검증 완료 목록

### Fiddler 디렉토리 구조
- `fiddler/1_인사조직/`, `fiddler/2_계약관리/` 등 메뉴 구조별 정리
- 각 디렉토리에 `.saz`(트래픽 캡처), `.png`(스크린샷), `.txt`(해당 화면에서 사용하는 MegaNet DB 테이블 필드 목록) 파일 포함

### Fiddler 데이터 출처
- Fiddler SAZ 파일은 MegaNet 원본 서버(`mega.megafn.com:4050`)에서 캡처한 HTTP 트래픽
- SAZ 내부 구조: `raw/N_c.txt`(요청), `raw/N_s.txt`(응답), XML 형식 바디
- MegaNet은 XPLATFORM 기반, `application/octet-stream`으로 바이너리+텍스트 혼재 전송
- 응답 XML의 `<Row>` = 1건의 데이터, composite key는 보험사코드+증권번호 (GA는 계약코드)
- 일부 레코드는 보험사코드 또는 증권번호가 빈값 → XML self-closing tag(`<Col id="..."/>`) 패턴
- **주의**: 계약등록(사업단) TX_NAME(`ContractRegF_sa_conList_s`)은 ContractMaster + ContractMasterGa UNION 조회

### 모듈별 상세 검증 기록
- **인사조직 (module-2-hr)**: `meganet_clone_history/2_hr.md`
- **계약관리 (module-3-contract)**: `meganet_clone_history/3_contract.md`
- **통계관리 (module-4-stats)**: `meganet_clone_history/4_statistics.md`
- **준법감시 (module-7-compliance)**: `meganet_clone_history/7_compliance.md`

## Fiddler 참조 파일 인벤토리

총 158개 파일 (29 txt, 65 saz, 64 png) — 아래는 화면별 매핑

### 1_인사조직 (44 png, 42 saz, 17 txt)
| 화면 | png | txt | saz | 프론트 페이지 경로 |
|------|-----|-----|-----|-------------------|
| 조직(지점코드) 관리 | O | - | O | `2_hr/0_org-basic/` |
| 조직현황 | O | - | O | `2_hr/0_org-basic/` |
| 보험사지점코드조회 | O | - | O | `2_hr/0_org-basic/` |
| 보험사지점코드관리(본사) | O | - | O | `2_hr/0_org-basic/` |
| 협회_개설,변경,폐점 신청 | O | - | O | `2_hr/0_org-basic/` |
| 협회_지점현황 | O | - | O | `2_hr/0_org-basic/` |
| 직무담당 연락망 (사업단/지점) | O×2 | - | O | `2_hr/0_org-basic/` |
| 보험사전산신청 | O | - | O | `2_hr/1_branch-asset/` |
| 사업단(전산,비품)관리 | O | - | O | `2_hr/1_branch-asset/` |
| 후보자등록 | O | - | O | `2_hr/2_candidate/` |
| 재입사(전출입)신청 | O | - | O | `2_hr/2_candidate/` |
| 사원정보(관리자) | O | - | O | `2_hr/3_employee/` |
| 사원정보 | O | - | O | `2_hr/3_employee/` |
| 사원현황조회 | O | - | O | `2_hr/3_employee/` |
| 지점별 재적 | O | - | O | `2_hr/3_employee/` |
| 사용인코드(사업단/보험사/사원) | O×3 | - | O | `2_hr/3_employee/` |
| 보수교육관리 | O | - | O | `2_hr/3_employee/` |
| 위촉신청(지점) | O | **O** | O | `2_hr/4_insurance-app/` |
| 위촉신청관리(사업단,본사) | O | **O** | O | `2_hr/4_insurance-app/` |
| 보험사해촉신청 | O | **O** | O | `2_hr/4_insurance-app/` |
| 보험사소속이동신청 | O | **O** | O | `2_hr/4_insurance-app/` |
| 보험사지점코드신청 | O×2 | **O** | O | `2_hr/4_insurance-app/` |
| FC인사양식 | O | **O** | O | `2_hr/4_insurance-app/` |
| 퇴사신청관리 | O | **O** | O | `2_hr/5_resignation/` |
| 증명서발급관리 | O | **O** | O | `2_hr/6_certificate/` |
| FC소득신고리스트 | O | **O** | O | `2_hr/6_certificate/` |
| 서울보증보험관리 | O×3 | **O** | O | `2_hr/7_financial-guarantee/` |
| 재정보증이력조회 | O | **O** | O | `2_hr/7_financial-guarantee/` |
| 법원서류관리 | O | **O** | O | `2_hr/7_financial-guarantee/` |
| 본사(전산,비품)관리 | O | **O** | O | `2_hr/8_office-staff/` |
| 법인서류신청 | O | **O** | O | `2_hr/9_business-support/` |
| 사용인감대장 | O×2 | **O** | O | `2_hr/9_business-support/` |
| 사업단비번관리 | O | **O** | O | `2_hr/9_business-support/` |

### 2_계약관리 (13 png, 15 saz, 0 txt)
| 화면 | png | txt | saz | 프론트 페이지 경로 |
|------|-----|-----|-----|-------------------|
| 신계약 마감조회(전월) | O | - | O | `3_contract/0_contract-hq/` |
| 계약현황(본사) | O | - | O | `3_contract/0_contract-hq/` |
| 계약현황 본사(조직) | O | - | O | `3_contract/0_contract-hq/` |
| 미유지(연체,실효) | O | - | O | `3_contract/0_contract-hq/` |
| 유지율(확정) | O | - | O | `3_contract/0_contract-hq/` |
| 유지율(고액) | O | - | O | `3_contract/0_contract-hq/` |
| 계약등록(사업단) | O | - | O | `3_contract/1_contract-bu/` |
| 계약현황 사업단(조직) | O | - | O | `3_contract/1_contract-bu/` |
| 계약간편등록(사업단) | O | - | O | `3_contract/1_contract-bu/` |
| 쉐어현황 | O | - | O | `3_contract/1_contract-bu/` |
| 확인서출력 | O | - | O | `3_contract/2_product-compare/` |
| 수금이관 조회 | O | - | O | `3_contract/3_collection-transfer/` |

### 3_통계관리 (12 png, 8 saz, 12 txt)
본사DATA와 사업단DATA 각각 동일 6개 화면
| 화면 | png | txt | saz | 프론트 페이지 경로 |
|------|-----|-----|-----|-------------------|
| 영업일보(인별,조직) | O×2 | **O×2** | O | `4_stats/` |
| 보험사별 실적순위 | O×2 | **O×2** | O | `4_stats/` |
| 업적총괄 | O×2 | **O×2** | O | `4_stats/` |
| 보험사별현황 | O×2 | **O×2** | O | `4_stats/` |
| 월별업적현황 | O×2 | **O×2** | O | `4_stats/` |
| 부문별업적순위 | O×2 | **O×2** | O | `4_stats/` |

### 프론트↔Fiddler 매핑 규칙
- 프론트 `src/pages/` 번호 = Fiddler 디렉토리 번호와 1칸 차이
  - fiddler `1_인사조직` → 프론트 `2_hr`
  - fiddler `2_계약관리` → 프론트 `3_contract`
  - fiddler `3_통계관리` → 프론트 `4_stats`

---

## xadl 정적 분석 (2026-05-05)

기존 fiddler 워크플로우는 그대로 유지 (서버 동작 ground truth). 추가로 xfdl 459개를 정적 파싱해서 **화면별 blueprint를 미리 생성**해뒀음 — 캡쳐 안 한 화면도 클론 가능.

### 시작점: `xadl/analysis/blueprints/INDEX.md`

화면별 .md 파일 **455개** (도메인별 그룹). 한 화면 = 한 파일. 안에 들어있는 것:
- **API Calls**: transaction 호출 + callback + args + in/out Dataset
- **DTOs**: Dataset 컬럼 정의 (Request/Response shape, 한국어 컬럼명)
- **UI**: Labels, Controls, Combo 옵션, Bindings, Grid 헤더+바인딩, Buttons
- **Validations**: 조건 + 한국어 에러 메시지

작업 흐름: `INDEX.md` 열기 → 화면 선택 → 그 .md 1개 보고 컴포넌트/API/DTO 코드 작성.

### 보조 산출물 (`xadl/analysis/`)

| 파일 | 용도 |
|---|---|
| `blueprints/*.md` | ★ 화면별 통합 카드 (작업 시작점) |
| `controller_gap_report.md` | 백엔드 `@RequestParam` 갭 (impl-gap 26건 즉시 추가 후보) |
| `translation_table.csv` | 한↔영 파라미터 매핑 (편집 가능, 추가하면 재분석) |
| `*.csv` 13개 | 원시 추출 데이터 (blueprint 재생성 입력) |

원본: `xadl/source/{Domain}/*.xfdl` (459개) + typedef.xml + globalvars.xml + MegaNet.xadl

### 재실행 (xadl 추출 갱신 시)

```powershell
# Windows
$py = "C:\Users\SBT\AppData\Local\Programs\Python\Python312\python.exe"
& $py xadl/parse_xadl.py xadl/source xadl/analysis    # API/Dataset/Script
& $py xadl/extract_all.py                              # UI 요소 (label/control/grid 등)
& $py xadl/translate_diff.py                           # 갭 리포트
& $py xadl/generate_blueprints.py                      # 화면별 blueprint
```

Mac은 `python3`. `xadl/analysis/` 디렉토리는 환경 간 git 동기화 필수.

### 특이사항

- **transaction wrapper** = `fsp_callService(svcID, url, inDs, outDs, args, callback, async)` — XPlatform `transaction()`의 프로젝트 래퍼. svcID/url 거의 빈 값 (서버가 form context로 자동 결정).
- **xadl args는 한국어** (`"점포코드="+...`), 백엔드는 camelCase (`storeCode`) → `translation_table.csv` 활용.
- **메뉴 → xfdl 매핑**은 DB `SY_MENU_MST.URL` 컬럼 (709행).
- **베타 RDS**: `beta-mssql-web.c74aeios2tah.ap-northeast-2.rds.amazonaws.com:1433` / db=`mega2014` / admin/11111111. 실값은 `app/secrets-app.yml`(gitignored)에 관리.
- **자동화 한계**: Service 메서드 본문 / 저장 프로시저 동작은 xadl로 못 얻음 → fiddler+DB 그대로 필요.

### 환경

- xadl 분석은 **Windows** (`C:\Users\SBT\Desktop\megalife\megalife-back`)에서 진행됨
- 실제 코드 작업은 **Mac** (`/Users/kimkinam/Desktop/megalife/megalife-{back,front}`)

### 블루프린트 매핑 주의사항
- CLAUDE.md의 `HR__*.md` 매핑명은 실제 존재하지 않는 파일이 많음 — 반드시 `xadl/analysis/blueprints/` 디렉토리에서 실제 파일 확인 후 사용
- 실제 블루프린트는 `Insaorg__*.md`, `Contract__*.md`, `Statics__*.md` 등 도메인 접두사 사용
- 스크린샷과 블루프린트 내용이 다를 수 있음 — 같은 메뉴명이라도 다른 xfdl일 수 있으므로 그리드 컬럼/필터로 매칭 확인
- 예: 재입사(전출입)신청 스크린샷 ≠ `OrgMove.md` (OrgMove는 조직이동 관리용 별도 화면)

### 프론트엔드 ↔ 블루프린트 매핑

#### 통계관리 (`4_stats/`)
| 프론트 파일 | 블루프린트 |
|---|---|
| `1_DailyReport.tsx` | `Statics__DailyReport_sa.md` (인별), `Statics__DailyReport_sa_org.md` (조직) |
| `2_PerformanceSummary.tsx` | `Statics__Achievement.md` |
| `3_InsuranceStatus.tsx` | `Statics__InsurerStatus.md` |
| `4_MonthlyPerformance.tsx` | `Statics__MonthlyPerformance.md` |
| `5_DeptRank.tsx` | `Statics__DeptRanking.md` |
| `6_InsuranceRanking.tsx` | `Statics__InsurerRanking.md` |

#### 계약관리 (`3_contract/`)
| 프론트 파일 | 블루프린트 |
|---|---|
| `0_contract-hq/1_NewContractClosing.tsx` | `Contract__NewContractClose.md` |
| `0_contract-hq/2_ContractStatusHQ.tsx` | `Contract__ContractStatus.md` |
| `0_contract-hq/3_ContractStatusOrg.tsx` | `Contract__ContractStatus_org.md` |
| `0_contract-hq/4_OverdueLapsed.tsx` | `Contract__OverdueLapsed.md` |
| `0_contract-hq/5_RetentionRate.tsx` | `Contract__RetentionRate.md` |
| `0_contract-hq/6_RetentionRateHigh.tsx` | `Contract__RetentionRateHigh.md` |
| `1_contract-bu/1_ContractRegister.tsx` | `Contract__ContractReg_sa.md` |
| `1_contract-bu/2_ContractStatusBU.tsx` | `Contract__ContractStatus_sa.md` |
| `1_contract-bu/3_ContractStatusOrg.tsx` | `Contract__ContractStatus_sa_org.md` |
| `1_contract-bu/4_ContractSimpleRegister.tsx` | `Contract__ContractSimpleReg_sa.md` |
| `1_contract-bu/5_ShareStatus.tsx` | `Contract__Share.md` |
| `2_product-compare/1_ConfirmPrint.tsx` | `Contract__ConfirmPrint.md` |
| `3_collection-transfer/1_CollectionTransfer.tsx` | `Contract__CollectionTransfer.md` |

#### 인사조직 (`2_hr/`)
| 프론트 파일 | 블루프린트 |
|---|---|
| `0_org-basic/1_OrgManagement.tsx` | `HR__OrgMgmt.md` |
| `0_org-basic/2_OrgStatus.tsx` | `HR__OrgStatus.md` |
| `0_org-basic/3_InsurerBranchSearch.tsx` | `HR__InsurerBranchSearch.md` |
| `0_org-basic/4_InsurerBranchManage.tsx` | `HR__InsurerBranchMgmt.md` |
| `0_org-basic/5_AssocOpen.tsx` | `HR__AssocOpen.md` |
| `0_org-basic/6_AssocBranchStatus.tsx` | `HR__AssocBranchStatus.md` |
| `0_org-basic/7_DutyContact.tsx` | `HR__DutyContact.md` |
| `1_branch-asset/1_InsuranceItRequest.tsx` | `Insaorg__InsureComputerSystemReq.md` (점포_보험사전산요청 테이블) |
| `1_branch-asset/2_BranchAssetManage.tsx` | `Insaorg__EquipmentSaupdanPgm.md` |
| `2_candidate/0_CandidateRegister.tsx` | `Insaorg__FpNewMember.md` (후보자등록 — 조직트리 없음, 상단필터+그리드) |
| `2_candidate/1_RejoinTransfer.tsx` | 스크린샷 기준 직접 구현 (OrgMove 블루프린트는 다른 화면 — 조직이동 관리용) |
| `3_employee/1_EmployeeInfoAdmin.tsx` | `HR__EmployeeInfoAdmin.md` |
| `3_employee/2_EmployeeInfo.tsx` | `HR__EmployeeInfo.md` |
| `3_employee/3_EmployeeStatus.tsx` | `HR__EmployeeStatus.md` |
| `3_employee/4_BranchHeadcount.tsx` | `HR__BranchHeadcount.md` |
| `3_employee/5_UserCode.tsx` | `HR__UserCode.md` |
| `3_employee/6_TrainingManage.tsx` | `HR__TrainingMgmt.md` |
| `4_insurance-app/1_AppointRequest.tsx` | `HR__AppointRequest.md` |
| `4_insurance-app/2_AppointManage.tsx` | `HR__AppointMgmt.md` |
| `4_insurance-app/3_DismissRequest.tsx` | `HR__DismissRequest.md` |
| `4_insurance-app/4_TransferRequest.tsx` | `HR__TransferRequest.md` |
| `4_insurance-app/5_BranchCodeRequest.tsx` | `HR__BranchCodeRequest.md` |
| `4_insurance-app/6_FCPersonnelForm.tsx` | `HR__FCPersonnelForm.md` |
| `5_resignation/1_ResignManage.tsx` | `HR__ResignMgmt.md` |
| `6_certificate/1_CertificateManage.tsx` | `HR__CertificateMgmt.md` |
| `6_certificate/2_FCIncomeReport.tsx` | `HR__FCIncomeReport.md` |
| `7_financial-guarantee/1_SeoulGuarantee.tsx` | `HR__SeoulGuarantee.md` |
| `7_financial-guarantee/2_GuaranteeHistory.tsx` | `HR__GuaranteeHistory.md` |
| `7_financial-guarantee/3_CourtDocument.tsx` | `HR__CourtDocument.md` |
| `8_office-staff/1_HQAssetManage.tsx` | `HR__HQAssetMgmt.md` |
| `9_business-support/1_CorpDocRequest.tsx` | `HR__CorpDocRequest.md` |
| `9_business-support/2_SealLedger.tsx` | `HR__SealLedger.md` |
| `9_business-support/3_BUPasswordManage.tsx` | `HR__BUPasswordMgmt.md` |

## 수수료 모듈 MegaNet 데이터 동기화

### 수수료집계_사원_메가넷 테이블
- MegaNet 실서버(`mega.megafn.com:4050`)에서 직접 데이터를 받아와서 저장하는 테이블
- 기존 `수수료집계_사원` 테이블은 DB 덤프 데이터(보존), 새 테이블이 운영 기준
- PK: `(업적일자, 사원코드)` — 기존 3개 PK(+본부코드)에서 2개로 단순화
- 44개 컬럼 (기존 36개 + 사원명/본부명/모집고/OV 등 JOIN 결과 포함)
- 현재 138개 월도 / 430,809건 동기화 완료 (201406~202603)

### MegaNet 데이터 수신 방법
- SAZ 파일의 요청 바디를 재사용하여 MegaNet 서버에 직접 POST
- 요청 URL: `POST http://mega.megafn.com:4050/fsp/XMain`
- SQL_ID: `pay:PayMasterF_s` (설계사별현황)
- 파라미터 변경: 업적년월(6바이트 교체) + 점포코드(빈값으로 전체조회)
- SAZ 원본: `/tmp/saz_agent_status/raw/6_c.txt`

### 매달 최신화 프로세스
1. MegaNet에 해당 월도 요청 (파라미터 교체)
2. 응답 XML 파싱 → 컬럼별 값 추출
3. `수수료집계_사원_메가넷` 테이블에 DELETE → INSERT
4. 한 달치 = 1번 요청 = 4000~5000건

### 서비스 전환
- `CommissionSummaryService` → `CommissionSummaryEmployeeMegaNetRepository` 사용
- `TransferFundStatementService` → 동일하게 전환
- DTO: `DtoCommissionSummaryEmployee`에 메가넷 엔티티용 생성자 추가
- 프론트 변경 불필요 (동일 API 응답 구조)

### 기존 테이블과의 차이
- 본부코드: 기존=회사루트(0000000010), 메가넷=실제본부(0000000036)
- 환수수수료: 기존에만 있음 (메가넷 API에서 미제공)
- 부가세, 기타건수, 비고: 기존에만 있으나 전부 0/빈값
- 사원명, 본부명 등 조직명: 메가넷에만 있음 (JOIN 불필요)

### 수수료상세_사원 동기화
- 보험사별로 따로 요청해야 함 (전체조회 불가)
- 30개 보험사 × 요청 = 한 달치 66만건
- 가능하지만 요청 횟수 부담 → 현재 미구현

### 재직 필터: SY_마감_사원마스터 사용 (사원마스터 대신)
- **사원마스터(덤프)는 2026.3.31 시점** → 이후 퇴직/해촉 사원이 아직 재직으로 남아있음
- **SY_마감_사원마스터**는 월도별 스냅샷이므로 최신 월도(202604)를 사용하면 현재 재직 상태 정확
- 수당명세서 재직 필터: `SY_마감_사원마스터 최신월도 + 퇴직여부='F'` → MegaNet과 100% 일치 (315건)
- 사원마스터.재직구분 IN('001','100')으로 하면 319건 (4건 차이 = 덤프 이후 퇴직자)
- **앞으로 재직/퇴직 필터가 필요한 모든 화면에서 SY_마감_사원마스터 최신 월도를 사용할 것**
- 최신 월도 조회: `SELECT MAX(업적년월) FROM SY_마감_사원마스터` → 현재 202604


### repository QueryDsl 리팩토링 원칙
- 프론트에서 stream().filter로 필터링하는것은 절대 있게 해서는안되고 무조건 db에서 sql을 통해서 필터링해온다
- 기본함수를 최대한 search 하나만 쓴다.
- 나머지는 모두 BooleanExpression 통해서 and를 통해서 search에 결합한다.
- 그외에 다른 Service 함수는 최소화한다. 
- 리팩토링이 끝나면 기존과 똑같이 동작하는지 확인한다.(실제 함수 호출)
- 최대한 QueryDsl repository의 and조건을 활용해서 service의 로직은 최소화한다. 
- 쿼리 최적화: 수금+설계 2번 쿼리 → OR 1번 쿼리로 라운드트립 절반


**캐싱 대상 (앱 시작 시 @PostConstruct)**:
- `SY_마감_점포마스터` 최신 월도 전체 → `Map<점포코드, 점포정보>` (~6,000건, ~2MB)
- `SY_마감_사원마스터` 최신 월도 전체 → `Map<사원코드, 사원정보>` (~38,000건, ~15MB)
- 부모→자식 관계맵 → `Map<점포코드, List<자식점포코드>>` (BFS용)
- 점포→소속사원 관계맵 → `Map<점포코드, Set<사원코드>>` (조직필터용)

**제공 메서드**:
- `getStoreName(code)` → 점포명
- `getEmployeeName(code)` → 사원명
- `getOrgInfo(empCode)` → {사업단명, 본부명, 지점명, 센터명, 팀명}
- `getChildStoreCodes(storeCode)` → 하위 점포코드 Set (인메모리 BFS)
- `getEmployeeCodes(storeCode)` → 하위 조직 소속 사원코드 Set
- `getEmployeeCodes(storeCode, includeRetired)` → 퇴직 포함/제외

**현재 매 API마다 반복되는 DB 조회 → 캐시 대체 대상**:
- `syClosingStoreMasterRepository.search(latestMonth)` → 매번 6,000건 로드
- `syClosingEmployeeMasterRepository.search(...)` → 매번 수만건 로드
- `employeeRepository.findByEmployeeCodeIn(empCodes)` → enrichment 사원명 조회
- `storeMasterRepository.findAllById(storeCodes)` → enrichment 점포명 조회
- `OrganizationService.findDescendantStoreCodes()` → BFS 조직 탐색

**갱신**: 마감 데이터 변경 시(월 1회) `refresh()` 호출 또는 스케줄링

**적용 범위**: module-3-contract, module-4-stats, module-5-commission, module-7-compliance, module-8-auto 전체

**백엔드 기능 테스트**
1. 리팩토링 규칙에 맞는지 확인
2. fiddler에 있는 필터조건으로 조회
3. fiddler에 있는 조건이 아닌 다른조건으로 조회
4. 조회시 쿼리 중복이나 최적회될 수 있는 부분들 체크
5. 기존 코드와 똑같이 결과가 나오는지 확인
6. 확인해서 기존 코드가 충분하면 굳이 변경 X
7. 시간 단축여부 가능여부 확인
8. 블루프린트(xadl) ds_input 파라미터 ↔ 프론트 fetchData params ↔ 백엔드 Controller/Service/Repository 전달 체인 매칭 확인 (프론트에만 있고 API로 안 보내는 필터, 백엔드에서 null로 무시하는 필터 점검)
9. SAZ 바이너리의 필터값(날짜 등)을 변경하며 mega.megafn.com:4050에 직접 요청 → Local API 동일 조건 결과와 건수 비교 — 날짜 범위를 점진적으로 넓혀가며 차이 추세로 로직 정합성 검증

**필터 기능 테스트**
1. 현재 구현되어 있는 필터가 파라미터로 front에 구현되어 있는지 확인(특히 블루 프린트와 매칭!!!)
2. 만약 미구현되어 있으면 /Users/kimkinam/Desktop/megalife/megalife_back/module 디렉토리에서 png파일 ocr해서 직접 확인  
3. /Users/kimkinam/Desktop/megalife/megalife_back/module-2-hr
   /Users/kimkinam/Desktop/megalife/megalife_back/module-3-contract
   /Users/kimkinam/Desktop/megalife/megalife_back/module-4-stats
   /Users/kimkinam/Desktop/megalife/megalife_back/module-5-commission
   /Users/kimkinam/Desktop/megalife/megalife_back/module-6-accounting
   /Users/kimkinam/Desktop/megalife/megalife_back/module-7-compliance
   /Users/kimkinam/Desktop/megalife/megalife_back/module-8-auto
   /Users/kimkinam/Desktop/megalife/megalife_back/module-9-system 
   여기 내부의 txt파일에 필터 목록이 있는 경우가 있음 그거 활용해서 작업하도록ㅇ
4. 백엔드에 해당 파라미터가 controller, service, repository에 제대로 구현되어 있는지 확인
5. 실제 기능 동작 확인
6. 검증하지 않은 필터가 있는경우 saz, blueprint 에 있는 request 정보를 이용해서
   megant에 직접 서버요청을 해서 local과 meganet의 결과를 비교할것, baseurl이 mega.megafn.com:4050
7. 속도가 오래걸리는 지 확인(index 생성 필요여부, stream.filter() 로 프론트에서 구현되어 있는지)
8. 개선 가능한 부분 개선 
9. 블루프린트(xadl) ds_input 파라미터 ↔ 프론트 fetchData params ↔ 백엔드 Controller/Service/Repository 전달 체인 매칭 확인 (프론트에만 있고 API로 안 보내는 필터, 백엔드에서 null로 무시하는 필터 점검)
10. SAZ 바이너리의 필터값(날짜 등)을 변경하며 mega.megafn.com:4050에 직접 요청 → Local API 동일 조건 결과와 건수 비교 — 날짜 범위를 점진적으로 넓혀가며 차이 추세로 로직 정합성 검증
    조직필터 스냅샷: 시작월도만 사용 → 날짜 범위 전체 월도의 사원 합집합 사용으로 변경 
    점포 미배정 사원 누락: directStoreCode가 빈값인 사원이 조직 조회에서 빠짐 → 빈값 사원도 포함     
    (전체 모듈 공통 적용)
11. 현재의 필터에서 시간범위를 다르게 하며(메가넷 서버에 요청하여 baseurl mega.megafn.com:4050,saz파일에서 request 정보 참고) 현재 로직이 더 확실하게 맞는지 검증해봐(1개월 6개월 12개월, 2023년, 2024년 2025년)

**캐싱 최적화 리팩토링 계획**
1. 계약관련 데이터를 조회함에 있어서 과거 직원의 스냅샷을 사용할 필요가 없다.
2. 왜냐하면 최신 스냅샷에서 includeRetired = true를 하고 getEmpOrgCodes하게 되면 
3. 계약마스터 데이터는 어차피 수금사원코드에서 현재 재직중인 사원이 물려받았기 때문에 다 조회가 된다.
4. 그래서 과거 스냅샷에서 사원코들 받아오는 것을 없애면 코드를 훨씬 단순화 시킬 수 있다. 
5. saz과 데이터 비교하며 검증
6. 현재의 필터에서 시간범위를 다르게 하며(메가넷 서버에 요청하여 baseurl mega.megafn.com:4050,saz파일에서 request 정보 참고) 현재 로직이 더 확실하게 맞는지 검증해봐(1개월 6개월 12개월, 2023년, 2024년 2025년)
7. 시간단축여부 검토 