package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGContractMaster.riskJGContractMaster;

@Repository
public class RiskJGContractMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskJGContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskJGContractMaster> search(String baseMonth, String employeeCode,
            Collection<String> orgEmployeeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkBaseMonth(baseMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes));
        return queryFactory.selectFrom(riskJGContractMaster)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkBaseMonth(String baseMonth) {
        return (baseMonth != null && !baseMonth.isEmpty()) ? riskJGContractMaster.baseMonth.eq(baseMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? riskJGContractMaster.recruitEmployeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? riskJGContractMaster.recruitEmployeeCode.in(codes) : null;
    }
}
