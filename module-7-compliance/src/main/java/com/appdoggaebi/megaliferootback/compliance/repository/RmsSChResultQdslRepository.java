package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RmsSChResult;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRmsSChResult.rmsSChResult;

@Repository
public class RmsSChResultQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RmsSChResultQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RmsSChResult> search(String applyMonth, String employeeCode, String evaluationGrade,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkApplyMonth(applyMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkEvaluationGrade(evaluationGrade))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(rmsSChResult)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkApplyMonth(String applyMonth) {
        return (applyMonth != null && !applyMonth.isEmpty()) ? rmsSChResult.applyMonth.eq(applyMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? rmsSChResult.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkEvaluationGrade(String evaluationGrade) {
        return (evaluationGrade != null && !evaluationGrade.isEmpty()) ? rmsSChResult.evaluationGrade.eq(evaluationGrade) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? rmsSChResult.employeeCode.in(codes) : null;
    }
}
