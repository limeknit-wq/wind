package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa2V;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterGa2V.contractMasterGa2V;

/**
 * 계약마스터_GA_2V 뷰 QueryDSL Repository
 * <p>
 * SP P_통계_영업일보_총괄 사업단 모드 (L109-145):
 * FROM 계약마스터_GA_2V A
 * INNER JOIN F_ORG_TOPDOWN(@점포코드) B ON A.수금_직상점포 = B.점포코드
 * WHERE 계약일자 BETWEEN @시작 AND @종료
 * AND 보험사구분 LIKE ... AND 보험사코드 LIKE ...
 * AND 수금사원코드 LIKE ... AND 계약상태 LIKE ... AND 납입방법 LIKE ...
 */
@Slf4j
@Repository
public class ContractMasterGa2VQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ContractMasterGa2VQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 영업일보 사업단 모드용 조회
     * 조직필터: 수금_직상점포 IN (F_ORG_TopDown 하위 점포코드)
     */
    public List<ContractMasterGa2V> search(
            String contractDateFrom, String contractDateTo,
            String insurerType, String insuranceCompanyCode,
            String employeeCode, String contractStatus,
            String paymentMethod, String contractType,
            Set<String> orgStoreCodes) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkContractDateRange(contractDateFrom, contractDateTo))
                .and(checkInsurerType(insurerType))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkCollectionEmployeeCode(employeeCode))
                .and(checkContractStatus(contractStatus))
                .and(checkPaymentMethod(paymentMethod))
                .and(checkContractType(contractType))
                .and(checkOrgFilter(orgStoreCodes));

        List<ContractMasterGa2V> results = queryFactory.selectFrom(contractMasterGa2V)
                .where(builder)
                .fetch();

        long t1 = System.currentTimeMillis();
        log.info("[PERF] GA_2V searchForDailyReport: {}ms, {}건", t1 - t0, results.size());
        return results;
    }

    // ── 헬퍼 메서드 (기존 GA Repository 패턴과 동일) ──

    private BooleanExpression checkContractDateRange(String from, String to) {
        String f = (from != null && !from.isBlank()) ? from.replace("-", "") : null;
        String t = (to != null && !to.isBlank()) ? to.replace("-", "") : null;
        if (f != null && t != null) {
            return contractMasterGa2V.contractDate.goe(f).and(contractMasterGa2V.contractDate.loe(t));
        }
        if (f != null) return contractMasterGa2V.contractDate.goe(f);
        if (t != null) return contractMasterGa2V.contractDate.loe(t);
        return null;
    }

    /**
     * SP: 보험사구분 LIKE CASE @보험사구분 WHEN 'L' THEN '생보' WHEN 'N' THEN '손보'
     */
    private BooleanExpression checkInsurerType(String val) {
        if (val == null || val.isBlank()) return null;
        if ("생보".equals(val) || "L".equals(val)) {
            return contractMasterGa2V.insurerType.in("생보", "L");
        }
        if ("손보".equals(val) || "N".equals(val)) {
            return contractMasterGa2V.insurerType.in("손보", "N");
        }
        return null;
    }

    /**
     * SP: 보험사코드 LIKE CASE WHEN 'ISR100' THEN 'ISR1%' WHEN 'ISR200' THEN 'ISR2%' ELSE @코드+'%'
     */
    private BooleanExpression checkInsuranceCompanyCode(String val) {
        if (val == null || val.isBlank()) return null;
        if ("ISR100".equals(val) || "ISR1".equals(val))
            return contractMasterGa2V.insuranceCompanyCode.startsWith("ISR1");
        if ("ISR200".equals(val) || "ISR2".equals(val))
            return contractMasterGa2V.insuranceCompanyCode.startsWith("ISR2");
        if (val.length() <= 4) return contractMasterGa2V.insuranceCompanyCode.startsWith(val);
        return contractMasterGa2V.insuranceCompanyCode.eq(val);
    }

    /**
     * SP: 수금사원코드 LIKE @사원코드 + '%'
     */
    private BooleanExpression checkCollectionEmployeeCode(String val) {
        if (val == null || val.isBlank()) return null;
        return contractMasterGa2V.collectionEmployeeCode.startsWith(val);
    }

    /**
     * SP: 계약상태 LIKE @계약상태 + '%'
     */
    private BooleanExpression checkContractStatus(String val) {
        if (val == null || val.isBlank()) return null;
        return contractMasterGa2V.contractStatus.startsWith(val);
    }

    /**
     * SP: 납입방법 LIKE @납입방법 + '%'
     */
    private BooleanExpression checkPaymentMethod(String val) {
        if (val == null || val.isBlank()) return null;
        return contractMasterGa2V.paymentMethod.startsWith(val);
    }

    /**
     * SP: 상품구분 필터 (장기=자동차/일반 제외, 자동차/일반=해당만)
     */
    private BooleanExpression checkContractType(String val) {
        if (val == null || val.isBlank()) return null;
        if ("장기".equals(val)) return contractMasterGa2V.contractType.notIn("자동차", "일반");
        return contractMasterGa2V.contractType.eq(val);
    }

    /**
     * 조직필터: 수금_직상점포 IN (하위 점포코드) — MSSQL IN절 2100 제한 청크 분할
     */
    private BooleanBuilder checkOrgFilter(Set<String> orgStoreCodes) {
        if (orgStoreCodes == null || orgStoreCodes.isEmpty()) return null;
        List<String> codes = new ArrayList<>(orgStoreCodes);
        BooleanBuilder or = new BooleanBuilder();
        for (int i = 0; i < codes.size(); i += 2000) {
            or.or(contractMasterGa2V.collectionDirectStore.in(codes.subList(i, Math.min(i + 2000, codes.size()))));
        }
        return or;
    }
}
