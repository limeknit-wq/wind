package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.CaseBuilder;
import com.querydsl.core.types.dsl.NumberExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import com.querydsl.core.types.dsl.StringPath;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;
import java.util.Optional;
import java.util.stream.Collectors;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;

import static com.appdoggaebi.megaliferootback.contract.domain.entity.QContractMasterGa.contractMasterGa;

/**
 * 계약마스터_GA QueryDSL Repository
 * — 기존 Specification + 청크 로직을 QueryDSL로 이식
 * — MSSQL 2100 파라미터 제한 대응: 500건씩 청크 분할
 */
@Slf4j
@Repository
public class ContractMasterGaQueryRepository {

    private static final int CHUNK_SIZE = 500;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public ContractMasterGaQueryRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 전체 조회 (기존 searchContractsGaAll과 동일한 청크 로직을 QueryDSL로 이식)
     */
    public List<ContractMasterGa> searchAll(
            String partnerCompany, String policyNumber,
            String contractDateFrom, String contractDateTo,
            String contractStatus, String contractor, String insured,
            String recruitEmployeeCode, String collectionEmployeeCode,
            String contractType, String insuranceTypeCode, String productCategory,
            String paymentMethod, String managementMode,
            Set<String> orgEmployeeCodes, boolean simpleRegistrationOnly) {

        long t0 = System.currentTimeMillis();

        // 기본 조건 빌드
        BooleanBuilder baseConditions = new BooleanBuilder()
                .and(eqIfPresent(contractMasterGa.partnerCompany, partnerCompany))
                .and(eqIfPresent(contractMasterGa.policyNumber, policyNumber))
                .and(eqIfPresent(contractMasterGa.contractStatus, contractStatus))
                .and(eqIfPresent(contractMasterGa.productCategory, productCategory))
                .and(eqIfPresent(contractMasterGa.paymentMethod, paymentMethod))
                .and(eqIfPresent(contractMasterGa.recruitEmployeeCode, recruitEmployeeCode))
                .and(eqIfPresent(contractMasterGa.collectionEmployeeCode, collectionEmployeeCode))
                .and(contractDateFrom(contractDateFrom))
                .and(contractDateTo(contractDateTo))
                .and(contractTypeEq(contractType))
                .and(insuranceTypeCodeFilter(insuranceTypeCode))
                .and(likeIfPresent(contractMasterGa.contractor, contractor))
                .and(likeIfPresent(contractMasterGa.insured, insured));

        if (simpleRegistrationOnly) {
            baseConditions.and(contractMasterGa.RegisterDate.isNotNull()
                    .and(contractMasterGa.RegisterDate.ne("")));
        }

        // 조직필터 없음 → 단일 쿼리
        if (orgEmployeeCodes == null) {
            return queryFactory.selectFrom(contractMasterGa).where(baseConditions).fetch();
        }
        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한) — 500건씩
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        LinkedHashMap<Integer, ContractMasterGa> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        StringPath empField = "2".equals(managementMode)
                ? contractMasterGa.recruitEmployeeCode
                : contractMasterGa.collectionEmployeeCode;

        if ("1".equals(managementMode) || "2".equals(managementMode)) {
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                long ct0 = System.currentTimeMillis();
                queryFactory.selectFrom(contractMasterGa)
                        .where(baseConditions, empField.in(chunk))
                        .fetch()
                        .forEach(c -> merged.putIfAbsent(c.getContractCode(), c));
                chunkCount++;
                log.info("[PERF-GA-QDsl] chunk#{} {}건: {}ms", chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
        } else {
            // 양쪽 OR: 모집 + 수금 각각
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                long ct0 = System.currentTimeMillis();
                queryFactory.selectFrom(contractMasterGa)
                        .where(baseConditions, contractMasterGa.recruitEmployeeCode.in(chunk))
                        .fetch()
                        .forEach(c -> merged.putIfAbsent(c.getContractCode(), c));
                chunkCount++;
                log.info("[PERF-GA-QDsl] chunk#{} 모집 {}건: {}ms", chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                long ct0 = System.currentTimeMillis();
                queryFactory.selectFrom(contractMasterGa)
                        .where(baseConditions, contractMasterGa.collectionEmployeeCode.in(chunk))
                        .fetch()
                        .forEach(c -> merged.putIfAbsent(c.getContractCode(), c));
                chunkCount++;
                log.info("[PERF-GA-QDsl] chunk#{} 수금 {}건: {}ms", chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
            }
        }

        log.info("[PERF-GA-QDsl] 전체: {}ms, {}청크, {}건", System.currentTimeMillis() - t0, chunkCount, merged.size());
        return new ArrayList<>(merged.values());
    }

    // === 헬퍼 ===

    private BooleanExpression eqIfPresent(StringPath path, String val) {
        return (val != null && !val.isBlank()) ? path.eq(val) : null;
    }

    private BooleanExpression likeIfPresent(StringPath path, String val) {
        return (val != null && !val.isBlank()) ? path.contains(val) : null;
    }

    /**
     * 페이지 + 합계 통합 쿼리 (1회 조회)
     * 사원코드 청크 분할 → contractCode 수집 → 해당 코드로 SUM + 페이지 조회
     *
     * @return { "count", "paidPremium", "convertedPremium", ... , "pageData": List<ContractMasterGa> }
     */
    public GaPageResult findPageWithSummary(BooleanBuilder baseConditions,
                                             Set<String> empCodes, String managementMode,
                                             int page, int size) {
        // 1) 조직필터 → 해당 contractCode 전체 수집 (청크 분할)
        List<Integer> allCodes;
        if (empCodes == null || empCodes.isEmpty()) {
            // 조직필터 없음 → 조건만으로 contractCode 조회
            allCodes = queryFactory
                    .select(contractMasterGa.contractCode)
                    .from(contractMasterGa)
                    .where(baseConditions)
                    .fetch();
        } else {
            var field = "2".equals(managementMode)
                    ? contractMasterGa.recruitEmployeeCode
                    : contractMasterGa.collectionEmployeeCode;

            Set<Integer> codeSet = new LinkedHashSet<>();
            List<String> empList = new ArrayList<>(empCodes);
            for (int i = 0; i < empList.size(); i += 2000) {
                List<String> chunk = empList.subList(i, Math.min(i + 2000, empList.size()));
                queryFactory
                        .select(contractMasterGa.contractCode)
                        .from(contractMasterGa)
                        .where(new BooleanBuilder(baseConditions).and(field.in(chunk)))
                        .fetch()
                        .forEach(codeSet::add);
            }
            allCodes = new ArrayList<>(codeSet);
        }

        long count = allCodes.size();
        if (count == 0) {
            return new GaPageResult(
                    Map.of("count", 0L, "paidPremium", 0L, "convertedPremium", 0L,
                            "convertedPremium2", 0L, "convertedPremium3", 0L, "monthlyConvertedPremium", 0L),
                    List.of());
        }

        // 2) contractCode IN으로 SUM + 페이지 데이터를 한 번에 처리
        //    SUM: 전체 contractCode 대상 (청크 분할)
        NumberExpression<Long> monthlyConverted = new CaseBuilder()
                .when(contractMasterGa.paymentMethod.eq("월납")).then(contractMasterGa.paidPremium.longValue())
                .when(contractMasterGa.paymentMethod.eq("2월납")).then(contractMasterGa.paidPremium.longValue().divide(2))
                .when(contractMasterGa.paymentMethod.eq("3월납")).then(contractMasterGa.paidPremium.longValue().divide(3))
                .when(contractMasterGa.paymentMethod.eq("6월납")).then(contractMasterGa.paidPremium.longValue().divide(6))
                .when(contractMasterGa.paymentMethod.eq("연납")).then(contractMasterGa.paidPremium.longValue().divide(12))
                .otherwise(0L);

        long sumPaid = 0, sumConv = 0, sumConv2 = 0, sumConv3 = 0, sumMonthly = 0;
        for (int i = 0; i < allCodes.size(); i += 2000) {
            List<Integer> chunk = allCodes.subList(i, Math.min(i + 2000, allCodes.size()));
            Tuple r = queryFactory
                    .select(
                            contractMasterGa.paidPremium.longValue().sum().coalesce(0L),
                            contractMasterGa.convertedPremium.longValue().sum().coalesce(0L),
                            contractMasterGa.convertedPremium2.longValue().sum().coalesce(0L),
                            contractMasterGa.convertedPremium3.longValue().sum().coalesce(0L),
                            monthlyConverted.sum().coalesce(0L)
                    )
                    .from(contractMasterGa)
                    .where(contractMasterGa.contractCode.in(chunk))
                    .fetchOne();
            if (r != null) {
                sumPaid += r.get(0, Long.class);
                sumConv += r.get(1, Long.class);
                sumConv2 += r.get(2, Long.class);
                sumConv3 += r.get(3, Long.class);
                sumMonthly += r.get(4, Long.class);
            }
        }

        // 3) 페이지 데이터: contractCode로 정렬 + 슬라이스 후 엔티티 조회
        //    contractCode 기준 페이지 범위 추출 → 해당 건만 엔티티 로드
        int from = page * size;
        int to = Math.min(from + size, allCodes.size());
        List<ContractMasterGa> pageData;
        if (from < allCodes.size()) {
            // contractCode로 페이지 범위 엔티티 조회 (정렬 포함)
            List<Integer> pageCodes = allCodes.subList(from, to);
            pageData = queryFactory
                    .selectFrom(contractMasterGa)
                    .where(contractMasterGa.contractCode.in(pageCodes))
                    .orderBy(contractMasterGa.contractDate.desc(), contractMasterGa.contractCode.desc())
                    .fetch();
        } else {
            pageData = List.of();
        }

        Map<String, Long> summary = Map.of(
                "count", count,
                "paidPremium", sumPaid,
                "convertedPremium", sumConv,
                "convertedPremium2", sumConv2,
                "convertedPremium3", sumConv3,
                "monthlyConvertedPremium", sumMonthly
        );

        return new GaPageResult(summary, pageData);
    }

    /** 페이지 + 합계 통합 결과 */
    public record GaPageResult(Map<String, Long> summary, List<ContractMasterGa> pageData) {}

    // === 필터 조건 메서드 ===

    public static BooleanExpression contractDateFrom(String date) {
        return date != null && !date.isBlank()
                ? contractMasterGa.contractDate.goe(date.replace("-", "")) : null;
    }

    public static BooleanExpression contractDateTo(String date) {
        return date != null && !date.isBlank()
                ? contractMasterGa.contractDate.loe(date.replace("-", "")) : null;
    }

    public static BooleanExpression partnerCompanyEq(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.partnerCompany.eq(val) : null;
    }

    public static BooleanExpression policyNumberEq(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.policyNumber.eq(val) : null;
    }

    public static BooleanExpression contractStatusEq(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.contractStatus.eq(val) : null;
    }

    public static BooleanExpression contractTypeEq(String val) {
        if (val == null || val.isBlank()) return null;
        // MegaNet: contractType=장기 조회 시 NULL도 포함
        return contractMasterGa.contractType.eq(val).or(contractMasterGa.contractType.isNull());
    }

    public static BooleanExpression insuranceTypeCodeFilter(String val) {
        if (val == null || val.isBlank()) return null;
        if ("life".equals(val)) return contractMasterGa.insuranceTypeCode.startsWith("ISR1");
        if ("nonlife".equals(val)) return contractMasterGa.insuranceTypeCode.startsWith("ISR2");
        return null;
    }

    public static BooleanExpression contractorLike(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.contractor.contains(val) : null;
    }

    public static BooleanExpression insuredLike(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.insured.contains(val) : null;
    }

    public static BooleanExpression recruitEmployeeCodeEq(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.recruitEmployeeCode.eq(val) : null;
    }

    public static BooleanExpression collectionEmployeeCodeEq(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.collectionEmployeeCode.eq(val) : null;
    }

    public static BooleanExpression productCategoryEq(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.productCategory.eq(val) : null;
    }

    public static BooleanExpression paymentMethodEq(String val) {
        return val != null && !val.isBlank() ? contractMasterGa.paymentMethod.eq(val) : null;
    }

    /**
     * 조직필터: 사원코드 IN (스냅샷+현재)
     * MSSQL 2100 파라미터 제한 대응 → 2000건씩 OR 분할
     */
    // ======================== 단건 조회 / 저장 / 페이지네이션 ========================

    /** 단건 조회 */
    public Optional<ContractMasterGa> findById(Integer contractCode) {
        ContractMasterGa found = em.find(ContractMasterGa.class, contractCode);
        return Optional.ofNullable(found);
    }

    /** 저장 */
    @Transactional
    public ContractMasterGa save(ContractMasterGa entity) {
        return em.merge(entity);
    }

    /**
     * 신계약마감 GA 조회 (페이지네이션)
     */
    public Page<ContractMasterGa> searchNewContractClosingGaPaged(
            String partnerCompany, String contractDateFrom, String contractDateTo,
            String contractStatus, String recruitEmployeeCode,
            String contractType, String insuranceTypeCode,
            String policyNumber, String contractorName, String insuredName,
            Set<String> orgEmployeeCodes, Pageable pageable) {

        BooleanBuilder where = new BooleanBuilder();
        where.and(partnerCompanyEq(partnerCompany));
        where.and(contractDateFrom(contractDateFrom));
        where.and(contractDateTo(contractDateTo));
        where.and(contractStatusEq(contractStatus));
        where.and(recruitEmployeeCodeEq(recruitEmployeeCode));
        where.and(contractTypeEq(contractType));
        where.and(insuranceTypeCodeFilter(insuranceTypeCode));
        where.and(policyNumberEq(policyNumber));
        where.and(contractorLike(contractorName));
        where.and(insuredLike(insuredName));
        where.and(employeeCodesIn(orgEmployeeCodes, "2")); // recruit only

        long total = queryFactory.select(contractMasterGa.count())
                .from(contractMasterGa).where(where).fetchOne();

        List<ContractMasterGa> content = queryFactory.selectFrom(contractMasterGa)
                .where(where)
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    public static com.querydsl.core.types.Predicate employeeCodesIn(Set<String> empCodes, String managementMode) {
        if (empCodes == null || empCodes.isEmpty()) return null;

        var field = "2".equals(managementMode)
                ? contractMasterGa.recruitEmployeeCode
                : contractMasterGa.collectionEmployeeCode;

        // 1000건 이하면 그냥 IN (MSSQL 2100 제한 - CASE문 파라미터 여유분 고려)
        if (empCodes.size() <= 1000) {
            return field.in(empCodes);
        }

        // 1000건씩 OR로 분할 (MSSQL 2100 파라미터 제한)
        List<String> codeList = new ArrayList<>(empCodes);
        BooleanBuilder builder = new BooleanBuilder();
        for (int i = 0; i < codeList.size(); i += 1000) {
            List<String> chunk = codeList.subList(i, Math.min(i + 1000, codeList.size()));
            builder.or(field.in(chunk));
        }
        return builder;
    }
}
