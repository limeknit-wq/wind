package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskComplaintManagement;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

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

    public List<RiskComplaintManagement> findAll() {
        return queryFactory.selectFrom(riskComplaintManagement).fetch();
    }

    public Optional<RiskComplaintManagement> findById(Integer id) {
        return Optional.ofNullable(em.find(RiskComplaintManagement.class, id));
    }

    @Transactional
    public RiskComplaintManagement save(RiskComplaintManagement entity) {
        return em.merge(entity);
    }

    public List<RiskComplaintManagement> search(String status, String complaintCategory,
            String employeeCode, String startDate, String endDate, String keyword) {
        BooleanBuilder builder = new BooleanBuilder();

        if (status != null && !status.isEmpty()) {
            builder.and(riskComplaintManagement.progressStatus.eq(status));
        } else {
            builder.and(riskComplaintManagement.progressStatus.ne("S04"));
        }
        if (complaintCategory != null && !complaintCategory.isEmpty()) {
            builder.and(riskComplaintManagement.complaintCategory.eq(complaintCategory));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(
                riskComplaintManagement.relatedEmployeeCode.eq(employeeCode)
                .or(riskComplaintManagement.employeeCode.eq(employeeCode))
            );
        }
        if (startDate != null && !startDate.isEmpty()) {
            builder.and(riskComplaintManagement.receptionDate.goe(startDate));
        }
        if (endDate != null && !endDate.isEmpty()) {
            builder.and(riskComplaintManagement.receptionDate.loe(endDate));
        }
        if (keyword != null && !keyword.isEmpty()) {
            builder.and(
                riskComplaintManagement.complaint.containsIgnoreCase(keyword)
                .or(riskComplaintManagement.content.containsIgnoreCase(keyword))
                .or(riskComplaintManagement.receptionName.containsIgnoreCase(keyword))
                .or(riskComplaintManagement.relatedEmployeeCode.containsIgnoreCase(keyword))
            );
        }

        return queryFactory.selectFrom(riskComplaintManagement)
                .where(builder)
                .fetch();
    }
}
