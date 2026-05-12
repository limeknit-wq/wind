package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionShareHolder.commissionShareHolder;

/**
 * 수수료공유자 QueryDSL Repository
 * — MSSQL 2100 파라미터 제한 대응: 2000건씩 청크 분할
 */
@Slf4j
@Repository("commissionShareHolderQdslRepository2")
public class CommissionShareHolderQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;

    public CommissionShareHolderQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CommissionShareHolder> findByInsuranceCompanyCodeAndPolicyNumberIn(String insuranceCompanyCode, List<String> policyNumbers) {
        if (policyNumbers == null || policyNumbers.isEmpty()) return Collections.emptyList();

        List<CommissionShareHolder> result = new ArrayList<>();
        for (int i = 0; i < policyNumbers.size(); i += CHUNK_SIZE) {
            List<String> chunk = policyNumbers.subList(i, Math.min(i + CHUNK_SIZE, policyNumbers.size()));
            result.addAll(queryFactory.selectFrom(commissionShareHolder)
                    .where(commissionShareHolder.insuranceCompanyCode.eq(insuranceCompanyCode),
                           commissionShareHolder.policyNumber.in(chunk))
                    .fetch());
        }
        return result;
    }

    public List<CommissionShareHolder> findByPolicyNumberIn(List<String> policyNumbers) {
        if (policyNumbers == null || policyNumbers.isEmpty()) return Collections.emptyList();

        List<CommissionShareHolder> result = new ArrayList<>();
        for (int i = 0; i < policyNumbers.size(); i += CHUNK_SIZE) {
            List<String> chunk = policyNumbers.subList(i, Math.min(i + CHUNK_SIZE, policyNumbers.size()));
            result.addAll(queryFactory.selectFrom(commissionShareHolder)
                    .where(commissionShareHolder.policyNumber.in(chunk))
                    .fetch());
        }
        return result;
    }
}
