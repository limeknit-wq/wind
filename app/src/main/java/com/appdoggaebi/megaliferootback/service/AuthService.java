package com.appdoggaebi.megaliferootback.service;

import com.appdoggaebi.megaliferootback.config.JwtUtil;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@Slf4j
@RequiredArgsConstructor
public class AuthService {

    @PersistenceContext
    private final EntityManager entityManager;
    private final JwtUtil jwtUtil;

    /**
     * 로그인 인증 - 여러 해시 알고리즘 시도
     */
    public Map<String, Object> login(String idUser, String password) {
        // 하드코딩 관리자 로그인
        // admin: 관리자+FC 모두 접근 가능 (SUPER_ADMIN)
        // admin1/2/3: 관리자만 접근 가능 (ADMIN)
        Map<String, String> hardcodedAdmins = Map.of(
                "admin", "dkrnahs1!",
                "admin1", "zhRlfl1!",
                "admin2", "gkdldosk1!",
                "admin3", "zhQnfth1!"
        );
        String matchedPwd = hardcodedAdmins.get(idUser != null ? idUser.toLowerCase() : "");
        if (matchedPwd != null && matchedPwd.equals(password)) {
            String lowerUser = idUser.toLowerCase();
            String authority = "admin".equals(lowerUser) ? "SUPER_ADMIN" : "ADMIN";
            String token = jwtUtil.generateToken(idUser, "ADMIN", "관리자", authority, "Y");
            Map<String, Object> result = new HashMap<>();
            result.put("token", token);
            result.put("idUser", idUser);
            result.put("noEmp", "ADMIN");
            result.put("name", "관리자");
            result.put("authority", authority);
            result.put("admin", true);
            return result;
        }

        // 1. 먼저 사용자 존재 여부 확인
        Object[] user = findUser(idUser);
        if (user == null) {
            log.warn("User not found: {}", idUser);
            return null;
        }

        // 2. 비밀번호 검증 (여러 알고리즘 시도)
        if (!verifyPassword(idUser, password)) {
            log.warn("Password mismatch for user: {}", idUser);
            return null;
        }

        String noEmp = user[1] != null ? user[1].toString().trim() : "";
        String ynAdmin = user[2] != null ? user[2].toString().trim() : "N";
        String cdAuthority = user[4] != null ? user[4].toString().trim() : "";

        // 3. 사원마스터에서 이름 조회
        String nmKorname = getEmployeeName(noEmp);

        // 4. JWT 토큰 생성
        String token = jwtUtil.generateToken(idUser, noEmp, nmKorname, cdAuthority, ynAdmin);

        Map<String, Object> result = new HashMap<>();
        result.put("token", token);
        result.put("idUser", idUser);
        result.put("noEmp", noEmp);
        result.put("name", nmKorname);
        result.put("authority", cdAuthority);
        result.put("admin", "Y".equals(ynAdmin) || "T".equals(ynAdmin));
        return result;
    }

    private Object[] findUser(String idUser) {
        try {
            String sql = "SELECT ID_USER, NO_EMP, YN_ADMIN, YN_USE, CD_AUTHORITY " +
                    "FROM [SY_SYSUSER$$] WHERE UPPER(ID_USER) = UPPER(:idUser) AND YN_USE = 'T'";
            Query query = entityManager.createNativeQuery(sql);
            query.setParameter("idUser", idUser);

            @SuppressWarnings("unchecked")
            List<Object[]> results = query.getResultList();
            return results.isEmpty() ? null : results.get(0);
        } catch (Exception e) {
            log.error("User lookup failed: {}", e.getMessage());
            return null;
        }
    }

    private boolean verifyPassword(String idUser, String password) {
        // 64바이트 = SHA-512 해시
        // SHA2_512 시도 (VARCHAR)
        if (checkHash(idUser, password, "SHA2_512")) return true;
        // SHA2_512 NVARCHAR
        if (checkHashNvarchar(idUser, password, "SHA2_512")) return true;
        // SHA2_256 시도
        if (checkHash(idUser, password, "SHA2_256")) return true;
        // SHA1 시도
        if (checkHash(idUser, password, "SHA1")) return true;
        // 임시비밀번호 확인 (YN_IMSI 무관 - 값이 있으면 비교)
        if (checkTempPassword(idUser, password)) return true;
        return false;
    }

    private boolean checkHash(String idUser, String password, String algorithm) {
        try {
            String sql = "SELECT 1 FROM [SY_SYSUSER$$] " +
                    "WHERE UPPER(ID_USER) = UPPER(:idUser) AND YN_USE = 'T' " +
                    "AND NO_PASSWORD = HASHBYTES('" + algorithm + "', :pwd)";
            Query query = entityManager.createNativeQuery(sql);
            query.setParameter("idUser", idUser);
            query.setParameter("pwd", password);

            @SuppressWarnings("unchecked")
            List<?> results = query.getResultList();
            boolean matched = !results.isEmpty();
            if (matched) log.info("Password matched with algorithm: {} (VARCHAR)", algorithm);
            return matched;
        } catch (Exception e) {
            log.debug("Hash check {} (VARCHAR) failed: {}", algorithm, e.getMessage());
            return false;
        }
    }

    private boolean checkHashNvarchar(String idUser, String password, String algorithm) {
        try {
            String sql = "SELECT 1 FROM [SY_SYSUSER$$] " +
                    "WHERE UPPER(ID_USER) = UPPER(:idUser) AND YN_USE = 'T' " +
                    "AND NO_PASSWORD = HASHBYTES('" + algorithm + "', CAST(:pwd AS NVARCHAR(100)))";
            Query query = entityManager.createNativeQuery(sql);
            query.setParameter("idUser", idUser);
            query.setParameter("pwd", password);

            @SuppressWarnings("unchecked")
            List<?> results = query.getResultList();
            boolean matched = !results.isEmpty();
            if (matched) log.info("Password matched with algorithm: {} (NVARCHAR)", algorithm);
            return matched;
        } catch (Exception e) {
            log.debug("Hash check {} (NVARCHAR) failed: {}", algorithm, e.getMessage());
            return false;
        }
    }

    private boolean checkTempPassword(String idUser, String password) {
        try {
            String sql = "SELECT 1 FROM [SY_SYSUSER$$] " +
                    "WHERE UPPER(ID_USER) = UPPER(:idUser) AND YN_USE = 'T' " +
                    "AND IMSI_PWD = :pwd";
            Query query = entityManager.createNativeQuery(sql);
            query.setParameter("idUser", idUser);
            query.setParameter("pwd", password);

            @SuppressWarnings("unchecked")
            List<?> results = query.getResultList();
            boolean matched = !results.isEmpty();
            if (matched) log.info("Password matched via IMSI_PWD for user: {}", idUser);
            return matched;
        } catch (Exception e) {
            log.debug("Temp password check failed: {}", e.getMessage());
            return false;
        }
    }

    public Map<String, Object> debugUser(String idUser) {
        Map<String, Object> debug = new HashMap<>();
        try {
            // 테이블 존재 확인
            String sql1 = "SELECT TOP 5 ID_USER, NO_EMP, YN_ADMIN, YN_USE, CD_AUTHORITY, " +
                    "CONVERT(VARCHAR(128), NO_PASSWORD, 2) as PWD_HEX, " +
                    "DATALENGTH(NO_PASSWORD) as PWD_BYTES, IMSI_PWD, YN_IMSI " +
                    "FROM [SY_SYSUSER$$]";
            Query q1 = entityManager.createNativeQuery(sql1);
            @SuppressWarnings("unchecked")
            List<Object[]> allUsers = q1.getResultList();
            debug.put("totalUsersFound", allUsers.size());
            if (!allUsers.isEmpty()) {
                Object[] first = allUsers.get(0);
                debug.put("sampleUser", Map.of(
                        "idUser", first[0] != null ? first[0].toString() : "null",
                        "noEmp", first[1] != null ? first[1].toString() : "null",
                        "ynAdmin", first[2] != null ? first[2].toString() : "null",
                        "ynUse", first[3] != null ? first[3].toString() : "null",
                        "cdAuthority", first[4] != null ? first[4].toString() : "null",
                        "pwdHex", first[5] != null ? first[5].toString() : "null",
                        "pwdBytes", first[6] != null ? first[6].toString() : "null"
                ));
            }

            // 특정 사용자 조회
            String sql2 = "SELECT ID_USER, NO_EMP, YN_ADMIN, YN_USE, CD_AUTHORITY, " +
                    "CONVERT(VARCHAR(128), NO_PASSWORD, 2) as PWD_HEX, " +
                    "DATALENGTH(NO_PASSWORD) as PWD_BYTES, IMSI_PWD, YN_IMSI " +
                    "FROM [SY_SYSUSER$$] WHERE ID_USER = :idUser";
            Query q2 = entityManager.createNativeQuery(sql2);
            q2.setParameter("idUser", idUser);
            @SuppressWarnings("unchecked")
            List<Object[]> userResults = q2.getResultList();
            debug.put("userCount", userResults.size());
            if (!userResults.isEmpty()) {
                Object[] u = userResults.get(0);
                debug.put("targetUser", Map.of(
                        "idUser", u[0] != null ? u[0].toString() : "null",
                        "noEmp", u[1] != null ? u[1].toString() : "null",
                        "ynAdmin", u[2] != null ? u[2].toString() : "null",
                        "ynUse", u[3] != null ? u[3].toString() : "null",
                        "cdAuthority", u[4] != null ? u[4].toString() : "null",
                        "pwdHex", u[5] != null ? u[5].toString() : "null",
                        "pwdBytes", u[6] != null ? u[6].toString() : "null",
                        "imsiPwd", u[7] != null ? u[7].toString() : "null",
                        "ynImsi", u[8] != null ? u[8].toString() : "null"
                ));
            }
        } catch (Exception e) {
            debug.put("error", e.getMessage());
            debug.put("errorClass", e.getClass().getName());
        }
        return debug;
    }

    private String getEmployeeName(String noEmp) {
        try {
            String sql = "SELECT 사원명 FROM [사원마스터$$] WHERE 사원코드 = :noEmp";
            Query query = entityManager.createNativeQuery(sql);
            query.setParameter("noEmp", noEmp);

            @SuppressWarnings("unchecked")
            List<Object> results = query.getResultList();
            if (!results.isEmpty() && results.get(0) != null) {
                return results.get(0).toString().trim();
            }
        } catch (Exception e) {
            log.warn("Employee name lookup failed: {}", e.getMessage());
        }
        return idToDisplayName(noEmp);
    }

    private String idToDisplayName(String noEmp) {
        return noEmp != null && !noEmp.isEmpty() ? noEmp : "사용자";
    }
}
