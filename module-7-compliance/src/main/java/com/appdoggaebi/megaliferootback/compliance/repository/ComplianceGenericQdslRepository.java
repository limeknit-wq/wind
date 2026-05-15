package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.*;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    // --- Field Inspection (현장점검이력) ---

    public List<RiskHJJGHistory> searchFieldInspection(String employeeCode, String inspectionType,
            String inspectionAgency, String progressStatus, String startDate, String endDate) {
        BooleanBuilder conditions = new BooleanBuilder()
                // MegaNet SP excludes records with null/empty subBranchCode
                .and(riskHJJGHistory.subBranchCode.isNotNull())
                .and(riskHJJGHistory.subBranchCode.ne(""))
                .and(checkFieldInspectionEmployeeCode(employeeCode))
                .and(checkInspectionType(inspectionType))
                .and(checkInspectionAgency(inspectionAgency))
                .and(checkFieldInspectionProgressStatus(progressStatus))
                .and(checkFieldInspectionStartDate(startDate))
                .and(checkFieldInspectionEndDate(endDate));
        return queryFactory.selectFrom(riskHJJGHistory)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkFieldInspectionEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskHJJGHistory.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkInspectionType(String inspectionType) {
        return (inspectionType != null && !inspectionType.isEmpty()) ? riskHJJGHistory.Kind.eq(inspectionType) : null;
    }

    private BooleanExpression checkInspectionAgency(String inspectionAgency) {
        return (inspectionAgency != null && !inspectionAgency.isEmpty()) ? riskHJJGHistory.colUnnamed3.eq(inspectionAgency) : null;
    }

    private BooleanExpression checkFieldInspectionProgressStatus(String progressStatus) {
        return (progressStatus != null && !progressStatus.isEmpty()) ? riskHJJGHistory.progressStatus.eq(progressStatus) : null;
    }

    private BooleanExpression checkFieldInspectionStartDate(String startDate) {
        if (startDate == null || startDate.isEmpty()) return null;
        String from = startDate.length() == 6 ? startDate + "01" : startDate.replace("-", "");
        return riskHJJGHistory.historyRegistration.goe(from);
    }

    private BooleanExpression checkFieldInspectionEndDate(String endDate) {
        if (endDate == null || endDate.isEmpty()) return null;
        String to = endDate.length() == 6 ? endDate + "31" : endDate.replace("-", "");
        return riskHJJGHistory.historyRegistration.loe(to);
    }

    // --- Whole Life Multi (종신다건설계사) ---

    public List<RiskJSDGSGS> searchWholeLifeMulti(String baseMonth, String employeeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkWholeLifeBaseMonth(baseMonth))
                .and(checkWholeLifeEmployeeCode(employeeCode));
        return queryFactory.selectFrom(riskJSDGSGS)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkWholeLifeBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskJSDGSGS.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkWholeLifeEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskJSDGSGS.relatedEmployeeCode.eq(employeeCode) : null;
    }

    // --- Retention Detail (유지율상세) ---

    public List<RiskOChRateDetail> searchRetentionDetail(String baseMonth, String employeeCode,
            String insuranceCompanyCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkRetentionDetailBaseMonth(baseMonth))
                .and(checkRetentionDetailEmployeeCode(employeeCode))
                .and(checkRetentionDetailInsuranceCompanyCode(insuranceCompanyCode));
        return queryFactory.selectFrom(riskOChRateDetail)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkRetentionDetailBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskOChRateDetail.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkRetentionDetailEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskOChRateDetail.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkRetentionDetailInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) ? riskOChRateDetail.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    // --- Overdue Rate (연체율) ---

    public List<RiskOChRate> searchOverdueRate(String baseMonth, String employeeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkOverdueRateBaseMonth(baseMonth))
                .and(checkOverdueRateEmployeeCode(employeeCode));
        return queryFactory.selectFrom(riskOChRate)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkOverdueRateBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskOChRate.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkOverdueRateEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskOChRate.employeeCode.eq(employeeCode) : null;
    }

    // --- Guarantee History (재정보증이력) ---

    public List<RmsEmployeeGuarantee> searchGuaranteeHistory(String startDate, String endDate) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkGuaranteeStartDate(startDate))
                .and(checkGuaranteeEndDate(endDate));
        return queryFactory.selectFrom(rmsEmployeeGuarantee)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkGuaranteeStartDate(String startDate) {
        if (startDate == null || startDate.isEmpty()) return null;
        return rmsEmployeeGuarantee.startDate.goe(startDate.replace("-", ""));
    }

    private BooleanExpression checkGuaranteeEndDate(String endDate) {
        if (endDate == null || endDate.isEmpty()) return null;
        return rmsEmployeeGuarantee.startDate.loe(endDate.replace("-", ""));
    }

    // --- Interest Contract (관심계약) ---

    public List<RiskGSContract> searchInterestContract(String baseMonth, String employeeCode,
            String insuranceCompanyCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInterestContractBaseMonth(baseMonth))
                .and(checkInterestContractEmployeeCode(employeeCode))
                .and(checkInterestContractInsuranceCompanyCode(insuranceCompanyCode));
        return queryFactory.selectFrom(riskGSContract)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkInterestContractBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskGSContract.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkInterestContractEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskGSContract.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkInterestContractInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) ? riskGSContract.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    // --- HR Caution Person (인사주의자) ---

    public List<RiskOSOOJ> searchHrCautionPerson(String baseMonth, String employeeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkHrCautionBaseMonth(baseMonth))
                .and(checkHrCautionEmployeeCode(employeeCode));
        return queryFactory.selectFrom(riskOSOOJ)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkHrCautionBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskOSOOJ.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkHrCautionEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskOSOOJ.employeeCode.eq(employeeCode) : null;
    }

    // --- Recruiter Collector Diff (모집수금불일치) ---

    public List<RiskMJJSGJSO> searchRecruiterCollectorDiff(String baseMonth, String employeeCode,
            String insuranceCompanyCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkRecruiterCollectorBaseMonth(baseMonth))
                .and(checkRecruiterCollectorEmployeeCode(employeeCode))
                .and(checkRecruiterCollectorInsuranceCompanyCode(insuranceCompanyCode));
        return queryFactory.selectFrom(riskMJJSGJSO)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkRecruiterCollectorBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskMJJSGJSO.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkRecruiterCollectorEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskMJJSGJSO.relatedEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkRecruiterCollectorInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) ? riskMJJSGJSO.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }
}
