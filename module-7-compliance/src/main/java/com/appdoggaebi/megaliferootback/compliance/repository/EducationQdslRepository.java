package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Master;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Detail;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskEducationCourseCompletionStatus2Master.riskEducationCourseCompletionStatus2Master;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskEducationCourseCompletionStatus2Detail.riskEducationCourseCompletionStatus2Detail;

@Repository
public class EducationQdslRepository {

    private final JPAQueryFactory queryFactory;

    public EducationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<RiskEducationCourseCompletionStatus2Master> findAllMasters() {
        return queryFactory.selectFrom(riskEducationCourseCompletionStatus2Master).fetch();
    }

    public List<RiskEducationCourseCompletionStatus2Master> findMasterBySerialNumber(Integer masterSerialNumber) {
        return queryFactory.selectFrom(riskEducationCourseCompletionStatus2Master)
                .where(riskEducationCourseCompletionStatus2Master.masterSerialNumber.eq(masterSerialNumber))
                .fetch();
    }

    public List<RiskEducationCourseCompletionStatus2Detail> findDetailByMasterSerialNumberIn(List<Integer> masterSerialNumbers) {
        return queryFactory.selectFrom(riskEducationCourseCompletionStatus2Detail)
                .where(riskEducationCourseCompletionStatus2Detail.masterSerialNumber.in(masterSerialNumbers))
                .fetch();
    }
}
