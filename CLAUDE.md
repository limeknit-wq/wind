백엔드 디렉토리 /Users/kimkinam/Desktop/spring/megalife-back
프론트 디렉토리 /Users/kimkinam/Desktop/react/megalife-front
조회 필터 위주로 비지니스 로직을 구현해야함
아직 POST 요청은 할 단계가 아님
필터에서 가장 많이 나오는것은 조직 
조직은 4단계로 구성
1단계 메가라이프, 메가다이렉트, 메가웰스,메가라이프,우리나라,인슈에셋,금융프라자,푸른에셋......
2단계 메가라이프 : 씨제이1본부, 씨제이2본부......
     메가다이랙트 : ......
3단계 씨제이1본부 : 메가라이프청주....
4단계 메가라이프청주 : 비지니스, 증평, 임진, 플레티넘....

이 단계별로 거의 모든 페이지에서 필터에서 이 단계가 쓰임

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

11