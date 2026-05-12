package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoContractMaster.autoContractMaster;

@Repository
public class AutoContractMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public AutoContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<AutoContractMaster> findWithFilters(
            String contractDateFrom, String contractDateTo,
            String storeCode, String insuranceCompanyCode,
            String contractStatus, String fcType,
            String searchType, String searchValue) {

        BooleanBuilder builder = new BooleanBuilder();

        if (contractDateFrom != null && !contractDateFrom.isEmpty()) {
            builder.and(autoContractMaster.contractDate.goe(contractDateFrom));
        }
        if (contractDateTo != null && !contractDateTo.isEmpty()) {
            builder.and(autoContractMaster.contractDate.loe(contractDateTo));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            builder.and(autoContractMaster.insuranceCompanyCode.eq(insuranceCompanyCode));
        }
        if (contractStatus != null && !contractStatus.isEmpty()) {
            builder.and(autoContractMaster.contractStatus.eq(contractStatus));
        }
        // 직접입력 검색
        if (searchType != null && searchValue != null && !searchValue.isEmpty()) {
            switch (searchType) {
                case "증권번호" -> builder.and(autoContractMaster.policyNumber.contains(searchValue));
                case "피보험자번호" -> builder.and(autoContractMaster.insuredNumber.contains(searchValue));
                case "피보험자명" -> builder.and(autoContractMaster.insuredName.contains(searchValue));
                case "차량번호" -> builder.and(autoContractMaster.vehicleNumber.contains(searchValue));
                case "계약자명" -> builder.and(autoContractMaster.contractorName.contains(searchValue));
            }
        }

        return queryFactory.selectFrom(autoContractMaster)
                .where(builder)
                .orderBy(autoContractMaster.contractDate.desc())
                .fetch();
    }

    public List<AutoContractMaster> findByContractDateBetween(String from, String to) {
        return queryFactory.selectFrom(autoContractMaster)
                .where(autoContractMaster.contractDate.goe(from),
                       autoContractMaster.contractDate.loe(to))
                .fetch();
    }

    public List<AutoContractMaster> findByInsuranceEndDateBetween(String from, String to) {
        return queryFactory.selectFrom(autoContractMaster)
                .where(autoContractMaster.insuranceEndDate.goe(from),
                       autoContractMaster.insuranceEndDate.loe(to))
                .fetch();
    }

    public List<AutoContractMaster> findByCollectionEmployeeCodeIn(Collection<String> codes) {
        return queryFactory.selectFrom(autoContractMaster)
                .where(autoContractMaster.collectionEmployeeCode.in(codes))
                .fetch();
    }
}
