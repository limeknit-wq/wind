package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionAccountTransferMegaNet;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayCommissionAccountTransferMegaNet.payCommissionAccountTransferMegaNet;

@Repository
public class PayCommissionAccountTransferMegaNetQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;

    public PayCommissionAccountTransferMegaNetQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 모든 조건을 BooleanBuilder로 동적 처리
     */
    public List<PayCommissionAccountTransferMegaNet> search(
            String performanceMonth,
            Collection<String> employeeCodes) {

        if (employeeCodes != null && !employeeCodes.isEmpty()) {
            List<String> codeList = new ArrayList<>(employeeCodes);
            List<PayCommissionAccountTransferMegaNet> result = new ArrayList<>();
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                BooleanBuilder conditions = new BooleanBuilder()
                        .and(checkPerformanceMonth(performanceMonth))
                        .and(payCommissionAccountTransferMegaNet.employeeCode.in(chunk));
                result.addAll(queryFactory.selectFrom(payCommissionAccountTransferMegaNet)
                        .where(conditions).fetch());
            }
            return result;
        }

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth));
        return queryFactory.selectFrom(payCommissionAccountTransferMegaNet)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null ? payCommissionAccountTransferMegaNet.performanceMonth.eq(performanceMonth) : null;
    }
}
