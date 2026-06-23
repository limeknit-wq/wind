package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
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

    /**
     * 통합 검색 — 보험사코드 + 증권번호 IN절 (CHUNK 대응)
     */
    public List<CommissionShareHolder> search(
            String insuranceCompanyCode,
            List<String> policyNumbers) {

        if (policyNumbers == null || policyNumbers.isEmpty()) return Collections.emptyList();

        List<CommissionShareHolder> result = new ArrayList<>();
        for (int i = 0; i < policyNumbers.size(); i += CHUNK_SIZE) {
            List<String> chunk = policyNumbers.subList(i, Math.min(i + CHUNK_SIZE, policyNumbers.size()));
            BooleanBuilder conditions = new BooleanBuilder()
                    .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                    .and(commissionShareHolder.policyNumber.in(chunk));
            result.addAll(queryFactory.selectFrom(commissionShareHolder)
                    .where(conditions).fetch());
        }
        return result;
    }

    /**
     * 전체 조회 — 수수료공유자 테이블이 ~57K건으로 소량이므로 전체 로드 가능
     */
    public List<CommissionShareHolder> findAll() {
        return queryFactory.selectFrom(commissionShareHolder).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return insuranceCompanyCode != null ? commissionShareHolder.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }
}
