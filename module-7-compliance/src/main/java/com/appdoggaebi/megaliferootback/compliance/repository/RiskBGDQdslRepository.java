package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskBGD;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskBGD.riskBGD;

@Repository
public class RiskBGDQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskBGDQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskBGD> search(String baseMonth, String progressStatus, String employeeCode,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkBaseMonth(baseMonth))
                .and(checkProgressStatus(progressStatus))
                .and(checkEmployeeCode(employeeCode))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskBGD)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskBGD.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkProgressStatus(String progressStatus) {
        return (progressStatus != null && !progressStatus.isEmpty()) ? riskBGD.progressStatus.eq(progressStatus) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskBGD.relatedEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? riskBGD.relatedEmployeeCode.in(codes) : null;
    }
}
