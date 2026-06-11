package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PaymentMaintenanceRuleEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QPaymentMaintenanceRuleEmployee;
import com.appdoggaebi.megaliferootback.system.domain.entity.QSyHRCODE;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.Expression;
import com.querydsl.core.types.OrderSpecifier;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.Expressions;
import com.querydsl.core.types.dsl.NumberPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPaymentMaintenanceRuleEmployee.paymentMaintenanceRuleEmployee;
import static com.appdoggaebi.megaliferootback.common.domain.entity.QEmployeeMasterV.employeeMasterV;

/**
 * 지급_유지규정_사원 QueryDSL Repository
 * — 수수료규정등록(MCB) 화면 2개 탭
 * 1) 지급규정등록 탭: SP P_지급_유지규정_사원조회_메가부산 (구분='현재'/'전체')
 * - 사원마스터V INNER JOIN → b.사업단 LIKE @본부코드+'%'
 * - 구분='현재' → getdate() BETWEEN 시작일자 AND 종료일자
 * - 상품보종 LIKE '%' → NULL 제외
 * 2) 규정조회 탭: SP P_지급_유지규정_보험사조회_메가부산
 * - 사원마스터V INNER JOIN → b.사업단 = @본부코드, b.직책코드 = @직책코드
 * - GROUP BY (사업단,보험사코드,시작일자,종료일자,상품보종,총지급회차,선지급월)
 * - MAX(지급율01~60) 집계
 */
@Slf4j
@Repository
public class PaymentMaintenanceRuleEmployeeQdslRepository {

    private final JPAQueryFactory queryFactory;

    /**
     * SY_HRCODE alias — 보험사명 LEFT JOIN 용
     */
    private static final QSyHRCODE insurerHrCode = new QSyHRCODE("insurerHrCode");

    /**
     * payRate getter 60개 (리플렉션, static 초기화)
     */
    private static final java.lang.reflect.Method[] PAY_RATE_GETTERS = initPayRateGetters();

    private static final DateTimeFormatter YYYYMMDD = DateTimeFormatter.ofPattern("yyyyMMdd");

    public PaymentMaintenanceRuleEmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    // ══════════════════════════════════════════════════════════
    // 1) 지급규정등록 탭 — SP P_지급_유지규정_사원조회_메가부산
    // ══════════════════════════════════════════════════════════

    /**
     * 지급규정등록 탭 조회.
     * <pre>
     * FROM 지급_유지규정_사원 A
     *   INNER JOIN 사원마스터V B ON A.사원코드 = B.사원코드
     *   LEFT  JOIN SY_HRCODE  C ON CL_CODE='IS01' AND CD_CODE=A.보험사코드
     * WHERE B.사업단 LIKE storeCode%
     *   AND A.보험사구분 LIKE insurerType%
     *   AND A.상품보종 LIKE productType% (NULL 제외)
     *   [AND convert(varchar(8),getdate(),112) BETWEEN A.시작일자 AND A.종료일자]
     * ORDER BY (현재) A.사원코드, A.보험사구분, A.보험사코드, 입력일자
     *          (전체) 시작일자 DESC
     * </pre>
     */
    public List<Map<String, Object>> searchRegister(
            String storeCode, String insuranceCompanyType,
            String insuranceCompanyCode,
            String productInsuranceType, String employeeCode,
            boolean currentOnly) {

        long t0 = System.currentTimeMillis();

        QPaymentMaintenanceRuleEmployee a = paymentMaintenanceRuleEmployee;

        BooleanBuilder builder = new BooleanBuilder()
                .and(storeCodeLike(storeCode))
                .and(insuranceCompanyTypeLike(insuranceCompanyType))
                .and(insuranceCompanyCodeEq(insuranceCompanyCode))
                .and(employeeCodeEq(employeeCode))
                .and(productInsuranceTypeLike(productInsuranceType));
        if (currentOnly) {
            builder.and(currentDateBetweenStartEnd());
        }

        // SP ORDER BY: 현재→사원코드,보험사구분,보험사코드,입력일자 / 전체→시작일자 DESC
        OrderSpecifier<?>[] orderBy = currentOnly
                ? new OrderSpecifier<?>[]{a.employeeCode.asc(), a.insuranceCompanyType.asc(),
                a.insuranceCompanyCode.asc(), a.systemDate.asc()}
                : new OrderSpecifier<?>[]{a.startDate.desc()};

        List<Tuple> tuples = queryFactory.select(
                        a,                                  // 엔티티 전체 (A.* 필드)
                        employeeMasterV.businessUnit,       // B.사업단
                        employeeMasterV.businessUnitName,   // B.사업단명
                        employeeMasterV.headquarters,       // B.본부
                        employeeMasterV.headquartersName,   // B.본부명
                        employeeMasterV.subBranch,          // B.지점
                        employeeMasterV.subBranchName,      // B.지점명
                        employeeMasterV.center,             // B.센터
                        employeeMasterV.centerName,         // B.센터명
                        employeeMasterV.team,               // B.팀
                        employeeMasterV.teamName,           // B.팀명
                        employeeMasterV.employeeName,       // B.사원명
                        employeeMasterV.positionName,       // B.직책
                        employeeMasterV.resignedYn,         // B.재직여부
                        insurerHrCode.nmCode                // C.NM_CODE (보험사명)
                )
                .from(a)
                .innerJoin(employeeMasterV)
                .on(a.employeeCode.eq(employeeMasterV.employeeCode))
                .leftJoin(insurerHrCode)
                .on(insurerHrCode.clCode.eq("IS01")
                        .and(insurerHrCode.cdCode.eq(a.insuranceCompanyCode)))
                .where(builder)
                .orderBy(orderBy)
                .fetch();

        // Tuple → Map 변환
        List<Map<String, Object>> result = new ArrayList<>(tuples.size());
        for (Tuple t : tuples) {
            PaymentMaintenanceRuleEmployee entity = t.get(a);
            Map<String, Object> m = new LinkedHashMap<>();

            m.put("seq", entity.getSeq());
            m.put("inputDate", entity.getSystemDate() != null
                    ? entity.getSystemDate().format(YYYYMMDD) : "");

            // 조직계층 (B.사업단~팀) — ISNULL → nvl
            m.put("headquartersCode", t.get(employeeMasterV.businessUnit));
            m.put("headquartersName", t.get(employeeMasterV.businessUnitName));
            m.put("branchCode", nvl(t.get(employeeMasterV.headquarters)));
            m.put("branchName", nvl(t.get(employeeMasterV.headquartersName)));
            m.put("subBranchCode", nvl(t.get(employeeMasterV.subBranch)));
            m.put("subBranchName", nvl(t.get(employeeMasterV.subBranchName)));
            m.put("centerCode", nvl(t.get(employeeMasterV.center)));
            m.put("centerName", nvl(t.get(employeeMasterV.centerName)));
            m.put("teamCode", nvl(t.get(employeeMasterV.team)));
            m.put("teamName", nvl(t.get(employeeMasterV.teamName)));

            // 사원 정보
            m.put("employeeCode", entity.getEmployeeCode());
            m.put("employeeName", t.get(employeeMasterV.employeeName));
            m.put("positionName", t.get(employeeMasterV.positionName));  // B.직책(직책명)
            m.put("resignedStatus", t.get(employeeMasterV.resignedYn));

            // 보험사구분 — CASE ISNULL(A.보험사구분,'') WHEN '' THEN '전채'
            String insurerType = entity.getInsuranceCompanyType();
            m.put("insuranceCompanyType", hasText(insurerType) ? insurerType : "전채");

            m.put("insuranceCompanyCode", entity.getInsuranceCompanyCode());

            // 보험사명 — CASE ISNULL(보험사코드,'')='' THEN '전체' ELSE SY_HRCODE.NM_CODE
            String insurerCode = entity.getInsuranceCompanyCode();
            m.put("insuranceCompanyName",
                    hasText(insurerCode) ? nvl(t.get(insurerHrCode.nmCode)) : "전체");

            m.put("productInsuranceType", entity.getProductInsuranceType());
            m.put("paymentStart", entity.getPaymentStart());
            m.put("paymentEnd", entity.getPaymentEnd());
            m.put("paymentCycle", entity.getPaymentCycle());
            m.put("productCode", entity.getProductCode());
            m.put("productName", entity.getProductName());
            m.put("paymentBasis", entity.getPaymentBasis());
            m.put("paymentDateValue", entity.getPaymentDateValue());
            m.put("commissionPositionGrade", entity.getCommissionPositionGrade());  // A.수수료직급
            m.put("startDate", entity.getStartDate());
            m.put("endDate", entity.getEndDate());
            m.put("totalPaymentInstallment", entity.getTotalPaymentInstallment());
            m.put("totalPaymentRate", entity.getTotalPaymentRate());
            m.put("advancePaymentMonth", entity.getAdvancePaymentMonth());
            m.put("overdue", entity.getOverdue());
            m.put("collectionTransfer", entity.getCollectionTransfer());
            m.put("insuranceGuarantee", entity.getInsuranceGuarantee());
            m.put("firstPaymentBasis", entity.getFirstPaymentBasis());
            m.put("accumulationRate", entity.getAccumulationRate());

            // 지급율01~60
            putPayRates(m, entity);

            m.put("endType", entity.getEndType());
            m.put("category", entity.getCategory());
            result.add(m);
        }

        log.info("[PERF] PaymentMaintenanceRuleEmployee searchRegister: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ══════════════════════════════════════════════════════════
    // 2) 규정조회 탭 — SP P_지급_유지규정_보험사조회_메가부산
    // ══════════════════════════════════════════════════════════

    /**
     * 규정조회 탭 — GROUP BY 집계 조회.
     * <pre>
     * SELECT B.사업단, A.보험사코드, A.시작일자, A.종료일자, A.상품보종, A.총지급회차, A.선지급월,
     *        MAX(LTRIM(RTRIM(C.NM_CODE))), MAX(A.지급율01)~MAX(A.지급율60)
     * FROM 지급_유지규정_사원 A
     *   INNER JOIN 사원마스터V       B ON A.사원코드 = B.사원코드
     *   LEFT  JOIN SY_HRCODE        C ON CD_CODE=A.보험사코드 AND CL_CODE='IS01' AND CD_CODE&lt;&gt;'*'
     * WHERE B.사업단 = storeCode AND A.보험사구분 = insurerType AND B.직책코드 = positionCode
     * GROUP BY B.사업단, A.보험사코드, A.시작일자, A.종료일자, A.상품보종, A.총지급회차, A.선지급월
     * </pre>
     */
    public List<Map<String, Object>> searchView(
            String storeCode, String insuranceCompanyType,
            String insuranceCompanyCode, String positionCode) {

        long t0 = System.currentTimeMillis();

        QPaymentMaintenanceRuleEmployee a = paymentMaintenanceRuleEmployee;

        BooleanBuilder builder = new BooleanBuilder()
                .and(storeCodeEq(storeCode))
                .and(insuranceCompanyTypeEq(insuranceCompanyType))
                .and(insuranceCompanyCodeEq(insuranceCompanyCode))
                .and(positionCodeEq(positionCode));

        // SELECT 식 구성: 7(그룹) + 1(보험사명 MAX) + 60(지급율 MAX) = 68
        Expression<?>[] selections = new Expression<?>[68];
        selections[0] = employeeMasterV.businessUnit;          // 본부코드
        selections[1] = a.insuranceCompanyCode;                // 보험사코드
        selections[2] = a.startDate;                           // 시작일자
        selections[3] = a.endDate;                             // 종료일자
        selections[4] = a.productInsuranceType;                // 상품보종
        selections[5] = a.totalPaymentInstallment;             // 총지급회차
        selections[6] = a.advancePaymentMonth;                 // 선지급월
        selections[7] = Expressions.stringTemplate(            // MAX(LTRIM(RTRIM(NM_CODE)))
                "MAX(LTRIM(RTRIM({0})))", insurerHrCode.nmCode);
        for (int i = 0; i < 60; i++) {
            selections[8 + i] = payRatePath(a, i + 1).max();  // MAX(지급율XX)
        }

        List<Tuple> tuples = queryFactory.select(selections)
                .from(a)
                .innerJoin(employeeMasterV)
                .on(a.employeeCode.eq(employeeMasterV.employeeCode))
                .leftJoin(insurerHrCode)
                .on(insurerHrCode.cdCode.eq(a.insuranceCompanyCode)
                        .and(insurerHrCode.clCode.eq("IS01"))
                        .and(insurerHrCode.cdCode.ne("*")))
                .where(builder)
                .groupBy(employeeMasterV.businessUnit,
                        a.insuranceCompanyCode, a.startDate, a.endDate,
                        a.productInsuranceType, a.totalPaymentInstallment, a.advancePaymentMonth)
                .orderBy(a.insuranceCompanyCode.asc(), a.startDate.asc(), a.endDate.asc(),
                        a.productInsuranceType.asc(), a.totalPaymentInstallment.asc(),
                        a.advancePaymentMonth.asc())
                .fetch();

        // Tuple → Map 변환 (인덱스 기반)
        List<Map<String, Object>> result = new ArrayList<>(tuples.size());
        for (Tuple t : tuples) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("headquartersCode", t.get(0, String.class));
            m.put("insuranceCompanyCode", t.get(1, String.class));
            m.put("startDate", t.get(2, String.class));
            m.put("endDate", t.get(3, String.class));
            m.put("productInsuranceType", t.get(4, String.class));
            m.put("totalPaymentInstallment", t.get(5, Integer.class));
            m.put("advancePaymentMonth", t.get(6, Integer.class));

            Object insurerName = t.get(7, String.class);
            m.put("insuranceCompanyName", insurerName != null ? insurerName : "");

            for (int i = 0; i < 60; i++) {
                m.put(String.format("payRate%02d", i + 1), t.get(8 + i, BigDecimal.class));
            }
            result.add(m);
        }

        log.info("[PERF] PaymentMaintenanceRuleEmployee searchView: {}ms, {}건",
                System.currentTimeMillis() - t0, result.size());
        return result;
    }

    // ══════════════════════════════════════════════════════════
    //  BooleanExpression 필터 헬퍼
    // ══════════════════════════════════════════════════════════

    /**
     * 지급규정등록 탭 — B.사업단 LIKE storeCode% (SP: @본부코드+'%')
     */
    private BooleanExpression storeCodeLike(String storeCode) {
        return hasText(storeCode)
                ? employeeMasterV.businessUnit.like(storeCode + "%")
                : employeeMasterV.businessUnit.isNotNull();   // LIKE '%' — NULL 제외
    }

    /**
     * 규정조회 탭 — B.사업단 = storeCode (exact match)
     */
    private BooleanExpression storeCodeEq(String storeCode) {
        return hasText(storeCode) ? employeeMasterV.businessUnit.eq(storeCode) : null;
    }

    /**
     * 지급규정등록 탭 — A.보험사구분 LIKE insurerType%
     */
    private BooleanExpression insuranceCompanyTypeLike(String type) {
        return hasText(type)
                ? paymentMaintenanceRuleEmployee.insuranceCompanyType.like(type + "%")
                : null;
    }

    /**
     * 규정조회 탭 — A.보험사구분 = type (exact match)
     */
    private BooleanExpression insuranceCompanyTypeEq(String type) {
        return hasText(type) ? paymentMaintenanceRuleEmployee.insuranceCompanyType.eq(type) : null;
    }

    /**
     * A.상품보종 LIKE productType% — NULL 제외.
     * SP는 @상품보종='' → LIKE '%' → NULL 제외 (SQL Server LIKE '%' 은 NULL 미매칭).
     */
    private BooleanExpression productInsuranceTypeLike(String type) {
        return hasText(type)
                ? paymentMaintenanceRuleEmployee.productInsuranceType.like(type + "%")
                : paymentMaintenanceRuleEmployee.productInsuranceType.isNotNull();
    }

    /**
     * A.보험사코드 = insuranceCompanyCode (exact match)
     */
    private BooleanExpression insuranceCompanyCodeEq(String code) {
        return hasText(code) ? paymentMaintenanceRuleEmployee.insuranceCompanyCode.eq(code) : null;
    }

    /**
     * A.사원코드 = employeeCode (exact match)
     */
    private BooleanExpression employeeCodeEq(String code) {
        return hasText(code) ? paymentMaintenanceRuleEmployee.employeeCode.eq(code) : null;
    }

    /**
     * 규정조회 탭 — B.직책코드 = positionCode
     */
    private BooleanExpression positionCodeEq(String code) {
        return hasText(code) ? employeeMasterV.positionCode.eq(code) : null;
    }

    /**
     * 현재규정 필터 — convert(varchar(8),getdate(),112) BETWEEN A.시작일자 AND A.종료일자.
     * SP는 getdate()를 사용하지만 Java LocalDate.now()와 동일 (같은 타임존).
     */
    private BooleanExpression currentDateBetweenStartEnd() {
        String today = java.time.LocalDate.now().format(YYYYMMDD);
        return paymentMaintenanceRuleEmployee.startDate.loe(today)
                .and(paymentMaintenanceRuleEmployee.endDate.goe(today));
    }

    // ══════════════════════════════════════════════════════════
    //  유틸
    // ══════════════════════════════════════════════════════════

    /**
     * ISNULL 대응 — null → 빈문자열
     */
    private static String nvl(Object val) {
        return val != null ? val.toString() : "";
    }

    private static boolean hasText(String s) {
        return s != null && !s.isBlank();
    }

    /**
     * paymentRate01~60 동적 경로 생성 (GROUP BY MAX 용)
     */
    private static NumberPath<BigDecimal> payRatePath(QPaymentMaintenanceRuleEmployee a, int i) {
        return Expressions.numberPath(BigDecimal.class, a, String.format("paymentRate%02d", i));
    }

    /**
     * 엔티티 → Map에 payRate01~60 복사 (리플렉션)
     */
    private static void putPayRates(Map<String, Object> m, PaymentMaintenanceRuleEmployee e) {
        for (int i = 0; i < 60; i++) {
            try {
                m.put(String.format("payRate%02d", i + 1), PAY_RATE_GETTERS[i].invoke(e));
            } catch (ReflectiveOperationException ex) {
                m.put(String.format("payRate%02d", i + 1), null);
            }
        }
    }

    private static java.lang.reflect.Method[] initPayRateGetters() {
        java.lang.reflect.Method[] methods = new java.lang.reflect.Method[60];
        for (int i = 0; i < 60; i++) {
            try {
                methods[i] = PaymentMaintenanceRuleEmployee.class
                        .getMethod(String.format("getPaymentRate%02d", i + 1));
            } catch (NoSuchMethodException e) {
                throw new RuntimeException("Missing getter: getPaymentRate" + String.format("%02d", i + 1), e);
            }
        }
        return methods;
    }
}
