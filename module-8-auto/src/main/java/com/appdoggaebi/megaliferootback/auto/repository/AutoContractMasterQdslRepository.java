package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoContractMaster.autoContractMaster;

@Slf4j
@Repository
public class AutoContractMasterQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public AutoContractMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ======================== Search ========================

    /**
     * 자동차 계약 통합 검색 — 모든 필터 조건을 BooleanExpression으로 조합
     */
    public List<AutoContractMaster> search(
            String dateType, String dateFrom, String dateTo,
            String insuranceCompanyCode, String contractStatus,
            String contractorName, String insuredName,
            String vehicleNumber, String vehicleCategory,
            String insuranceType, Long contractNumber,
            Collection<String> employeeCodes, String employeeType) {

        BooleanBuilder base = new BooleanBuilder()
                .and(checkContractNumber(contractNumber))
                .and(buildDateCondition(dateType, dateFrom, dateTo))
                .and(checkInsuranceCompanyCode(insuranceCompanyCode))
                .and(checkContractStatus(contractStatus))
                .and(checkContractorName(contractorName))
                .and(checkInsuredName(insuredName))
                .and(checkVehicleNumber(vehicleNumber))
                .and(checkVehicleCategory(vehicleCategory))
                .and(checkInsuranceType(insuranceType));

        if (employeeCodes != null && !employeeCodes.isEmpty()) {
            List<String> codeList = new ArrayList<>(employeeCodes);
            boolean collectionOnly = "collection".equals(employeeType);
            boolean designOnly = "design".equals(employeeType);
            LinkedHashMap<Long, AutoContractMaster> merged = new LinkedHashMap<>();
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                if (!designOnly) {
                    queryFactory.selectFrom(autoContractMaster)
                            .where(base, autoContractMaster.collectionEmployeeCode.in(chunk))
                            .fetch()
                            .forEach(c -> merged.putIfAbsent(c.getContractNumber(), c));
                }
                if (!collectionOnly) {
                    queryFactory.selectFrom(autoContractMaster)
                            .where(base, autoContractMaster.designEmployeeCode.in(chunk))
                            .fetch()
                            .forEach(c -> merged.putIfAbsent(c.getContractNumber(), c));
                }
            }
            // 정렬
            List<AutoContractMaster> result = new ArrayList<>(merged.values());
            result.sort((a, b) -> {
                int d = (b.getContractDate() != null ? b.getContractDate() : "").compareTo(
                        a.getContractDate() != null ? a.getContractDate() : "");
                return d != 0 ? d : Long.compare(
                        b.getContractNumber() != null ? b.getContractNumber() : 0,
                        a.getContractNumber() != null ? a.getContractNumber() : 0);
            });
            return result;
        }

        return queryFactory.selectFrom(autoContractMaster)
                .where(base)
                .orderBy(autoContractMaster.contractDate.desc(), autoContractMaster.contractNumber.desc())
                .fetch();
    }

    /**
     * 계약번호 목록으로 계약마스터 조회 (CHUNK 분할)
     */
    public Map<Long, AutoContractMaster> findByContractNumbers(Collection<Long> contractNumbers) {
        if (contractNumbers == null || contractNumbers.isEmpty()) return Map.of();
        Map<Long, AutoContractMaster> result = new LinkedHashMap<>();
        List<Long> numList = new ArrayList<>(contractNumbers);
        for (int i = 0; i < numList.size(); i += CHUNK_SIZE) {
            List<Long> chunk = numList.subList(i, Math.min(i + CHUNK_SIZE, numList.size()));
            queryFactory.selectFrom(autoContractMaster)
                    .where(autoContractMaster.contractNumber.in(chunk))
                    .fetch()
                    .forEach(c -> result.put(c.getContractNumber(), c));
        }
        return result;
    }

    public List<AutoContractMaster> searchByInsuranceEndDate(String from, String to) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkInsuranceEndDateGoe(from))
                .and(checkInsuranceEndDateLoe(to));

        return queryFactory.selectFrom(autoContractMaster)
                .where(conditions)
                .fetch();
    }

    // ======================== CRUD ========================

    public Optional<AutoContractMaster> findById(Long contractNumber) {
        if (contractNumber == null) return Optional.empty();
        return Optional.ofNullable(em.find(AutoContractMaster.class, contractNumber));
    }

    public AutoContractMaster save(AutoContractMaster entity) {
        return em.merge(entity);
    }

    // ======================== BooleanExpression ========================

    private BooleanExpression checkContractNumber(Long value) {
        return value != null ? autoContractMaster.contractNumber.eq(value) : null;
    }

    private BooleanExpression checkContractDateGoe(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.contractDate.goe(value) : null;
    }

    private BooleanExpression checkContractDateLoe(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.contractDate.loe(value) : null;
    }

    private BooleanExpression checkInsuranceCompanyCode(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.insuranceCompanyCode.eq(value) : null;
    }

    private BooleanExpression checkContractStatus(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.contractStatus.eq(value) : null;
    }

    private BooleanExpression checkContractorName(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.contractorName.contains(value) : null;
    }

    private BooleanExpression checkInsuredName(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.insuredName.contains(value) : null;
    }

    private BooleanExpression checkVehicleNumber(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.vehicleNumber.contains(value) : null;
    }

    private BooleanExpression checkVehicleCategory(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.vehicleCategory.eq(value) : null;
    }

    private BooleanExpression checkInsuranceType(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.insuranceType.eq(value) : null;
    }

    private BooleanExpression checkCollectionEmployeeCodeIn(List<String> codes) {
        return (codes != null && !codes.isEmpty()) ? autoContractMaster.collectionEmployeeCode.in(codes) : null;
    }

    private BooleanExpression checkInsuranceStartDateGoe(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.insuranceStartDate.goe(value) : null;
    }

    private BooleanExpression checkInsuranceStartDateLoe(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.insuranceStartDate.loe(value) : null;
    }

    private BooleanExpression checkInsuranceEndDateGoe(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.insuranceEndDate.goe(value) : null;
    }

    private BooleanExpression checkInsuranceEndDateLoe(String value) {
        return StringUtils.hasText(value) ? autoContractMaster.insuranceEndDate.loe(value) : null;
    }

    /**
     * dateType에 따라 계약일자/보험시작일자/보험종료일자 범위 조건 생성
     */
    private BooleanExpression buildDateCondition(String dateType, String dateFrom, String dateTo) {
        BooleanExpression goe;
        BooleanExpression loe;
        if ("insuranceStartDate".equals(dateType)) {
            goe = checkInsuranceStartDateGoe(dateFrom);
            loe = checkInsuranceStartDateLoe(dateTo);
        } else if ("insuranceEndDate".equals(dateType)) {
            goe = checkInsuranceEndDateGoe(dateFrom);
            loe = checkInsuranceEndDateLoe(dateTo);
        } else {
            // default: contractDate
            goe = checkContractDateGoe(dateFrom);
            loe = checkContractDateLoe(dateTo);
        }
        if (goe != null && loe != null) return goe.and(loe);
        return goe != null ? goe : loe;
    }
}
