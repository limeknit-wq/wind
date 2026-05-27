package com.appdoggaebi.megaliferootback.fc.service;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 사원코드 → 자회사명(점포 트리 최상위 점포명) 변환.
 *
 * <p>점포마스터를 재귀 CTE로 BFS upward 하여 최상위(트리레벨=1) 점포의 점포명을 반환.
 * 사원에게 점포코드가 없거나 점포 트리가 끊겨있으면 "무소속" 반환.
 *
 * <p>사용처: DB 스토어 구매 시 {@code buyerCompanyCode}/예약회사 로 root-common-back 에 전달.
 * 결제 시점 스냅샷이므로 이 시점에 추출한 값을 그대로 저장 (사원이 나중에 점포 이동해도 변경 없음).
 *
 * <p>예시: 메가테크팀(5) → 메가라이프(4) → 씨제이4본부(2) → <b>메가라이프</b>(1)
 */
@Service
public class EmployeeCompanyResolver {

    private static final Logger log = LoggerFactory.getLogger(EmployeeCompanyResolver.class);
    public static final String UNAFFILIATED = "무소속";

    @PersistenceContext
    private EntityManager em;

    /** 사원 → 자회사명. 점포 없으면 "무소속". */
    public String resolveCompanyName(String employeeCode) {
        if (employeeCode == null || employeeCode.isBlank()) return UNAFFILIATED;
        String sql = """
                WITH path AS (
                    SELECT s.점포코드, s.점포명, s.직상점포코드, 0 AS depth
                    FROM 점포마스터 s
                    JOIN [사원마스터$$] e ON e.사원코드 = :emp AND e.점포코드 = s.점포코드
                    UNION ALL
                    SELECT m.점포코드, m.점포명, m.직상점포코드, p.depth + 1
                    FROM path p
                    JOIN 점포마스터 m ON m.점포코드 = p.직상점포코드
                    WHERE p.직상점포코드 IS NOT NULL
                      AND p.직상점포코드 <> ''
                      AND p.직상점포코드 <> '0000000000'
                      AND p.직상점포코드 <> p.점포코드
                )
                SELECT TOP 1 점포명 FROM path ORDER BY depth DESC
                OPTION (MAXRECURSION 20)
                """;
        Query q = em.createNativeQuery(sql);
        q.setParameter("emp", employeeCode);
        @SuppressWarnings("unchecked")
        List<Object> rows = q.getResultList();
        if (rows.isEmpty() || rows.get(0) == null) {
            log.info("[EmployeeCompanyResolver] no store path for employeeCode={} → '{}'",
                    employeeCode, UNAFFILIATED);
            return UNAFFILIATED;
        }
        String name = rows.get(0).toString().trim();
        return name.isEmpty() ? UNAFFILIATED : name;
    }
}
