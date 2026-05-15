package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Master;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Detail;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskEducationCourseCompletionStatus2Master.riskEducationCourseCompletionStatus2Master;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskEducationCourseCompletionStatus2Detail.riskEducationCourseCompletionStatus2Detail;

@Repository
public class EducationQdslRepository {

    private final JPAQueryFactory queryFactory;

    public EducationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /** 교육시작일(education2) BETWEEN + 교육과정명 LIKE + 마스터일련번호 필터 */
    public List<RiskEducationCourseCompletionStatus2Master> searchMasters(
            String startDate, String endDate, String educationCourseName, Integer masterSerialNumber) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkCourseName(educationCourseName))
                .and(checkMasterSerialNumber(masterSerialNumber));
        return queryFactory.selectFrom(riskEducationCourseCompletionStatus2Master)
                .where(conditions)
                .fetch();
    }

    /** 마스터일련번호 IN (?) — detail 테이블 조회 + 점포코드 IN 조직필터 */
    public List<RiskEducationCourseCompletionStatus2Detail> searchDetails(
            Collection<Integer> masterSerialNumbers, Collection<String> storeCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkMasterSerialNumbers(masterSerialNumbers))
                .and(checkStoreCodes(storeCodes));
        return queryFactory.selectFrom(riskEducationCourseCompletionStatus2Detail)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty())
                ? riskEducationCourseCompletionStatus2Master.education2.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty())
                ? riskEducationCourseCompletionStatus2Master.education2.loe(endDate) : null;
    }

    private BooleanExpression checkCourseName(String educationCourseName) {
        return (educationCourseName != null && !educationCourseName.isEmpty())
                ? riskEducationCourseCompletionStatus2Master.educationCourseName.contains(educationCourseName) : null;
    }

    private BooleanExpression checkMasterSerialNumber(Integer masterSerialNumber) {
        return masterSerialNumber != null
                ? riskEducationCourseCompletionStatus2Master.masterSerialNumber.eq(masterSerialNumber) : null;
    }

    private BooleanExpression checkStoreCodes(Collection<String> storeCodes) {
        return (storeCodes != null && !storeCodes.isEmpty())
                ? riskEducationCourseCompletionStatus2Detail.storeCode.in(storeCodes) : null;
    }

    private BooleanExpression checkMasterSerialNumbers(Collection<Integer> masterSerialNumbers) {
        return (masterSerialNumbers != null && !masterSerialNumbers.isEmpty())
                ? riskEducationCourseCompletionStatus2Detail.masterSerialNumber.in(masterSerialNumbers) : null;
    }
}
