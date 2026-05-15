package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.StringPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;

import java.util.*;

import static com.appdoggaebi.megaliferootback.hr.domain.entity.QEmployee.employee;

/**
 * 사원마스터 QueryDSL Repository
 * — MSSQL 2100 파라미터 제한 대응: 청크 분할 (CHUNK_SIZE=2000)
 * — EmployeeRepository(JPA) 동일 시그니처 유지 + searchAll 검색 메서드 추가
 */
@Slf4j
@Repository
public class EmployeeQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public EmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ======================== JPA Repository 호환 메서드 ========================

    /** 단건 조회 (PK: employeeCode) */
    public Optional<Employee> findById(String employeeCode) {
        Employee found = em.find(Employee.class, employeeCode);
        return Optional.ofNullable(found);
    }

    /** 사원코드 IN — 청크 분할 */
    public List<Employee> findByEmployeeCodeIn(Collection<String> codes) {
        if (codes == null || codes.isEmpty()) return Collections.emptyList();
        List<String> codeList = new ArrayList<>(codes);
        List<Employee> result = new ArrayList<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.selectFrom(employee)
                    .where(employee.employeeCode.in(chunk))
                    .fetch());
        }
        return result;
    }

    /** 점포코드 IN — 청크 분할 */
    public List<Employee> findByStoreCodeIn(Collection<String> codes) {
        if (codes == null || codes.isEmpty()) return Collections.emptyList();
        List<String> codeList = new ArrayList<>(codes);
        List<Employee> result = new ArrayList<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.selectFrom(employee)
                    .where(employee.storeCode.in(chunk))
                    .fetch());
        }
        return result;
    }

    /** 직상점포 IN — 청크 분할 */
    public List<Employee> findByDirectStoreIn(Collection<String> codes) {
        if (codes == null || codes.isEmpty()) return Collections.emptyList();
        List<String> codeList = new ArrayList<>(codes);
        List<Employee> result = new ArrayList<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.selectFrom(employee)
                    .where(employee.directStore.in(chunk))
                    .fetch());
        }
        return result;
    }

    /** findAllById 호환 — findByEmployeeCodeIn과 동일 */
    public List<Employee> findAllById(Collection<String> codes) {
        return findByEmployeeCodeIn(codes);
    }

    /** 전체 조회 */
    public List<Employee> findAll() {
        return queryFactory.selectFrom(employee).fetch();
    }

    /** 지사코드 eq */
    public List<Employee> findByBranchCode(String branchCode) {
        return queryFactory.selectFrom(employee)
                .where(employee.branchCode.eq(branchCode))
                .fetch();
    }

    /** 사업단코드 eq */
    public List<Employee> findByBusinessUnitCode(String businessUnitCode) {
        return queryFactory.selectFrom(employee)
                .where(employee.businessUnitCode.eq(businessUnitCode))
                .fetch();
    }

    /** 본부코드 eq */
    public List<Employee> findByHeadquartersCode(String headquartersCode) {
        return queryFactory.selectFrom(employee)
                .where(employee.headquartersCode.eq(headquartersCode))
                .fetch();
    }

    // ======================== 검색 메서드 (Specification 대체) ========================

    /**
     * 사원 목록 검색 (다중 필터) — null/빈값 파라미터는 조건에서 제외
     *
     * @param orgCodes  조직필터 (storeCode OR directStore IN) — null=전체, empty=결과없음
     * @param dateField 날짜 필터 대상 필드명 ("joinDate", "resignDate" 등) — null이면 날짜 필터 무시
     * @param dateFrom  날짜 시작값 (YYYYMMDD)
     * @param dateTo    날짜 종료값 (YYYYMMDD)
     */
    public List<Employee> searchAll(String employeeName, String employeeCode,
                                     String employmentType, String joinType,
                                     String headquartersCode, String businessUnitCode,
                                     String branchCode, String channel,
                                     String rankCode, String positionCode,
                                     String uniqueNumber, Set<String> orgCodes,
                                     String dateField, String dateFrom, String dateTo) {

        long t0 = System.currentTimeMillis();

        BooleanBuilder base = new BooleanBuilder()
                .and(checkEmployeeName(employeeName))
                .and(checkEmployeeCode(employeeCode))
                .and(checkEmploymentType(employmentType))
                .and(checkJoinType(joinType))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkBusinessUnitCode(businessUnitCode))
                .and(checkBranchCode(branchCode))
                .and(checkChannel(channel))
                .and(checkRankCode(rankCode))
                .and(checkPositionCode(positionCode))
                .and(checkUniqueNumber(uniqueNumber));

        // 날짜 필터
        if (StringUtils.hasText(dateField)) {
            StringPath datePath = resolveDatePath(dateField);
            if (datePath != null) {
                base.and(checkDateGte(datePath, dateFrom));
                base.and(checkDateLte(datePath, dateTo));
            }
        }

        // 조직필터 없음 -> 단일 쿼리
        if (orgCodes == null) {
            List<Employee> result = queryFactory.selectFrom(employee)
                    .where(base)
                    .fetch();
            log.info("[PERF-EMP-QDsl] searchAll 조직필터없음: {}ms, {}건",
                    System.currentTimeMillis() - t0, result.size());
            return result;
        }

        // 조직필터 비어있음 -> 빈 결과
        if (orgCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // 조직필터: storeCode OR directStore IN (청크 분할, 중복 제거)
        List<String> codeList = new ArrayList<>(orgCodes);
        LinkedHashMap<String, Employee> merged = new LinkedHashMap<>();
        int chunkCount = 0;

        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            long ct0 = System.currentTimeMillis();

            // storeCode IN chunk
            queryFactory.selectFrom(employee)
                    .where(base, employee.storeCode.in(chunk))
                    .fetch()
                    .forEach(e -> merged.putIfAbsent(e.getEmployeeCode(), e));

            // directStore IN chunk
            queryFactory.selectFrom(employee)
                    .where(base, employee.directStore.in(chunk))
                    .fetch()
                    .forEach(e -> merged.putIfAbsent(e.getEmployeeCode(), e));

            chunkCount++;
            log.info("[PERF-EMP-QDsl] searchAll org chunk#{} {}건: {}ms",
                    chunkCount, chunk.size(), System.currentTimeMillis() - ct0);
        }

        log.info("[PERF-EMP-QDsl] searchAll 전체: {}ms, {}청크, {}건",
                System.currentTimeMillis() - t0, chunkCount, merged.size());
        return new ArrayList<>(merged.values());
    }

    /** 사원명 LIKE 검색 (AgentCodeService용) */
    public List<Employee> searchByNameLike(String employeeName) {
        if (!StringUtils.hasText(employeeName)) return Collections.emptyList();
        return queryFactory.selectFrom(employee)
                .where(employee.employeeName.contains(employeeName))
                .fetch();
    }

    /** 사원명 LIKE + 재직구분 eq 검색 (AgentCodeService용) */
    public List<Employee> searchByNameAndType(String employeeName, String employmentType) {
        BooleanBuilder builder = new BooleanBuilder()
                .and(checkEmployeeName(employeeName))
                .and(checkEmploymentType(employmentType));
        return queryFactory.selectFrom(employee)
                .where(builder)
                .fetch();
    }

    // ======================== BooleanExpression (private, null -> skip) ========================

    private BooleanExpression checkEmployeeName(String name) {
        return StringUtils.hasText(name)
                ? employee.employeeName.contains(name) : null;
    }

    private BooleanExpression checkEmployeeCode(String code) {
        return StringUtils.hasText(code)
                ? employee.employeeCode.eq(code) : null;
    }

    /** 재직구분 eq — "003"(후보자)은 "102"(내근후보자)도 포함 */
    private BooleanExpression checkEmploymentType(String type) {
        if (!StringUtils.hasText(type)) return null;
        if ("003".equals(type)) {
            return employee.employmentType.in("003", "102");
        }
        return employee.employmentType.eq(type);
    }

    private BooleanExpression checkJoinType(String type) {
        return StringUtils.hasText(type)
                ? employee.joinType.eq(type) : null;
    }

    private BooleanExpression checkHeadquartersCode(String code) {
        return StringUtils.hasText(code)
                ? employee.headquartersCode.eq(code) : null;
    }

    private BooleanExpression checkBusinessUnitCode(String code) {
        return StringUtils.hasText(code)
                ? employee.businessUnitCode.eq(code) : null;
    }

    private BooleanExpression checkBranchCode(String code) {
        return StringUtils.hasText(code)
                ? employee.branchCode.eq(code) : null;
    }

    private BooleanExpression checkChannel(String channel) {
        return StringUtils.hasText(channel)
                ? employee.channel.eq(channel) : null;
    }

    private BooleanExpression checkRankCode(String code) {
        return StringUtils.hasText(code)
                ? employee.rankCode.eq(code) : null;
    }

    private BooleanExpression checkPositionCode(String code) {
        return StringUtils.hasText(code)
                ? employee.positionCode.eq(code) : null;
    }

    private BooleanExpression checkUniqueNumber(String number) {
        return StringUtils.hasText(number)
                ? employee.uniqueNumber.contains(number) : null;
    }

    private BooleanExpression checkResignedYn(String yn) {
        return StringUtils.hasText(yn)
                ? employee.resignedYn.eq(yn) : null;
    }

    /** 날짜 >= (하이픈 제거) */
    private BooleanExpression checkDateGte(StringPath field, String from) {
        if (!StringUtils.hasText(from)) return null;
        return field.goe(from.replace("-", ""));
    }

    /** 날짜 <= (하이픈 제거) */
    private BooleanExpression checkDateLte(StringPath field, String to) {
        if (!StringUtils.hasText(to)) return null;
        return field.loe(to.replace("-", ""));
    }

    // ======================== 유틸 ========================

    /** dateField 문자열 → QEmployee StringPath 변환 */
    private StringPath resolveDatePath(String dateField) {
        if (dateField == null) return null;
        return switch (dateField) {
            case "joinDate" -> employee.joinDate;
            case "resignDate" -> employee.resignDate;
            case "commissionDate" -> employee.commissionDate;
            case "dismissalDate" -> employee.dismissalDate;
            case "recommissionDate" -> employee.recommissionDate;
            case "redismissalDate" -> employee.redismissalDate;
            case "contractStartDate" -> employee.contractStartDate;
            case "contractEndDate" -> employee.contractEndDate;
            default -> employee.joinDate;
        };
    }
}
