package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyVOCComplaint;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskInsuranceCompanyVOCComplaint.riskInsuranceCompanyVOCComplaint;

@Repository
public class RiskInsuranceCompanyVOCComplaintQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskInsuranceCompanyVOCComplaintQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskInsuranceCompanyVOCComplaint> search(String employeeCode,
            String insuranceCompanyCode, String complaintCategory,
            String processingCategory, String startDate, String endDate, String keyword,
            Collection<String> orgEmployeeCodes, Boolean unmatchedOnly) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkComplaintCategory(complaintCategory))
                .and(checkProcessingCategory(processingCategory))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkKeyword(keyword))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes))
                .and(checkUnmatchedOnly(unmatchedOnly));
        return queryFactory.selectFrom(riskInsuranceCompanyVOCComplaint)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkUnmatchedOnly(Boolean unmatchedOnly) {
        return (unmatchedOnly != null && unmatchedOnly)
                ? riskInsuranceCompanyVOCComplaint.Yn.eq("N") : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty())
                ? riskInsuranceCompanyVOCComplaint.relatedEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String insuranceCompanyCode) {
        return (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty())
                ? riskInsuranceCompanyVOCComplaint.insuranceCompanyCode.eq(insuranceCompanyCode) : null;
    }

    private BooleanExpression checkComplaintCategory(String complaintCategory) {
        return (complaintCategory != null && !complaintCategory.isEmpty())
                ? riskInsuranceCompanyVOCComplaint.complaintCategory.eq(complaintCategory) : null;
    }

    private BooleanExpression checkProcessingCategory(String processingCategory) {
        return (processingCategory != null && !processingCategory.isEmpty())
                ? riskInsuranceCompanyVOCComplaint.processingResult.eq(processingCategory) : null;
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty())
                ? riskInsuranceCompanyVOCComplaint.colUnnamed.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty())
                ? riskInsuranceCompanyVOCComplaint.colUnnamed.loe(endDate) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty())
                ? riskInsuranceCompanyVOCComplaint.relatedEmployeeCode.in(codes) : null;
    }

    private BooleanExpression checkKeyword(String keyword) {
        if (keyword == null || keyword.isEmpty()) return null;
        return riskInsuranceCompanyVOCComplaint.complaint.containsIgnoreCase(keyword)
                .or(riskInsuranceCompanyVOCComplaint.relatedEmployeeCode.containsIgnoreCase(keyword))
                .or(riskInsuranceCompanyVOCComplaint.Content.containsIgnoreCase(keyword));
    }
}
