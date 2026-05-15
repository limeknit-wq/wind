package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployeeUserInfo.employeeUserInfo;

@Slf4j
@Repository
public class EmployeeUserInfoQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeUserInfoQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<EmployeeUserInfo> searchAll(
            String employeeCode,
            String insuranceCompanyCode,
            String agentCode,
            String settlementStoreCode,
            List<String> empCodes) {

        if (empCodes != null && empCodes.isEmpty()) return Collections.emptyList();

        BooleanBuilder baseConditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkAgentCode(agentCode))
                .and(checkSettlementStoreCode(settlementStoreCode));

        if (empCodes == null) {
            return queryFactory.selectFrom(employeeUserInfo)
                    .where(baseConditions)
                    .fetch();
        }

        List<EmployeeUserInfo> result = new ArrayList<>();
        for (int i = 0; i < empCodes.size(); i += CHUNK_SIZE) {
            List<String> chunk = empCodes.subList(i, Math.min(i + CHUNK_SIZE, empCodes.size()));
            BooleanBuilder conditions = new BooleanBuilder(baseConditions)
                    .and(employeeUserInfo.employeeCode.in(chunk));
            result.addAll(
                queryFactory.selectFrom(employeeUserInfo)
                    .where(conditions)
                    .fetch()
            );
        }
        return result;
    }

    private BooleanExpression checkEmployeeCode(String value) {
        return StringUtils.hasText(value) ? employeeUserInfo.employeeCode.eq(value) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value) ? employeeUserInfo.insuranceCompanyCode.eq(value) : null;
    }

    private BooleanExpression checkAgentCode(String value) {
        return StringUtils.hasText(value) ? employeeUserInfo.agentCode.eq(value) : null;
    }

    private BooleanExpression checkSettlementStoreCode(String value) {
        return StringUtils.hasText(value) ? employeeUserInfo.settlementStoreCode.eq(value) : null;
    }
}
