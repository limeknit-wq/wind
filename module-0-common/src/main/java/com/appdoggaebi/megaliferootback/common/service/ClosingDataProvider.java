package com.appdoggaebi.megaliferootback.common.service;

import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 마감 데이터 캐시 조회 인터페이스.
 *
 * <p>module-9-system의 ClosingDataCacheService가 구현체.
 * module-2-hr 등 순환 의존성 문제로 직접 참조 불가한 모듈에서 사용.</p>
 */
public interface ClosingDataProvider {

    /**
     * 메가라이프 전용 모드 안전망: storeCode 가 비어있으면 메가라이프 점포코드로 치환한다.
     * 모드가 꺼져 있으면(기본) 입력값을 그대로 반환하므로 기존 동작에 영향이 없다.
     * 조직필터를 거치는 모든 조회의 blank storeCode → 전 회사 노출을 차단하는 데 사용.
     */
    default String resolveStoreCode(String storeCode) { return storeCode; }

    /** 하위 점포코드 전체 (BFS, 자기 자신 포함) */
    Set<String> getOrgStoreCodes(String storeCode);

    /** 하위 조직 소속 사원코드 Set */
    Set<String> getOrgEmployeeCodes(String storeCode, boolean includeRetired);

    /** 점포 정보변경이력 조회 — List<Map> 형태로 반환 (순환 의존성 회피) */
    List<Map<String, String>> getStoreInfoChangeHistory(String storeCode);

    /** 사원의 재직구분명 조회 (SY_마감_사원마스터 최신 월도 캐시) */
    default String getEmploymentTypeName(String employeeCode) { return null; }

    /** 사원의 권한명 조회 (SY_마감_사원마스터 최신 월도 캐시) */
    default String getAuthorityName(String employeeCode) { return null; }
}
