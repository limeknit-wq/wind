package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.*;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskHJJGHistory.riskHJJGHistory;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJSDGSGS.riskJSDGSGS;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskOChRateDetail.riskOChRateDetail;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskOChRate.riskOChRate;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRmsEmployeeGuarantee.rmsEmployeeGuarantee;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskGSContract.riskGSContract;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskOSOOJ.riskOSOOJ;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskMJJSGJSO.riskMJJSGJSO;

@Repository
public class ComplianceGenericQdslRepository {

    private final JPAQueryFactory queryFactory;

    public ComplianceGenericQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskHJJGHistory> searchFieldInspection(String employeeCode, String inspectionType,
            String inspectionAgency, String progressStatus, String startDate, String endDate) {
        BooleanBuilder builder = new BooleanBuilder();
        // MegaNet SP excludes records with null/empty subBranchCode
        builder.and(riskHJJGHistory.subBranchCode.isNotNull());
        builder.and(riskHJJGHistory.subBranchCode.ne(""));

        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskHJJGHistory.employeeCode.eq(employeeCode));
        }
        if (inspectionType != null && !inspectionType.isEmpty()) {
            builder.and(riskHJJGHistory.Kind.eq(inspectionType));
        }
        if (inspectionAgency != null && !inspectionAgency.isEmpty()) {
            builder.and(riskHJJGHistory.colUnnamed3.eq(inspectionAgency));
        }
        if (progressStatus != null && !progressStatus.isEmpty()) {
            builder.and(riskHJJGHistory.progressStatus.eq(progressStatus));
        }
        if (startDate != null && !startDate.isEmpty()) {
            String from = startDate.length() == 6 ? startDate + "01" : startDate.replace("-", "");
            builder.and(riskHJJGHistory.historyRegistration.goe(from));
        }
        if (endDate != null && !endDate.isEmpty()) {
            String to = endDate.length() == 6 ? endDate + "31" : endDate.replace("-", "");
            builder.and(riskHJJGHistory.historyRegistration.loe(to));
        }

        return queryFactory.selectFrom(riskHJJGHistory)
                .where(builder)
                .fetch();
    }

    public List<RiskJSDGSGS> searchWholeLifeMulti(String baseMonth, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskJSDGSGS.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskJSDGSGS.relatedEmployeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(riskJSDGSGS)
                .where(builder)
                .fetch();
    }

    public List<RiskOChRateDetail> searchRetentionDetail(String baseMonth, String employeeCode,
            String insuranceCompanyCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskOChRateDetail.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskOChRateDetail.employeeCode.eq(employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            builder.and(riskOChRateDetail.insuranceCompanyCode.eq(insuranceCompanyCode));
        }

        return queryFactory.selectFrom(riskOChRateDetail)
                .where(builder)
                .fetch();
    }

    public List<RiskOChRate> searchOverdueRate(String baseMonth, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskOChRate.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskOChRate.employeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(riskOChRate)
                .where(builder)
                .fetch();
    }

    public List<RmsEmployeeGuarantee> searchGuaranteeHistory(String startDate, String endDate) {
        BooleanBuilder builder = new BooleanBuilder();

        if (startDate != null && !startDate.isEmpty()) {
            String from = startDate.replace("-", "");
            builder.and(rmsEmployeeGuarantee.startDate.goe(from));
        }
        if (endDate != null && !endDate.isEmpty()) {
            String to = endDate.replace("-", "");
            builder.and(rmsEmployeeGuarantee.startDate.loe(to));
        }

        return queryFactory.selectFrom(rmsEmployeeGuarantee)
                .where(builder)
                .fetch();
    }

    public List<RiskGSContract> searchInterestContract(String baseMonth, String employeeCode,
            String insuranceCompanyCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskGSContract.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskGSContract.employeeCode.eq(employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            builder.and(riskGSContract.insuranceCompanyCode.eq(insuranceCompanyCode));
        }

        return queryFactory.selectFrom(riskGSContract)
                .where(builder)
                .fetch();
    }

    public List<RiskOSOOJ> searchHrCautionPerson(String baseMonth, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskOSOOJ.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskOSOOJ.employeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(riskOSOOJ)
                .where(builder)
                .fetch();
    }

    public List<RiskMJJSGJSO> searchRecruiterCollectorDiff(String baseMonth, String employeeCode,
            String insuranceCompanyCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskMJJSGJSO.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskMJJSGJSO.relatedEmployeeCode.eq(employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            builder.and(riskMJJSGJSO.insuranceCompanyCode.eq(insuranceCompanyCode));
        }

        return queryFactory.selectFrom(riskMJJSGJSO)
                .where(builder)
                .fetch();
    }
}
