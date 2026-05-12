package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.StringPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterCollectionTransferHistory.contractMasterCollectionTransferHistory;

/**
 * 수금이관이력 QueryDSL Repository
 * — 현재는 단순 조건 검색 (조직필터 IN절 청크 미사용)
 */
@Slf4j
@Repository
public class CollectionTransferHistoryQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CollectionTransferHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 수금이관이력 조건 검색
     *
     * @param transferDateFrom     이관일자 시작 (YYYY-MM-DD 또는 YYYYMMDD)
     * @param transferDateTo       이관일자 종료
     * @param transferReason       이관사유 (LIKE 검색)
     * @param sentEmployeeCode     이전 수금사원코드 (eq)
     * @param receivedEmployeeCode 최종 수금사원코드 (eq)
     */
    public List<ContractMasterCollectionTransferHistory> searchAll(
            String transferDateFrom,
            String transferDateTo,
            String transferReason,
            String sentEmployeeCode,
            String receivedEmployeeCode) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder where = new BooleanBuilder();

        BooleanExpression dateCond = transferDateBetween(transferDateFrom, transferDateTo);
        if (dateCond != null) where.and(dateCond);

        where.and(likeIfPresent(contractMasterCollectionTransferHistory.colUnnamed, transferReason));
        where.and(eqIfPresent(contractMasterCollectionTransferHistory.CollectionEmployeeCode, sentEmployeeCode));
        where.and(eqIfPresent(contractMasterCollectionTransferHistory.CollectionEmployeeCode2, receivedEmployeeCode));

        List<ContractMasterCollectionTransferHistory> result = queryFactory
                .selectFrom(contractMasterCollectionTransferHistory)
                .where(where)
                .fetch();

        log.info("[PERF-TRANSFER-QDsl] searchAll: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ── static helpers ──────────────────────────────────────────

    private static BooleanExpression eqIfPresent(StringPath path, String value) {
        if (value == null || value.isBlank()) return null;
        return path.eq(value);
    }

    private static BooleanExpression likeIfPresent(StringPath path, String value) {
        if (value == null || value.isBlank()) return null;
        return path.contains(value);
    }

    /**
     * 이관일자 between — "-" 제거하여 YYYYMMDD 형식으로 비교
     */
    private static BooleanExpression transferDateBetween(String from, String to) {
        String f = stripDash(from);
        String t = stripDash(to);

        if (f != null && t != null) {
            return contractMasterCollectionTransferHistory.DateValue.goe(f)
                    .and(contractMasterCollectionTransferHistory.DateValue.loe(t));
        }
        if (f != null) {
            return contractMasterCollectionTransferHistory.DateValue.goe(f);
        }
        if (t != null) {
            return contractMasterCollectionTransferHistory.DateValue.loe(t);
        }
        return null;
    }

    private static String stripDash(String s) {
        if (s == null || s.isBlank()) return null;
        return s.replace("-", "");
    }
}
