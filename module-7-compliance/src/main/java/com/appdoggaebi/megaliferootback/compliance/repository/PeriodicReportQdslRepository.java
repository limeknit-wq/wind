package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.*;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGReport01DRJStatus2.riskJGReport01DRJStatus2;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGReport02CommissionStatus2.riskJGReport02CommissionStatus2;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGReport03SContractStatus2SB.riskJGReport03SContractStatus2SB;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGReport04SContractStatus2SB.riskJGReport04SContractStatus2SB;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGReport05SubBranchByPerformance2.riskJGReport05SubBranchByPerformance2;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGReport06JChR.riskJGReport06JChR;
import static com.appdoggaebi.megaliferootback.compliance.domain.entity.QRiskJGReport07GDR.riskJGReport07GDR;

@Repository
public class PeriodicReportQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PeriodicReportQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<?> searchReport(int reportNumber, String year, String quarter) {
        return switch (reportNumber) {
            case 1 -> searchReport01(year, quarter);
            case 2 -> searchReport02(year, quarter);
            case 3 -> searchReport03(year, quarter);
            case 4 -> searchReport04(year, quarter);
            case 5 -> searchReport05(year, quarter);
            case 6 -> searchReport06(year, quarter);
            case 7 -> searchReport07(year, quarter);
            default -> throw new IllegalArgumentException("Invalid report number: " + reportNumber);
        };
    }

    private List<RiskJGReport01DRJStatus2> searchReport01(String year, String quarter) {
        BooleanBuilder builder = new BooleanBuilder();
        if (year != null && !year.isEmpty()) builder.and(riskJGReport01DRJStatus2.standardYear.eq(year));
        if (quarter != null && !quarter.isEmpty()) builder.and(riskJGReport01DRJStatus2.standard.eq(quarter));
        return queryFactory.selectFrom(riskJGReport01DRJStatus2).where(builder).fetch();
    }

    private List<RiskJGReport02CommissionStatus2> searchReport02(String year, String quarter) {
        BooleanBuilder builder = new BooleanBuilder();
        if (year != null && !year.isEmpty()) builder.and(riskJGReport02CommissionStatus2.standardYear.eq(year));
        if (quarter != null && !quarter.isEmpty()) builder.and(riskJGReport02CommissionStatus2.standard.eq(quarter));
        return queryFactory.selectFrom(riskJGReport02CommissionStatus2).where(builder).fetch();
    }

    private List<RiskJGReport03SContractStatus2SB> searchReport03(String year, String quarter) {
        BooleanBuilder builder = new BooleanBuilder();
        if (year != null && !year.isEmpty()) builder.and(riskJGReport03SContractStatus2SB.standardYear.eq(year));
        if (quarter != null && !quarter.isEmpty()) builder.and(riskJGReport03SContractStatus2SB.standard.eq(quarter));
        return queryFactory.selectFrom(riskJGReport03SContractStatus2SB).where(builder).fetch();
    }

    private List<RiskJGReport04SContractStatus2SB> searchReport04(String year, String quarter) {
        BooleanBuilder builder = new BooleanBuilder();
        if (year != null && !year.isEmpty()) builder.and(riskJGReport04SContractStatus2SB.standardYear.eq(year));
        if (quarter != null && !quarter.isEmpty()) builder.and(riskJGReport04SContractStatus2SB.standard.eq(quarter));
        return queryFactory.selectFrom(riskJGReport04SContractStatus2SB).where(builder).fetch();
    }

    private List<RiskJGReport05SubBranchByPerformance2> searchReport05(String year, String quarter) {
        BooleanBuilder builder = new BooleanBuilder();
        if (year != null && !year.isEmpty()) builder.and(riskJGReport05SubBranchByPerformance2.standardYear.eq(year));
        if (quarter != null && !quarter.isEmpty()) builder.and(riskJGReport05SubBranchByPerformance2.standard.eq(quarter));
        return queryFactory.selectFrom(riskJGReport05SubBranchByPerformance2).where(builder).fetch();
    }

    private List<RiskJGReport06JChR> searchReport06(String year, String quarter) {
        BooleanBuilder builder = new BooleanBuilder();
        if (year != null && !year.isEmpty()) builder.and(riskJGReport06JChR.standardYear.eq(year));
        if (quarter != null && !quarter.isEmpty()) builder.and(riskJGReport06JChR.standard.eq(quarter));
        return queryFactory.selectFrom(riskJGReport06JChR).where(builder).fetch();
    }

    private List<RiskJGReport07GDR> searchReport07(String year, String quarter) {
        BooleanBuilder builder = new BooleanBuilder();
        if (year != null && !year.isEmpty()) builder.and(riskJGReport07GDR.standardYear.eq(year));
        if (quarter != null && !quarter.isEmpty()) builder.and(riskJGReport07GDR.standard.eq(quarter));
        return queryFactory.selectFrom(riskJGReport07GDR).where(builder).fetch();
    }
}
