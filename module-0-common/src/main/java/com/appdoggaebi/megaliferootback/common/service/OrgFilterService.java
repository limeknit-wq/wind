package com.appdoggaebi.megaliferootback.common.service;

import java.util.Set;

/**
 * 조직 필터 공통 서비스 인터페이스
 *
 * <p>모든 모듈의 목록 조회 API에서 '조직' 드롭다운 필터를 적용할 때 사용합니다.
 * 프론트엔드의 OrgFilter(4단계 조직 드롭다운)에서 선택된 점포코드(storeCode)를 받아
 * 해당 조직 및 하위 조직에 소속된 사원코드 Set을 반환합니다.</p>
 *
 * <h3>사용 흐름</h3>
 * <pre>
 *   1. 프론트: OrgFilter에서 4단계 중 가장 하위의 선택값(storeCode)을 API에 전달
 *   2. 컨트롤러: @RequestParam storeCode를 서비스에 전달
 *   3. 서비스: orgFilterService.resolveEmployeeCodesByStoreCode(storeCode) 호출
 *   4. JPA Specification에 .and(employeeCodeIn(orgEmployeeCodes)) 추가
 * </pre>
 *
 * <h3>사용 예시 (각 모듈의 Service 클래스에서)</h3>
 * <pre>{@code
 *   // 1. 주입
 *   private final OrgFilterService orgFilterService;
 *
 *   // 2. 조직 필터 적용
 *   Set<String> orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
 *
 *   Specification<MyEntity> spec = Specification
 *       .where(MySpecification.someFilter(value))
 *       .and(MySpecification.employeeCodeIn(orgEmployeeCodes));
 *       // → orgEmployeeCodes가 null이면 필터 무시, 비어있지 않으면 IN 조건 적용
 * }</pre>
 *
 * <h3>Specification 메서드 작성 패턴</h3>
 * <pre>{@code
 *   // 각 모듈의 Specification 클래스에 아래 패턴으로 추가
 *   public static Specification<MyEntity> employeeCodeIn(Collection<String> codes) {
 *       return (root, query, cb) ->
 *           codes != null && !codes.isEmpty()
 *               ? root.get("employeeCode").in(codes)  // 엔티티의 사원코드 필드명에 맞게 변경
 *               : null;  // null 반환 = 조건 무시
 *   }
 * }</pre>
 *
 * <h3>구현체</h3>
 * <p>module-2-hr의 {@code OrganizationService}가 이 인터페이스를 구현합니다.
 * 내부적으로 점포마스터(StoreMaster) 테이블의 directStoreCode 관계를 BFS 탐색하여
 * 하위 조직을 찾고, 해당 조직 소속 사원코드를 조회합니다.</p>
 *
 * @see com.appdoggaebi.megaliferootback.hr.service.OrganizationService
 */
public interface OrgFilterService {

    /**
     * storeCode 기준 해당 조직 + 모든 하위 조직의 점포코드 Set 반환
     *
     * <p>점포마스터 테이블의 directStoreCode(직상점포코드) 관계를 BFS로 탐색하여
     * 선택된 조직의 모든 자손 점포코드를 수집합니다. 자기 자신도 포함됩니다.</p>
     *
     * @param storeCode 기준 점포코드 (OrgFilter에서 선택된 값)
     * @return 해당 조직 + 하위 조직의 점포코드 Set. storeCode가 null/빈값이면 빈 Set 반환
     */
    Set<String> findDescendantStoreCodes(String storeCode);

    /**
     * storeCode 기준 해당 조직 + 모든 하위 조직 소속 사원코드 Set 반환
     *
     * <p>조직 필터의 핵심 메서드입니다. 아래 순서로 동작합니다:</p>
     * <ol>
     *   <li>findDescendantStoreCodes()로 하위 조직 점포코드 수집</li>
     *   <li>해당 점포코드들에 소속된 사원(Employee) 조회</li>
     *   <li>사원코드(employeeCode) Set으로 반환</li>
     * </ol>
     *
     * <p><b>반환값 규칙:</b></p>
     * <ul>
     *   <li>{@code null} → storeCode가 null/빈값 (조직 필터 미선택 = 필터 무시)</li>
     *   <li>비어있지 않은 Set → 해당 조직 소속 사원코드 목록 (IN 조건 적용)</li>
     *   <li>빈 Set → 해당 조직에 사원 없음 (결과 0건)</li>
     * </ul>
     *
     * @param storeCode 기준 점포코드 (OrgFilter에서 선택된 값)
     * @return 사원코드 Set 또는 null (null = 필터 미적용)
     */
    Set<String> resolveEmployeeCodesByStoreCode(String storeCode);
}
