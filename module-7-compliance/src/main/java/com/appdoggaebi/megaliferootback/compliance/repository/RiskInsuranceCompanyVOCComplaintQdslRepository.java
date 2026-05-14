package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskInsuranceCompanyVOCComplaint;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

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
            String processingCategory, String startDate, String endDate, String keyword) {
        BooleanBuilder builder = new BooleanBuilder();

        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskInsuranceCompanyVOCComplaint.relatedEmployeeCode.eq(employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            builder.and(riskInsuranceCompanyVOCComplaint.insuranceCompanyCode.eq(insuranceCompanyCode));
        }
        if (complaintCategory != null && !complaintCategory.isEmpty()) {
            builder.and(riskInsuranceCompanyVOCComplaint.complaintCategory.eq(complaintCategory));
        }
        if (processingCategory != null && !processingCategory.isEmpty()) {
            builder.and(riskInsuranceCompanyVOCComplaint.processingResult.eq(processingCategory));
        }
        if (startDate != null && !startDate.isEmpty()) {
            builder.and(riskInsuranceCompanyVOCComplaint.colUnnamed.goe(startDate));
        }
        if (endDate != null && !endDate.isEmpty()) {
            builder.and(riskInsuranceCompanyVOCComplaint.colUnnamed.loe(endDate));
        }
        if (keyword != null && !keyword.isEmpty()) {
            builder.and(
                riskInsuranceCompanyVOCComplaint.complaint.containsIgnoreCase(keyword)
                .or(riskInsuranceCompanyVOCComplaint.relatedEmployeeCode.containsIgnoreCase(keyword))
                .or(riskInsuranceCompanyVOCComplaint.Content.containsIgnoreCase(keyword))
            );
        }

        return queryFactory.selectFrom(riskInsuranceCompanyVOCComplaint)
                .where(builder)
                .fetch();
    }
}
