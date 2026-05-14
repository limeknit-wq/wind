package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGContractMaster.riskJGContractMaster;

@Repository
public class RiskJGContractMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public RiskJGContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskJGContractMaster> search(String baseMonth, String employeeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (baseMonth != null && !baseMonth.isEmpty()) {
            builder.and(riskJGContractMaster.baseMonth.eq(baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(riskJGContractMaster.recruitEmployeeCode.eq(employeeCode));
        }

        return queryFactory.selectFrom(riskJGContractMaster)
                .where(builder)
                .fetch();
    }
}
