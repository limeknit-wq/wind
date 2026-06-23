package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractStatusHistory.contractStatusHistory;

@Repository
public class ContractStatusHistoryQdslRepository {

    private static final int CHUNK_SIZE = 500;

    private final JPAQueryFactory queryFactory;

    public ContractStatusHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 계약상태이력 조회 — null 파라미터는 조건에서 제외, serialNumber DESC 정렬
     */
    public List<ContractStatusHistory> search(
            String insuranceCompanyCode, String policyNumber) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkPolicyNumber(policyNumber));
        return queryFactory.selectFrom(contractStatusHistory)
                .where(conditions)
                .orderBy(contractStatusHistory.serialNumber.desc())
                .fetch();
    }

    /**
     * 복합키 리스트("보험사코드|증권번호") 기반 조회
     * — convertedP1stYear > 0 필터, serialNumber ASC 정렬
     * — 500건씩 청크 분할 (MSSQL 2100 파라미터 제한 대응)
     */
    public List<ContractStatusHistory> searchByKeysWithConvertedPremium(List<String> keys) {
        if (keys == null || keys.isEmpty()) {
            return Collections.emptyList();
        }

        LinkedHashMap<String, ContractStatusHistory> merged = new LinkedHashMap<>();

        for (int i = 0; i < keys.size(); i += CHUNK_SIZE) {
            List<String> chunk = keys.subList(i, Math.min(i + CHUNK_SIZE, keys.size()));

            BooleanBuilder orBuilder = new BooleanBuilder();
            for (String key : chunk) {
                String[] parts = key.split("\\|", 2);
                if (parts.length == 2) {
                    orBuilder.or(
                            contractStatusHistory.insuranceCompanyCode.eq(parts[0])
                                    .and(contractStatusHistory.policyNumber.eq(parts[1]))
                    );
                }
            }

            BooleanBuilder conditions = new BooleanBuilder()
                    .and(orBuilder)
                    .and(checkConvertedPremiumPositive());

            queryFactory
                    .selectFrom(contractStatusHistory)
                    .where(conditions)
                    .orderBy(contractStatusHistory.serialNumber.asc())
                    .fetch()
                    .forEach(c -> {
                        String k = c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber()
                                + "|" + c.getSerialNumber();
                        merged.putIfAbsent(k, c);
                    });
        }

        return new ArrayList<>(merged.values());
    }

    // ── BooleanExpression (private, null -> skip) ──

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank())
                ? contractStatusHistory.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return (policyNumber != null && !policyNumber.isBlank())
                ? contractStatusHistory.policyNumber.eq(policyNumber) : null;
    }

    private BooleanExpression checkConvertedPremiumPositive() {
        return contractStatusHistory.convertedP1stYear.gt(0L);
    }
}
