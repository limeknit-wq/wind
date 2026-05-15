package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanySubBranchCodeApplicationDetail;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QStoreInsuranceCompanySubBranchCodeApplicationDetail.storeInsuranceCompanySubBranchCodeApplicationDetail;

@Slf4j
@Repository
public class StoreInsuranceCompanySubBranchCodeApplicationDetailQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public StoreInsuranceCompanySubBranchCodeApplicationDetailQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public List<StoreInsuranceCompanySubBranchCodeApplicationDetail> searchAll(
            String startDate,
            String endDate,
            String applicationCategory,
            String insuranceCompanyCode,
            Set<Integer> masterSerialNumbers) {

        if (masterSerialNumbers != null && masterSerialNumbers.isEmpty()) {
            return Collections.emptyList();
        }

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkApplicationCategory(applicationCategory))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkMasterSerialNumbers(masterSerialNumbers));

        return queryFactory.selectFrom(storeInsuranceCompanySubBranchCodeApplicationDetail)
                .where(conditions)
                .fetch();
    }

    public Page<StoreInsuranceCompanySubBranchCodeApplicationDetail> searchAllPage(
            String startDate,
            String endDate,
            String applicationCategory,
            String insuranceCompanyCode,
            Set<Integer> masterSerialNumbers,
            Pageable pageable) {

        if (masterSerialNumbers != null && masterSerialNumbers.isEmpty()) {
            return new PageImpl<>(Collections.emptyList(), pageable, 0);
        }

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkApplicationCategory(applicationCategory))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkMasterSerialNumbers(masterSerialNumbers));

        List<StoreInsuranceCompanySubBranchCodeApplicationDetail> content =
                queryFactory.selectFrom(storeInsuranceCompanySubBranchCodeApplicationDetail)
                        .where(conditions)
                        .offset(pageable.getOffset())
                        .limit(pageable.getPageSize())
                        .fetch();

        long total = queryFactory.select(storeInsuranceCompanySubBranchCodeApplicationDetail.count())
                .from(storeInsuranceCompanySubBranchCodeApplicationDetail)
                .where(conditions)
                .fetchOne();

        return new PageImpl<>(content, pageable, total);
    }

    private BooleanExpression checkStartDate(String value) {
        return StringUtils.hasText(value)
                ? storeInsuranceCompanySubBranchCodeApplicationDetail.requestDate.goe(value) : null;
    }

    private BooleanExpression checkEndDate(String value) {
        return StringUtils.hasText(value)
                ? storeInsuranceCompanySubBranchCodeApplicationDetail.requestDate.loe(value) : null;
    }

    private BooleanExpression checkApplicationCategory(String value) {
        return StringUtils.hasText(value)
                ? storeInsuranceCompanySubBranchCodeApplicationDetail.applicationCategory.eq(value) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value)
                ? storeInsuranceCompanySubBranchCodeApplicationDetail.insuranceCompanyCode.eq(value) : null;
    }

    private BooleanExpression checkMasterSerialNumbers(Set<Integer> values) {
        return (values != null && !values.isEmpty())
                ? storeInsuranceCompanySubBranchCodeApplicationDetail.applicationSerialNumber.in(values) : null;
    }
}
