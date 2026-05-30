package com.appdoggaebi.megaliferootback.common.testEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TestOvFlatRateRuleRepository extends JpaRepository<TestOvFlatRateRule, Integer> {

    /** 지점코드로 조회 */
    List<TestOvFlatRateRule> findByStoreCode(String storeCode);

    /** 특정 계약일자 시점에 유효한 규정 조회 */
    @Query("SELECT r FROM TestOvFlatRateRule r " +
           "WHERE r.storeCode = :storeCode " +
           "AND r.startDate <= :contractDate " +
           "AND r.endDate >= :contractDate")
    List<TestOvFlatRateRule> findActiveRules(
            @Param("storeCode") String storeCode,
            @Param("contractDate") String contractDate);

    /** 특정 FC + 계약일자 + 보험사 매칭 (가장 구체적인 규정 조회) */
    @Query("SELECT r FROM TestOvFlatRateRule r " +
           "WHERE r.storeCode = :storeCode " +
           "AND (r.fcCode IS NULL OR r.fcCode = :fcCode) " +
           "AND (r.insuranceCompanyCode IS NULL OR r.insuranceCompanyCode = :insurerCode) " +
           "AND r.startDate <= :contractDate " +
           "AND r.endDate >= :contractDate " +
           "ORDER BY r.fcCode DESC, r.insuranceCompanyCode DESC")
    List<TestOvFlatRateRule> findMatchingRules(
            @Param("storeCode") String storeCode,
            @Param("fcCode") String fcCode,
            @Param("insurerCode") String insurerCode,
            @Param("contractDate") String contractDate);
}
