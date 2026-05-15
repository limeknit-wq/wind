package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoContractMaster.autoContractMaster;

@Repository
public class AutoContractMasterQdslRepository {

    private static final int CHUNK_SIZE = 2000;
    private final JPAQueryFactory queryFactory;

    public AutoContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 자동차 계약 목록 조회 (필터 조건 적용)
     */
    public List<AutoContractMaster> search(
            String contractDateFrom, String contractDateTo,
            String insuranceCompanyCode, String contractStatus,
            String searchType, String searchValue,
            Collection<String> collectionEmployeeCodes) {

        // collectionEmployeeCodes IN절 → 2000개씩 청크 분할
        if (collectionEmployeeCodes != null && !collectionEmployeeCodes.isEmpty()) {
            List<String> codeList = new ArrayList<>(collectionEmployeeCodes);
            List<AutoContractMaster> result = new ArrayList<>();
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                BooleanBuilder conditions = new BooleanBuilder()
                        .and(checkContractDateFrom(contractDateFrom))
                        .and(checkContractDateTo(contractDateTo))
                        .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                        .and(checkContractStatus(contractStatus))
                        .and(checkSearch(searchType, searchValue))
                        .and(autoContractMaster.collectionEmployeeCode.in(chunk));
                result.addAll(queryFactory.selectFrom(autoContractMaster)
                        .where(conditions)
                        .orderBy(autoContractMaster.contractDate.desc())
                        .fetch());
            }
            return result;
        }

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkContractDateFrom(contractDateFrom))
                .and(checkContractDateTo(contractDateTo))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkContractStatus(contractStatus))
                .and(checkSearch(searchType, searchValue));

        return queryFactory.selectFrom(autoContractMaster)
                .where(conditions)
                .orderBy(autoContractMaster.contractDate.desc())
                .fetch();
    }

    /**
     * 만기 목록 조회 (보험종료일자 범위)
     */
    public List<AutoContractMaster> searchByInsuranceEndDate(String from, String to) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceEndDateFrom(from))
                .and(checkInsuranceEndDateTo(to));

        return queryFactory.selectFrom(autoContractMaster)
                .where(conditions)
                .fetch();
    }

    // --- private null-safe check methods ---

    private BooleanExpression checkContractDateFrom(String from) {
        return (from != null && !from.isEmpty()) ? autoContractMaster.contractDate.goe(from) : null;
    }

    private BooleanExpression checkContractDateTo(String to) {
        return (to != null && !to.isEmpty()) ? autoContractMaster.contractDate.loe(to) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String code) {
        return (code != null && !code.isEmpty()) ? autoContractMaster.insuranceCompanyCode.eq(code) : null;
    }

    private BooleanExpression checkContractStatus(String status) {
        return (status != null && !status.isEmpty()) ? autoContractMaster.contractStatus.eq(status) : null;
    }

    private BooleanExpression checkSearch(String searchType, String searchValue) {
        if (searchType == null || searchValue == null || searchValue.isEmpty()) {
            return null;
        }
        return switch (searchType) {
            case "증권번호" -> autoContractMaster.policyNumber.contains(searchValue);
            case "피보험자번호" -> autoContractMaster.insuredNumber.contains(searchValue);
            case "피보험자명" -> autoContractMaster.insuredName.contains(searchValue);
            case "차량번호" -> autoContractMaster.vehicleNumber.contains(searchValue);
            case "계약자명" -> autoContractMaster.contractorName.contains(searchValue);
            default -> null;
        };
    }

    private BooleanExpression checkInsuranceEndDateFrom(String from) {
        return (from != null && !from.isEmpty()) ? autoContractMaster.insuranceEndDate.goe(from) : null;
    }

    private BooleanExpression checkInsuranceEndDateTo(String to) {
        return (to != null && !to.isEmpty()) ? autoContractMaster.insuranceEndDate.loe(to) : null;
    }
}
