package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.NewContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;
import java.util.stream.Collectors;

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
     * 접수상태='정산' 고정, 조직필터는 모집인사원코드 IN절
     */
    public List<NewContractMaster> search(BooleanBuilder conditions,
            Collection<String> orgEmployeeCodes, int chunkSize) {
        if (orgEmployeeCodes == null || orgEmployeeCodes.isEmpty()) {
            // 조직필터 없음 → 전체 조회
            return queryFactory.selectFrom(newContractMaster)
                    .where(conditions)
                    .fetch();
        }

        // 청크 분할 (MSSQL 2100 파라미터 제한)
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<String, NewContractMaster> merged = new LinkedHashMap<>();
        long t0 = System.currentTimeMillis();

        for (int i = 0; i < codeList.size(); i += chunkSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
            BooleanBuilder chunkCondition = new BooleanBuilder(conditions)
                    .and(newContractMaster.recruitEmployeeCode.in(chunk));
            List<NewContractMaster> results = queryFactory.selectFrom(newContractMaster)
                    .where(chunkCondition)
                    .fetch();
            for (NewContractMaster r : results) {
                merged.putIfAbsent(r.getInsuranceCompanyCode() + "|" + r.getPolicyNumber(), r);
            }
        }

        log.info("[PERF] NewContractMaster search: {}ms, {}청크, {}건",
                System.currentTimeMillis() - t0,
                (codeList.size() + chunkSize - 1) / chunkSize,
                merged.size());
        return new ArrayList<>(merged.values());
    }

    // ── 필터 조건 ──

    public static BooleanExpression receptionStatusEq(String status) {
        return (status != null && !status.isEmpty())
                ? newContractMaster.receptionStatus.eq(status) : null;
    }

    public static BooleanExpression contractDateGoe(String date) {
        return (date != null && !date.isEmpty())
                ? newContractMaster.contractDate.goe(date) : null;
    }

    public static BooleanExpression contractDateLoe(String date) {
        return (date != null && !date.isEmpty())
                ? newContractMaster.contractDate.loe(date) : null;
    }

    public static BooleanExpression insuranceCompanyCodeEq(String code) {
        return (code != null && !code.isEmpty())
                ? newContractMaster.insuranceCompanyCode.eq(code) : null;
    }

    public static BooleanExpression insuranceTypeCodeFilter(String typeCode) {
        if (typeCode == null || typeCode.isEmpty()) return null;
        if ("life".equals(typeCode) || "생보".equals(typeCode)) {
            return newContractMaster.insuranceCompanyCode.startsWith("ISR1");
        }
        if ("nonlife".equals(typeCode) || "손보".equals(typeCode)) {
            return newContractMaster.insuranceCompanyCode.startsWith("ISR2");
        }
        return null;
    }

    public static BooleanExpression contractTypeEq(String type) {
        return (type != null && !type.isEmpty())
                ? newContractMaster.contractType.eq(type) : null;
    }

    public static BooleanExpression policyNumberEq(String pn) {
        return (pn != null && !pn.isEmpty())
                ? newContractMaster.policyNumber.eq(pn) : null;
    }

    public static BooleanExpression contractorNameLike(String name) {
        return (name != null && !name.isEmpty())
                ? newContractMaster.contractorName.contains(name) : null;
    }

    public static BooleanExpression insuredNameLike(String name) {
        return (name != null && !name.isEmpty())
                ? newContractMaster.insuredName.contains(name) : null;
    }
}
