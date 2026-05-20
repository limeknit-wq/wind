package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.NewContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QNewContractMaster.newContractMaster;

@Repository
@Slf4j
public class NewContractMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public NewContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 신계약마감 조회 — 신계약마스터 기반
     * 조직필터: 신계약마스터.모집인사원코드 IN (orgEmployeeCodes)
     * (신계약마스터에 수금사원코드 컬럼 없음 — 계약마스터 EXISTS 서브쿼리 불필요)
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
            Collection<String> orgEmployeeCodes,
            int chunkSize) {

        BooleanBuilder base = new BooleanBuilder()
                .and(receptionStatusEq(receptionStatus))
                .and(contractDateGoe(contractDateFrom))
                .and(contractDateLoe(contractDateTo))
                .and(insuranceCompanyCodeEq(insuranceCompanyCode))
                .and(insuranceTypeCodeFilter(insuranceTypeCode))
                .and(contractTypeEq(contractType))
                .and(policyNumberEq(policyNumber))
                .and(contractorNameLike(contractorName))
                .and(insuredNameLike(insuredName));

        if (orgEmployeeCodes == null || orgEmployeeCodes.isEmpty()) {
            return queryFactory.selectFrom(newContractMaster)
                    .where(base)
                    .fetch();
        }

        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, NewContractMaster> merged = new LinkedHashMap<>();
        long t0 = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += chunkSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
            BooleanBuilder chunkCondition = new BooleanBuilder(base);
            chunkCondition.and(newContractMaster.recruitEmployeeCode.in(chunk));

            List<NewContractMaster> results = queryFactory.selectFrom(newContractMaster)
                    .where(chunkCondition)
                    .fetch();
            for (NewContractMaster r : results) {
                merged.putIfAbsent(r.getInsuranceCompanyCode() + "|" + r.getPolicyNumber(), r);
            }
        }

        log.info("[PERF] NewContractMaster search(모집사원): {}ms, {}청크, {}건",
                System.currentTimeMillis() - t0,
                (codeList.size() + chunkSize - 1) / chunkSize,
                merged.size());
        return new ArrayList<>(merged.values());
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
}
