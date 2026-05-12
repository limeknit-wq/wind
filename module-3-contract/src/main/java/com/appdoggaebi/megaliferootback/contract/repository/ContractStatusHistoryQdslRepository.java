package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractStatusHistory.contractStatusHistory;

@Slf4j
@Repository
public class ContractStatusHistoryQdslRepository {

    private static final int CHUNK_SIZE = 500;

    private final JPAQueryFactory queryFactory;

    public ContractStatusHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<ContractStatusHistory> findByInsuranceCompanyCodeAndPolicyNumber(
            String insuranceCompanyCode, String policyNumber) {
        return queryFactory
                .selectFrom(contractStatusHistory)
                .where(
                        contractStatusHistory.insuranceCompanyCode.eq(insuranceCompanyCode),
                        contractStatusHistory.policyNumber.eq(policyNumber)
                )
                .fetch();
    }

    public List<ContractStatusHistory> findByInsuranceCompanyCodeAndPolicyNumberOrderBySerialNumberDesc(
            String insuranceCompanyCode, String policyNumber) {
        return queryFactory
                .selectFrom(contractStatusHistory)
                .where(
                        contractStatusHistory.insuranceCompanyCode.eq(insuranceCompanyCode),
                        contractStatusHistory.policyNumber.eq(policyNumber)
                )
                .orderBy(contractStatusHistory.serialNumber.desc())
                .fetch();
    }

    /**
     * 복합키 리스트("보험사코드|증권번호") 기반 조회
     * — convertedP1stYear > 0 필터, serialNumber ASC 정렬
     * — 500건씩 청크 분할 (MSSQL 2100 파라미터 제한 대응)
     */
    public List<ContractStatusHistory> findByKeysWithConvertedPremium(List<String> keys) {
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

            queryFactory
                    .selectFrom(contractStatusHistory)
                    .where(orBuilder, contractStatusHistory.convertedP1stYear.gt(0L))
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
}
