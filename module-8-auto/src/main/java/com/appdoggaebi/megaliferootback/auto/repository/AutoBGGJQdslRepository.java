package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.stream.Collectors;

import static com.appdoggaebi.megaliferootback.auto.domain.entity.QAutoBGGJ.autoBGGJ;

@Slf4j
@Repository
public class AutoBGGJQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public AutoBGGJQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ======================== Search ========================

    public List<AutoBGGJ> search(String vehicleNumber, String insuredName, String collectionEmployeeCode,
                                  String dateFrom, String dateTo, Collection<String> employeeCodes,
                                  String insuranceType) {
        // MSSQL IN절 2100 파라미터 제한 → 2000건씩 청크 분할
        if (employeeCodes != null && employeeCodes.size() > CHUNK_SIZE) {
            List<String> codeList = new ArrayList<>(employeeCodes);
            // composite key (vehicleNumber + DateValue + Number) 기준 중복 제거
            Map<String, AutoBGGJ> merged = new LinkedHashMap<>();
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                List<AutoBGGJ> partial = executeSearch(vehicleNumber, insuredName, collectionEmployeeCode,
                        dateFrom, dateTo, chunk, insuranceType);
                for (AutoBGGJ e : partial) {
                    String key = e.getVehicleNumber() + "|" + e.getDateValue() + "|" + e.getNumber();
                    merged.putIfAbsent(key, e);
                }
            }
            // DateValue desc 정렬 유지
            return merged.values().stream()
                    .sorted(Comparator.comparing(AutoBGGJ::getDateValue).reversed())
                    .collect(Collectors.toList());
        }
        return executeSearch(vehicleNumber, insuredName, collectionEmployeeCode,
                dateFrom, dateTo, employeeCodes, insuranceType);
    }

    private List<AutoBGGJ> executeSearch(String vehicleNumber, String insuredName, String collectionEmployeeCode,
                                          String dateFrom, String dateTo, Collection<String> employeeCodes,
                                          String insuranceType) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkVehicleNumber(vehicleNumber))
                .and(checkInsuredNameContains(insuredName))
                .and(checkCollectionEmployeeCode(collectionEmployeeCode))
                .and(checkDateValueGoe(dateFrom))
                .and(checkDateValueLoe(dateTo))
                .and(checkCollectionEmployeeCodeIn(employeeCodes))
                .and(checkInsuranceType(insuranceType));

        return queryFactory.selectFrom(autoBGGJ)
                .where(conditions)
                .orderBy(autoBGGJ.DateValue.desc())
                .fetch();
    }

    // ======================== CRUD ========================

    public List<AutoBGGJ> findAll() {
        return queryFactory.selectFrom(autoBGGJ).fetch();
    }

    public AutoBGGJ save(AutoBGGJ entity) {
        return em.merge(entity);
    }

    // ======================== BooleanExpression ========================

    private BooleanExpression checkVehicleNumber(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.vehicleNumber.eq(value) : null;
    }

    private BooleanExpression checkInsuredNameContains(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.insuredName.contains(value) : null;
    }

    private BooleanExpression checkCollectionEmployeeCode(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.collectionEmployeeCode.eq(value) : null;
    }

    private BooleanExpression checkDateValueGoe(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.DateValue.goe(value) : null;
    }

    private BooleanExpression checkDateValueLoe(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.DateValue.loe(value) : null;
    }

    private BooleanExpression checkCollectionEmployeeCodeIn(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? autoBGGJ.collectionEmployeeCode.in(codes) : null;
    }

    private BooleanExpression checkInsuranceType(String value) {
        return StringUtils.hasText(value) ? autoBGGJ.insurance.eq(value) : null;
    }
}
