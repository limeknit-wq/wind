package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeAgentCodeBusinessD;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeAgentCodeBusinessD.employeeAgentCodeBusinessD;

@Slf4j
@Repository
public class EmployeeAgentCodeBusinessDQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeAgentCodeBusinessDQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeAgentCodeBusinessD> searchAll(
            Collection<String> empCodes,
            String agentCode,
            String employeeCode,
            String insuranceCompanyCode,
            String codeType) {

        if (empCodes != null && empCodes.isEmpty()) return Collections.emptyList();

        BooleanBuilder baseConditions = new BooleanBuilder()
                .and(checkAgentCode(agentCode))
                .and(checkEmployeeCode(employeeCode))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkCodeType(codeType));

        if (empCodes == null) {
            return queryFactory.selectFrom(employeeAgentCodeBusinessD)
                    .where(baseConditions)
                    .fetch();
        }

        List<String> codeList = new ArrayList<>(empCodes);
        List<EmployeeAgentCodeBusinessD> result = new ArrayList<>();

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder conditions = new BooleanBuilder(baseConditions)
                    .and(employeeAgentCodeBusinessD.employeeCode.in(chunk));
            result.addAll(
                queryFactory.selectFrom(employeeAgentCodeBusinessD)
                    .where(conditions)
                    .fetch()
            );
        }
        return result;
    }

    private BooleanExpression checkAgentCode(String value) {
        return StringUtils.hasText(value) ? employeeAgentCodeBusinessD.agentCode.contains(value) : null;
    }

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeAgentCodeBusinessD.employeeCode.eq(value) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value) ? employeeAgentCodeBusinessD.insuranceCompanyCode.eq(value) : null;
    }

    private BooleanExpression checkCodeType(String value) {
        if (!StringUtils.hasText(value)) return null;
        if ("신코드".equals(value)) {
            return employeeAgentCodeBusinessD.dismissalDate.isNull()
                    .or(employeeAgentCodeBusinessD.dismissalDate.eq(""));
        } else if ("구코드".equals(value)) {
            return employeeAgentCodeBusinessD.dismissalDate.isNotNull()
                    .and(employeeAgentCodeBusinessD.dismissalDate.ne(""));
        }
        return null;
    }
}
