package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMaster.contractMaster;
import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterCollectionTransferHistory.contractMasterCollectionTransferHistory;

/**
 * 수금이관이력 QueryDSL Repository
 * — LEFT JOIN: 계약마스터 + 사원마스터(이전/최종) → DB 1회 쿼리
 */
@Slf4j
@Repository
public class CollectionTransferHistoryQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CollectionTransferHistoryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    // Employee alias for previous/current collection employee
    private static final QEmployee prevEmployee = new QEmployee("prevEmployee");
    private static final QEmployee currEmployee = new QEmployee("currEmployee");

    /**
     * 수금이관이력 + 계약마스터 + 사원마스터 LEFT JOIN 조회
     * <p>
     * Tuple 인덱스:
     * 0~9:   이관이력 (insuranceCompanyCode, policyNumber, serialNumber, Category,
     *        CollectionEmployeeCode, CollectionEmployeeCode2, DateValue, colUnnamed,
     *        registerEmployeeCode, registerDate)
     * 10~22: 계약마스터 (productName, originalPremium, monthlyConvertedPremium,
     *        paymentCycle, contractDate, maturityDate, contractStatus, status,
     *        contractorName, insuredName, lastPaymentDate, lastPaymentMonth, recruitEmployeeCode)
     * 23~24: 사원명 (이전수금사원명, 최종수금사원명)
     */
    public List<Tuple> searchAllWithJoin(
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

        List<Tuple> result = queryFactory
                .select(
                        // 0~9: 이관이력
                        contractMasterCollectionTransferHistory.insuranceCompanyCode,   // 0
                        contractMasterCollectionTransferHistory.policyNumber,           // 1
                        contractMasterCollectionTransferHistory.serialNumber,           // 2
                        contractMasterCollectionTransferHistory.Category,               // 3
                        contractMasterCollectionTransferHistory.CollectionEmployeeCode, // 4
                        contractMasterCollectionTransferHistory.CollectionEmployeeCode2,// 5
                        contractMasterCollectionTransferHistory.DateValue,              // 6
                        contractMasterCollectionTransferHistory.colUnnamed,             // 7
                        contractMasterCollectionTransferHistory.registerEmployeeCode,   // 8
                        contractMasterCollectionTransferHistory.registerDate,           // 9
                        // 10~22: 계약마스터
                        contractMaster.productName,              // 10
                        contractMaster.originalPremium,          // 11
                        contractMaster.monthlyConvertedPremium,  // 12
                        contractMaster.paymentCycle,             // 13
                        contractMaster.contractDate,             // 14
                        contractMaster.maturityDate,             // 15
                        contractMaster.contractStatus,           // 16
                        contractMaster.Status,                   // 17
                        contractMaster.contractorName,           // 18
                        contractMaster.insuredName,              // 19
                        contractMaster.lastPaymentDate,          // 20
                        contractMaster.lastPaymentMonth,         // 21
                        contractMaster.recruitEmployeeCode,      // 22
                        // 23~24: 사원명
                        prevEmployee.employeeName,               // 23
                        currEmployee.employeeName                // 24
                )
                .from(contractMasterCollectionTransferHistory)
                .leftJoin(contractMaster)
                    .on(contractMasterCollectionTransferHistory.insuranceCompanyCode.eq(contractMaster.insuranceCompanyCode)
                        .and(contractMasterCollectionTransferHistory.policyNumber.eq(contractMaster.policyNumber)))
                .leftJoin(prevEmployee)
                    .on(contractMasterCollectionTransferHistory.CollectionEmployeeCode.eq(prevEmployee.employeeCode))
                .leftJoin(currEmployee)
                    .on(contractMasterCollectionTransferHistory.CollectionEmployeeCode2.eq(currEmployee.employeeCode))
                .where(conditions)
                .fetch();

        log.info("[PERF-TRANSFER-QDsl] searchAllWithJoin: {}ms, {}건",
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
