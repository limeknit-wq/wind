package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterCollectionTransferHistory.contractMasterCollectionTransferHistory;

/**
 * 수금이관이력 QueryDSL Repository
 */
@Slf4j
@Repository
public class CollectionTransferHistoryQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CollectionTransferHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 수금이관이력 조건 검색 — null 파라미터는 조건에서 제외
     */
    public List<ContractMasterCollectionTransferHistory> searchAll(
            String transferDateFrom,
            String transferDateTo,
            String transferReason,
            String sentEmployeeCode,
            String receivedEmployeeCode) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkTransferDateRange(transferDateFrom, transferDateTo))
                .and(checkTransferReason(transferReason))
                .and(checkSentEmployeeCode(sentEmployeeCode))
                .and(checkReceivedEmployeeCode(receivedEmployeeCode));

        List<ContractMasterCollectionTransferHistory> result = queryFactory
                .selectFrom(contractMasterCollectionTransferHistory)
                .where(conditions)
                .fetch();

        log.info("[PERF-TRANSFER-QDsl] searchAll: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ── BooleanExpression (private, null -> skip) ──

    /** 이관일자 between — "-" 제거하여 YYYYMMDD 형식으로 비교 */
    private BooleanExpression checkTransferDateRange(String from, String to) {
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

    private BooleanExpression checkTransferReason(String transferReason) {
        return (transferReason != null && !transferReason.isBlank())
                ? contractMasterCollectionTransferHistory.colUnnamed.contains(transferReason) : null;
    }

    private BooleanExpression checkSentEmployeeCode(String sentEmployeeCode) {
        return (sentEmployeeCode != null && !sentEmployeeCode.isBlank())
                ? contractMasterCollectionTransferHistory.CollectionEmployeeCode.eq(sentEmployeeCode) : null;
    }

    private BooleanExpression checkReceivedEmployeeCode(String receivedEmployeeCode) {
        return (receivedEmployeeCode != null && !receivedEmployeeCode.isBlank())
                ? contractMasterCollectionTransferHistory.CollectionEmployeeCode2.eq(receivedEmployeeCode) : null;
    }

    private static String stripDash(String s) {
        if (s == null || s.isBlank()) return null;
        return s.replace("-", "");
    }
}
