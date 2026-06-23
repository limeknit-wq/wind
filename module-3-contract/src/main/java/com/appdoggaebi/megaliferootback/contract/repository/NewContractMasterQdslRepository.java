package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.NewContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QNewContractMaster.newContractMaster;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

@Repository
@Slf4j
public class NewContractMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public NewContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 신계약마감 조회 — 서브쿼리 방식 (chunk 불필요)
     * <p>
     * 조직필터:
     * WHERE 모집인사원코드 IN (
     * SELECT 사원코드 FROM SY_마감_사원마스터
     * WHERE 업적년월 = :latestMonth
     * AND 직상점포코드 IN (:storeCodes)
     * )
     * <p>
     * storeCodes = BFS로 수집된 하위 점포코드 목록 (수십~수백 개)
     * DB 내부 서브쿼리이므로 MSSQL 2100 파라미터 제한과 무관
     */
    public List<NewContractMaster> search(
            String receptionStatus,
            String contractDateFrom,
            String contractDateTo,
            String insuranceCompanyCode,
            String insuranceTypeCode,
            String contractType,
            String policyNumber,
            String contractorName,
            String insuredName,
            String recruitEmployeeCode,
            String contractStatus,
            Collection<String> orgStoreCodes,
            String latestMonth) {

        BooleanBuilder base = new BooleanBuilder()
                .and(receptionStatusEq(receptionStatus))
                .and(contractDateGoe(contractDateFrom))
                .and(contractDateLoe(contractDateTo))
                .and(insuranceCompanyCodeEq(insuranceCompanyCode))
                .and(insuranceTypeCodeFilter(insuranceTypeCode))
                .and(contractTypeEq(contractType))
                .and(policyNumberEq(policyNumber))
                .and(contractorNameLike(contractorName))
                .and(insuredNameLike(insuredName))
                .and(recruitEmployeeCodeEq(recruitEmployeeCode))
                .and(contractStatusEq(contractStatus));

        // 조직 필터: 서브쿼리 — MSSQL IN절 2100 파라미터 제한 대응 (2000개씩 chunk)
        if (orgStoreCodes != null && !orgStoreCodes.isEmpty()) {
            List<String> storeList = new ArrayList<>(orgStoreCodes);
            int chunkSize = 2000;
            if (storeList.size() <= chunkSize) {
                // 2000개 이하면 1회 서브쿼리
                base.and(newContractMaster.recruitEmployeeCode.in(
                        JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                                .from(syClosingEmployeeMaster)
                                .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                        .and(syClosingEmployeeMaster.directStoreCode.in(storeList)))));
            } else {
                // 2000개 초과면 chunk별 서브쿼리 OR 결합
                BooleanBuilder orgFilter = new BooleanBuilder();
                for (int i = 0; i < storeList.size(); i += chunkSize) {
                    List<String> chunk = storeList.subList(i, Math.min(i + chunkSize, storeList.size()));
                    orgFilter.or(newContractMaster.recruitEmployeeCode.in(
                            JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                                    .from(syClosingEmployeeMaster)
                                    .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                            .and(syClosingEmployeeMaster.directStoreCode.in(chunk)))));
                }
                base.and(orgFilter);
            }
        }

        long t0 = System.currentTimeMillis();
        List<NewContractMaster> result = queryFactory.selectFrom(newContractMaster)
                .where(base)
                .fetch();

        log.info("[PERF] NewContractMaster search(서브쿼리): {}ms, 점포{}개, {}건",
                System.currentTimeMillis() - t0,
                orgStoreCodes != null ? orgStoreCodes.size() : 0,
                result.size());
        return result;
    }

    // ── BooleanExpression ──

    private BooleanExpression receptionStatusEq(String status) {
        return (status != null && !status.isEmpty())
                ? newContractMaster.receptionStatus.eq(status) : null;
    }

    private BooleanExpression contractDateGoe(String date) {
        return (date != null && !date.isEmpty())
                ? newContractMaster.contractDate.goe(date) : null;
    }

    private BooleanExpression contractDateLoe(String date) {
        return (date != null && !date.isEmpty())
                ? newContractMaster.contractDate.loe(date) : null;
    }

    private BooleanExpression insuranceCompanyCodeEq(String code) {
        return (code != null && !code.isEmpty())
                ? newContractMaster.insuranceCompanyCode.eq(code) : null;
    }

    private BooleanExpression insuranceTypeCodeFilter(String typeCode) {
        if (typeCode == null || typeCode.isEmpty()) return null;
        if ("life".equals(typeCode) || "생보".equals(typeCode)) {
            return newContractMaster.insuranceCompanyCode.startsWith("ISR1");
        }
        if ("nonlife".equals(typeCode) || "손보".equals(typeCode)) {
            return newContractMaster.insuranceCompanyCode.startsWith("ISR2");
        }
        return null;
    }

    private BooleanExpression contractTypeEq(String type) {
        return (type != null && !type.isEmpty())
                ? newContractMaster.contractType.eq(type) : null;
    }

    private BooleanExpression policyNumberEq(String pn) {
        return (pn != null && !pn.isEmpty())
                ? newContractMaster.policyNumber.eq(pn) : null;
    }

    private BooleanExpression contractorNameLike(String name) {
        return (name != null && !name.isEmpty())
                ? newContractMaster.contractorName.contains(name) : null;
    }

    private BooleanExpression insuredNameLike(String name) {
        return (name != null && !name.isEmpty())
                ? newContractMaster.insuredName.contains(name) : null;
    }

    private BooleanExpression recruitEmployeeCodeEq(String code) {
        return (code != null && !code.isEmpty())
                ? newContractMaster.recruitEmployeeCode.eq(code) : null;
    }

    private BooleanExpression contractStatusEq(String status) {
        return (status != null && !status.isEmpty())
                ? newContractMaster.contractStatus.eq(status) : null;
    }
}
