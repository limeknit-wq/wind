package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterGa.contractMasterGa;

/**
 * 계약마스터_GA QueryDSL Repository
 * — MSSQL 2100 파라미터 제한 대응: 500건씩 청크 분할
 */
@Slf4j
@Repository
public class ContractMasterGaQdslRepository {

    private static final int CHUNK_SIZE = 500;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public ContractMasterGaQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 계약현황 전체 조회 — null 파라미터는 조건에서 제외, orgEmployeeCodes는 자동 청크 분할
     */
    public List<ContractMasterGa> search(
            String partnerCompany, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractor, String insured,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productCategory,
            String paymentMethod, String managementMode,
            Set<String> orgEmployeeCodes, boolean simpleRegistrationOnly) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(checkPartnerCompany(partnerCompany))
                .and(checkPolicyNumber(policyNumber))
                .and(checkContractStatus(contractStatus))
                .and(checkProductCategory(productCategory))
                .and(checkPaymentMethod(paymentMethod))
                .and(checkRecruitEmployeeCode(recruitEmployeeCode))
                .and(checkCollectionEmployeeCode(collectionEmployeeCode))
                .and(checkContractDateRange(contractDateFrom, contractDateTo))
                .and(checkContractType(contractType))
                .and(checkInsuranceTypeCode(insuranceTypeCode))
                .and(checkContractor(contractor))
                .and(checkInsured(insured));

        if (simpleRegistrationOnly) {
            base.and(contractMasterGa.RegisterDate.isNotNull()
                    .and(contractMasterGa.RegisterDate.ne("")));
        }

        // 조직필터 없음 → 단일 쿼리
        if (orgEmployeeCodes == null) {
            List<ContractMasterGa> result = queryFactory
                    .selectFrom(contractMasterGa).where(base).fetch();
            log.info("[PERF-GA-QDsl] search 조직필터없음: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }
        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한)
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<Integer, ContractMasterGa> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        // Hibernate persistence context clear + read-only mode
        em.clear();
        org.hibernate.Session session = em.unwrap(org.hibernate.Session.class);
        session.setDefaultReadOnly(true);

        // OR 모드: 수금+모집 양쪽 IN → 파라미터 2배이므로 청크 절반
        int effectiveChunkSize = ("1".equals(managementMode) || "2".equals(managementMode))
                ? CHUNK_SIZE : Math.min(CHUNK_SIZE, 250);

        for (int i = 0; i < codeList.size(); i += effectiveChunkSize) {
            List<String> chunk = codeList.subList(i, Math.min(i + effectiveChunkSize, codeList.size()));
            long ct0 = System.currentTimeMillis();

            BooleanExpression orgCondition;
            if ("2".equals(managementMode)) {
                orgCondition = contractMasterGa.recruitEmployeeCode.in(chunk);
            } else if ("1".equals(managementMode)) {
                orgCondition = contractMasterGa.collectionEmployeeCode.in(chunk);
            } else {
                orgCondition = contractMasterGa.collectionEmployeeCode.in(chunk)
                        .or(contractMasterGa.recruitEmployeeCode.in(chunk));
            }

            queryFactory.selectFrom(contractMasterGa)
                    .where(base, orgCondition)
                    .fetch()
                    .forEach(c -> merged.putIfAbsent(c.getContractCode(), c));
            chunkCount++;
            log.info("[PERF-GA-QDsl] chunk#{} {}건 mode={}: {}ms",
                    chunkCount, chunk.size(), managementMode, System.currentTimeMillis() - ct0);
        }

        log.info("[PERF-GA-QDsl] 전체: {}ms, {}청크, {}건, mode={}",
                System.currentTimeMillis() - t0, chunkCount, merged.size(), managementMode);
        return new ArrayList<>(merged.values());
    }

    @Transactional
    public ContractMasterGa save(ContractMasterGa entity) {
        return em.merge(entity);
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkPartnerCompany(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.partnerCompany.eq(val) : null;
    }

    private BooleanExpression checkPolicyNumber(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.policyNumber.eq(val) : null;
    }

    private BooleanExpression checkContractStatus(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.contractStatus.eq(val) : null;
    }

    private BooleanExpression checkContractType(String val) {
        if (val == null || val.isBlank()) return null;
        // MegaNet: contractType=장기 조회 시 NULL도 포함
        return contractMasterGa.contractType.eq(val).or(contractMasterGa.contractType.isNull());
    }

    private BooleanExpression checkInsuranceTypeCode(String val) {
        if (val == null || val.isBlank()) return null;
        if ("life".equals(val)) return contractMasterGa.insuranceTypeCode.startsWith("ISR1");
        if ("nonlife".equals(val)) return contractMasterGa.insuranceTypeCode.startsWith("ISR2");
        return null;
    }

    private BooleanExpression checkContractor(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.contractor.contains(val) : null;
    }

    private BooleanExpression checkInsured(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.insured.contains(val) : null;
    }

    private BooleanExpression checkRecruitEmployeeCode(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.recruitEmployeeCode.eq(val) : null;
    }

    private BooleanExpression checkCollectionEmployeeCode(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.collectionEmployeeCode.eq(val) : null;
    }

    private BooleanExpression checkProductCategory(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.productCategory.eq(val) : null;
    }

    private BooleanExpression checkPaymentMethod(String val) {
        return (val != null && !val.isBlank()) ? contractMasterGa.paymentMethod.eq(val) : null;
    }

    private BooleanExpression checkContractDateRange(String from, String to) {
        String f = (from != null && !from.isBlank()) ? from.replace("-", "") : null;
        String t = (to != null && !to.isBlank()) ? to.replace("-", "") : null;

        if (f != null && t != null) {
            return contractMasterGa.contractDate.goe(f).and(contractMasterGa.contractDate.loe(t));
        }
        if (f != null) return contractMasterGa.contractDate.goe(f);
        if (t != null) return contractMasterGa.contractDate.loe(t);
        return null;
    }
}
