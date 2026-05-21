package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.core.types.dsl.StringPath;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

@Repository
public class SyClosingEmployeeMasterQdslRepository {

    private static final int CHUNK_SIZE = 2000;
    private final JPAQueryFactory queryFactory;

    public SyClosingEmployeeMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    // ── Search Methods ──

    /** 마감사원마스터 조회 — null 파라미터는 조건에서 제외, IN절은 자동 청크 분할 */
    public List<SyClosingEmployeeMaster> search(
            String performanceMonth,
            Collection<String> directStoreCodes,
            Collection<String> employeeCodes,
            Boolean activeOnly) {
        return search(performanceMonth, directStoreCodes, employeeCodes, activeOnly, null, null, null);
    }

    /** 마감사원마스터 조회 — 조직 필드 + 수수료등급 필터 추가 */
    public List<SyClosingEmployeeMaster> search(
            String performanceMonth,
            Collection<String> directStoreCodes,
            Collection<String> employeeCodes,
            Boolean activeOnly,
            String headquartersCode,
            String subBranchCode,
            String teamCode) {
        return search(performanceMonth, directStoreCodes, employeeCodes, activeOnly,
                headquartersCode, subBranchCode, teamCode, null);
    }

    public List<SyClosingEmployeeMaster> search(
            String performanceMonth,
            Collection<String> directStoreCodes,
            Collection<String> employeeCodes,
            Boolean activeOnly,
            String headquartersCode,
            String subBranchCode,
            String teamCode,
            Integer commissionGrade) {

        BooleanBuilder base = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkActive(activeOnly))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkSubBranchCode(subBranchCode))
                .and(checkTeamCode(teamCode))
                .and(checkCommissionGrade(commissionGrade));

        // IN절 청크 분할 (MSSQL 2100 파라미터 제한)
        if (employeeCodes != null && employeeCodes.size() > CHUNK_SIZE) {
            return chunkedSearch(base, new ArrayList<>(employeeCodes),
                    syClosingEmployeeMaster.employeeCode);
        }
        if (directStoreCodes != null && directStoreCodes.size() > CHUNK_SIZE) {
            return chunkedSearch(base, new ArrayList<>(directStoreCodes),
                    syClosingEmployeeMaster.directStoreCode);
        }

        base.and(checkDirectStoreCodes(directStoreCodes))
            .and(checkEmployeeCodes(employeeCodes));
        return queryFactory.selectFrom(syClosingEmployeeMaster)
                .where(base).fetch();
    }

    /** 월도 범위 + 직상점포 기반 엔티티 조회 (재적인원 계산용, 복수 월도 사원 반환) */
    public List<SyClosingEmployeeMaster> searchByMonthRange(
            String monthFrom, String monthTo,
            Collection<String> directStoreCodes,
            Boolean activeOnly) {
        return searchByMonthRange(monthFrom, monthTo, directStoreCodes, activeOnly, null);
    }

    /** 월도 범위 + 직상점포 + 사원구분 기반 엔티티 조회 */
    public List<SyClosingEmployeeMaster> searchByMonthRange(
            String monthFrom, String monthTo,
            Collection<String> directStoreCodes,
            Boolean activeOnly,
            String employeeType) {

        BooleanBuilder base = new BooleanBuilder()
                .and(syClosingEmployeeMaster.performanceMonth.between(monthFrom, monthTo))
                .and(checkActive(activeOnly))
                .and(checkEmployeeType(employeeType));

        if (directStoreCodes != null && !directStoreCodes.isEmpty()) {
            if (directStoreCodes.size() > CHUNK_SIZE) {
                return chunkedSearch(base, new ArrayList<>(directStoreCodes),
                        syClosingEmployeeMaster.directStoreCode);
            }
            base.and(checkDirectStoreCodes(directStoreCodes));
        }

        return queryFactory.selectFrom(syClosingEmployeeMaster)
                .where(base).fetch();
    }

    /** 사원코드만 프로젝션 조회 */
    public List<String> searchEmployeeCodes(
            String performanceMonth,
            Boolean retiredOnly) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkRetired(retiredOnly));

        return queryFactory.select(syClosingEmployeeMaster.employeeCode)
                .from(syClosingEmployeeMaster)
                .where(conditions).fetch();
    }

    /** 사원코드만 프로젝션 조회 (직상점포 IN 조건, 퇴직자 포함/제외) */
    public List<String> searchEmployeeCodesByDirectStore(
            String performanceMonth,
            Collection<String> directStoreCodes,
            Boolean activeOnly) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkActive(activeOnly));

        if (directStoreCodes == null || directStoreCodes.isEmpty()) {
            return queryFactory.select(syClosingEmployeeMaster.employeeCode)
                    .from(syClosingEmployeeMaster)
                    .where(conditions).fetch();
        }

        // IN절 청크 분할
        List<String> result = new ArrayList<>();
        List<String> codeList = new ArrayList<>(directStoreCodes);
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.select(syClosingEmployeeMaster.employeeCode)
                    .from(syClosingEmployeeMaster)
                    .where(conditions, syClosingEmployeeMaster.directStoreCode.in(chunk))
                    .fetch());
        }
        return result;
    }

    /** 사원코드만 프로젝션 조회 (월도 범위, 직상점포 IN 조건) — DISTINCT로 중복 제거 */
    public List<String> searchEmployeeCodesByDirectStoreRange(
            String monthFrom, String monthTo,
            Collection<String> directStoreCodes,
            Boolean activeOnly) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(syClosingEmployeeMaster.performanceMonth.between(monthFrom, monthTo))
                .and(checkActive(activeOnly));

        if (directStoreCodes == null || directStoreCodes.isEmpty()) {
            return queryFactory.select(syClosingEmployeeMaster.employeeCode).distinct()
                    .from(syClosingEmployeeMaster)
                    .where(conditions).fetch();
        }

        Set<String> result = new HashSet<>();
        List<String> codeList = new ArrayList<>(directStoreCodes);
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            result.addAll(queryFactory.select(syClosingEmployeeMaster.employeeCode)
                    .from(syClosingEmployeeMaster)
                    .where(conditions, syClosingEmployeeMaster.directStoreCode.in(chunk))
                    .fetch());
        }
        return new ArrayList<>(result);
    }

    /** directStoreCode가 빈값/null인 사원코드 조회 (월도 범위) */
    public List<String> searchEmployeeCodesWithEmptyDirectStoreRange(
            String monthFrom, String monthTo, Boolean activeOnly) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(syClosingEmployeeMaster.performanceMonth.between(monthFrom, monthTo))
                .and(checkActive(activeOnly))
                .and(syClosingEmployeeMaster.directStoreCode.isNull()
                        .or(syClosingEmployeeMaster.directStoreCode.eq("")));
        return queryFactory.select(syClosingEmployeeMaster.employeeCode).distinct()
                .from(syClosingEmployeeMaster)
                .where(conditions).fetch();
    }

    /** directStoreCode가 빈값/null인 사원코드 조회 (점포 미배정 사원) */
    public List<String> searchEmployeeCodesWithEmptyDirectStore(
            String performanceMonth, Boolean activeOnly) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkActive(activeOnly))
                .and(syClosingEmployeeMaster.directStoreCode.isNull()
                        .or(syClosingEmployeeMaster.directStoreCode.eq("")));
        return queryFactory.select(syClosingEmployeeMaster.employeeCode)
                .from(syClosingEmployeeMaster)
                .where(conditions).fetch();
    }

    /** 직상점포별 사원수 GROUP BY COUNT — IN절 자동 청크 분할 */
    public Map<String, Long> countByDirectStore(
            String performanceMonth,
            Collection<String> directStoreCodes,
            Boolean activeOnly) {

        BooleanBuilder base = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkActive(activeOnly));

        if (directStoreCodes != null && directStoreCodes.size() > CHUNK_SIZE) {
            Map<String, Long> result = new HashMap<>();
            List<String> codeList = new ArrayList<>(directStoreCodes);
            for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
                List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
                BooleanBuilder chunkCond = new BooleanBuilder(base)
                        .and(syClosingEmployeeMaster.directStoreCode.in(chunk));
                fetchCountTuples(chunkCond, result);
            }
            return result;
        }

        base.and(checkDirectStoreCodes(directStoreCodes));
        Map<String, Long> result = new HashMap<>();
        fetchCountTuples(base, result);
        return result;
    }

    /** MAX(업적년월) — 최신 마감 월도 */
    public String findMaxPerformanceMonth() {
        return queryFactory.select(syClosingEmployeeMaster.performanceMonth.max())
                .from(syClosingEmployeeMaster)
                .fetchOne();
    }

    // ── Private Helpers ──

    /** 엔티티 조회 청크 분할 */
    private List<SyClosingEmployeeMaster> chunkedSearch(
            BooleanBuilder base, List<String> codes, StringPath path) {
        List<SyClosingEmployeeMaster> result = new ArrayList<>();
        for (int i = 0; i < codes.size(); i += CHUNK_SIZE) {
            List<String> chunk = codes.subList(i, Math.min(i + CHUNK_SIZE, codes.size()));
            BooleanBuilder chunkCond = new BooleanBuilder(base).and(path.in(chunk));
            result.addAll(queryFactory.selectFrom(syClosingEmployeeMaster)
                    .where(chunkCond).fetch());
        }
        return result;
    }

    /** GROUP BY COUNT 결과를 Map에 누적 */
    private void fetchCountTuples(BooleanBuilder conditions, Map<String, Long> target) {
        List<Tuple> tuples = queryFactory
                .select(syClosingEmployeeMaster.directStoreCode,
                        syClosingEmployeeMaster.employeeCode.count())
                .from(syClosingEmployeeMaster)
                .where(conditions)
                .groupBy(syClosingEmployeeMaster.directStoreCode)
                .fetch();
        for (Tuple t : tuples) {
            String sc = t.get(syClosingEmployeeMaster.directStoreCode);
            Long cnt = t.get(syClosingEmployeeMaster.employeeCode.count());
            if (sc != null && cnt != null) {
                target.merge(sc, cnt, Long::sum);
            }
        }
    }

    // ── BooleanExpression (private, null → 조건 무시) ──

    /** 업적년월 = ? */
    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null
                ? syClosingEmployeeMaster.performanceMonth.eq(performanceMonth) : null;
    }

    /** 직상점포코드 IN (?) */
    private BooleanExpression checkDirectStoreCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty())
                ? syClosingEmployeeMaster.directStoreCode.in(codes) : null;
    }

    /** 사원코드 IN (?) */
    private BooleanExpression checkEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty())
                ? syClosingEmployeeMaster.employeeCode.in(codes) : null;
    }

    /** 본부코드 = ? */
    private BooleanExpression checkHeadquartersCode(String code) {
        return (code != null && !code.isEmpty())
                ? syClosingEmployeeMaster.headquartersCode.eq(code) : null;
    }

    /** 지점코드 = ? */
    private BooleanExpression checkSubBranchCode(String code) {
        return (code != null && !code.isEmpty())
                ? syClosingEmployeeMaster.subBranchCode.eq(code) : null;
    }

    /** 팀코드 = ? */
    private BooleanExpression checkTeamCode(String code) {
        return (code != null && !code.isEmpty())
                ? syClosingEmployeeMaster.teamCode.eq(code) : null;
    }

    /** 수수료등급 = ? */
    private BooleanExpression checkCommissionGrade(Integer grade) {
        return grade != null ? syClosingEmployeeMaster.commissionGrade.eq(grade) : null;
    }

    /** 사원구분 = ? (영업사원/임직원) */
    private BooleanExpression checkEmployeeType(String employeeType) {
        return (employeeType != null && !employeeType.isEmpty())
                ? syClosingEmployeeMaster.employeeType.eq(employeeType) : null;
    }

    /** 재직: 퇴직여부 NOT IN ('Y','T') OR IS NULL */
    private BooleanExpression checkActive(Boolean activeOnly) {
        return Boolean.TRUE.equals(activeOnly)
                ? syClosingEmployeeMaster.resignedYn.notIn("Y", "T")
                    .or(syClosingEmployeeMaster.resignedYn.isNull())
                : null;
    }

    /** 퇴직: 퇴직여부 IN ('Y','T') */
    private BooleanExpression checkRetired(Boolean retiredOnly) {
        return Boolean.TRUE.equals(retiredOnly)
                ? syClosingEmployeeMaster.resignedYn.in("Y", "T")
                : null;
    }
}
