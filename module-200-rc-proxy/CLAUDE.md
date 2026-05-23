# module-200-rc-proxy

**rc** = root-common-back. 이 모듈은 megalife 앱이 root-common-back의 공통 데이터(뉴스, 향후 약관/보험DB/교육 등)를 **proxy**로 노출하기 위한 모듈이다.

## 왜 이 모듈이 존재하나

root-common-back은 **회사별 백엔드만 호출**할 수 있게 설계됨 (SG가 megalife EC2 SG, office IP만 허용 — 일반 브라우저는 차단). 따라서:

```
Browser (sbt-root.com)
  ↓ HTTPS, megalife의 CORS/JWT 적용
megalife-back (이 모듈)
  ↓ HTTP via VPC private (10.0.1.210:8080) 또는 EIP
root-common-back
  → RDS (rootcommon)
```

다른 회사(mecaline-back, livelife-back 등)도 자기 백엔드에 같은 패턴의 모듈을 만들어 root-common을 호출하게 된다.

## 모듈 구조

```
com.appdoggaebi.megaliferootback.rcproxy/
├── common/
│   ├── RootCommonProperties      — @ConfigurationProperties("root.common")
│   └── RcProxyConfig             — @EnableConfigurationProperties
└── news/
    ├── external/
    │   ├── RootCommonNewsClient  — WebClient, root-common /api/v1/news 호출
    │   └── dto/
    │       ├── RcNewsListItem    — root-common NewsListItem 매핑 (1:1 필드)
    │       └── RcNewsPage        — Spring Page<NewsListItem> JSON 매핑
    ├── service/NewsService       — passthrough
    └── controller/NewsController — GET /api/v1/news?keyword=&page=&size=
```

신규 도메인 추가 (예: 약관) 시:
1. `terms/external/RootCommonTermsClient.java` + DTOs 추가
2. `terms/service/TermsService.java` (passthrough)
3. `terms/controller/TermsController.java` — `/api/v1/terms` 같은 endpoint

## 환경 설정

```yaml
# application-rcproxy.yml
root:
  common:
    base-url: ${ROOT_COMMON_BASE_URL:http://10.0.1.210:8080}
    timeout-seconds: 10
```

- **로컬 개발**: `ROOT_COMMON_BASE_URL=http://54.116.155.213:8080` (root-common EIP). office IP whitelist 통과 필수
- **EC2 beta**: yml 기본값 `http://10.0.1.210:8080` (VPC private IP, 빠르고 안전)
- 키/시크릿 없음 (root-common은 현재 인증 없음)

## 컨벤션

- megalife의 기존 외부 클라이언트 패턴 그대로 (CodefClient, GeminiClient 미러)
  - `@Component` + 생성자에서 WebClient build (Bean 분리 안 함)
  - timeout/maxInMemorySize 등은 Properties로
- Controller는 root-common 응답 shape(`RcNewsPage`)를 그대로 패스스루. megalife 프론트의 axios interceptor가 Spring Page 구조를 이미 처리함
- DTO는 record + `@JsonIgnoreProperties(ignoreUnknown = true)` — root-common이 필드 추가해도 깨지지 않음

## 다운스트림 변경 대응

root-common-back의 응답 DTO 필드가 추가되면:
1. 여기 `RcNewsListItem` (또는 해당 DTO)에도 필드 추가
2. 컴파일/재시작
3. 프론트가 새 필드 쓰려면 `megalife-front/src/types/planner.ts`의 `PlannerNewsListItem` 도 동기화

root-common-back의 응답에서 필드가 **제거**되면:
- `@JsonIgnoreProperties` 덕에 RcDTO 컴파일은 안 깨짐
- 하지만 그 필드 의존 코드 (서비스/컨트롤러)는 깨질 수 있음
- 정기적으로 root-common 변경 로그 확인

## 디버깅 팁

- megalife-back 로컬에서 root-common 호출 안 되면 `ROOT_COMMON_BASE_URL` 확인 (private IP는 VPC 밖에서 못 씀)
- CORS 에러: megalife-back `ConfigSecurity.java` allowedOrigins에 프론트 포트 있는지 (5173~5178)
- root-common 자체가 죽으면 proxy도 5xx. EC2(`54.116.155.213`) 상태 먼저 확인
