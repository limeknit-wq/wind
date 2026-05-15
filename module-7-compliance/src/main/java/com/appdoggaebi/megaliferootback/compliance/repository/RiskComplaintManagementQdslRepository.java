package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskComplaintManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskComplaintManagement.riskComplaintManagement;

@Repository
public class RiskComplaintManagementQdslRepository {

    private final EntityManager em;
    private final JPAQueryFactory queryFactory;

    public RiskComplaintManagementQdslRepository(EntityManager em) {
        this.em = em;
        this.queryFactory = new JPAQueryFactory(em);
    }

    public Optional<RiskComplaintManagement> findById(Integer id) {
        return Optional.ofNullable(em.find(RiskComplaintManagement.class, id));
    }

    @Transactional
    public RiskComplaintManagement save(RiskComplaintManagement entity) {
        return em.merge(entity);
    }

    public List<RiskComplaintManagement> search(String status, String complaintCategory,
            String employeeCode, String startDate, String endDate, String keyword,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkStatus(status))
                .and(checkComplaintCategory(complaintCategory))
                .and(checkEmployeeCode(employeeCode))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkKeyword(keyword))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskComplaintManagement)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkStatus(String status) {
        if (status != null && !status.isEmpty()) {
            return riskComplaintManagement.progressStatus.eq(status);
        }
        // Default: exclude S04
        return riskComplaintManagement.progressStatus.ne("S04");
    }

    private BooleanExpression checkComplaintCategory(String complaintCategory) {
        return (complaintCategory != null && !complaintCategory.isEmpty())
                ? riskComplaintManagement.complaintCategory.eq(complaintCategory) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        if (employeeCode == null || employeeCode.isEmpty()) return null;
        return riskComplaintManagement.relatedEmployeeCode.eq(employeeCode)
                .or(riskComplaintManagement.employeeCode.eq(employeeCode));
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty())
                ? riskComplaintManagement.receptionDate.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty())
                ? riskComplaintManagement.receptionDate.loe(endDate) : null;
    }

    /** 조직필터: relatedEmployeeCode OR employeeCode IN orgEmployeeCodes */
    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        if (codes == null || codes.isEmpty()) return null;
        return riskComplaintManagement.relatedEmployeeCode.in(codes)
                .or(riskComplaintManagement.employeeCode.in(codes));
    }

    private BooleanExpression checkKeyword(String keyword) {
        if (keyword == null || keyword.isEmpty()) return null;
        return riskComplaintManagement.complaint.containsIgnoreCase(keyword)
                .or(riskComplaintManagement.content.containsIgnoreCase(keyword))
                .or(riskComplaintManagement.receptionName.containsIgnoreCase(keyword))
                .or(riskComplaintManagement.relatedEmployeeCode.containsIgnoreCase(keyword));
    }
}
