package com.appdoggaebi.megaliferootback.service;

import com.appdoggaebi.megaliferootback.config.JwtUtil;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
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
            result.put("position", "관리자");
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

        // 3. 사원마스터에서 이름 + 직책명 조회 (사원마스터 row 없거나 직책코드 없으면 "-")
        String nmKorname = getEmployeeName(noEmp);
        String position = getPositionName(noEmp);

        // 4. JWT 토큰 생성
        String token = jwtUtil.generateToken(idUser, noEmp, nmKorname, cdAuthority, ynAdmin);

        Map<String, Object> result = new HashMap<>();
        result.put("token", token);
        result.put("idUser", idUser);
        result.put("noEmp", noEmp);
        result.put("name", nmKorname);
        result.put("authority", cdAuthority);
        result.put("admin", "Y".equals(ynAdmin) || "T".equals(ynAdmin));
        result.put("position", position);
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

    /** 사원의 직책명 — 사원마스터.직책코드 → SY_HRCODE(CL_CODE='IS10') 매핑. 없으면 "-". */
    private String getPositionName(String noEmp) {
        try {
            String sql = "SELECT h.NM_CODE FROM [사원마스터$$] e " +
                    "LEFT JOIN SY_HRCODE h ON h.CL_CODE = 'IS10' AND h.CD_CODE = e.직책코드 " +
                    "WHERE e.사원코드 = :noEmp";
            Query q = entityManager.createNativeQuery(sql);
            q.setParameter("noEmp", noEmp);
            @SuppressWarnings("unchecked")
            List<Object> results = q.getResultList();
            if (!results.isEmpty() && results.get(0) != null) {
                String name = results.get(0).toString().trim();
                if (!name.isEmpty()) return name;
            }
        } catch (Exception e) {
            log.warn("Position lookup failed for {}: {}", noEmp, e.getMessage());
        }
        return "-";
    }

    // ── 회원가입 ─────────────────────────────────────────────────────────

    /** idUser 중복 검사. true=이미 존재. */
    public boolean isIdDuplicated(String idUser) {
        String sql = "SELECT 1 FROM [SY_SYSUSER$$] WHERE UPPER(ID_USER) = UPPER(:idUser)";
        Query q = entityManager.createNativeQuery(sql);
        q.setParameter("idUser", idUser);
        return !q.getResultList().isEmpty();
    }

    /**
     * FC 회원가입 — 사원마스터$$ + SY_SYSUSER$$ 두 테이블에 INSERT.
     *
     * 사원코드 채번: max(M으로 시작하는 사원코드)+1 → M + 6자리 zero-pad.
     * 사원구분=001(영업사원/FC), 재직구분=001(위촉), 입사일자=오늘.
     * 권한=FC_USER, YN_ADMIN=F, YN_USE=T.
     * 비밀번호는 DB의 HASHBYTES('SHA2_512', :pwd) 로 해시 (로그인 verifyPassword 와 동일 알고리즘).
     */
    @Transactional
    public Map<String, Object> signUp(String idUser, String password, String name, String email,
                                      String phone, String zipcode, String mainAddress, String detailAddress) {
        if (isIdDuplicated(idUser)) {
            return Map.of("result", false, "message", "이미 사용 중인 아이디입니다.");
        }

        String noEmp = generateNextEmployeeCode();
        String today = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        String fullAddress = (mainAddress == null ? "" : mainAddress)
                + ((detailAddress == null || detailAddress.isBlank()) ? "" : " " + detailAddress.trim());

        // 1) 사원마스터 INSERT — 등록일자/수정일자는 default getdate() 자동
        String empSql = "INSERT INTO [사원마스터$$] " +
                "(사원코드, 사원명, 이메일, 휴대폰, 현주소우편번호, 현주소1, 입사일자, " +
                "사원구분, 재직구분, 등록사원코드, 수정사원코드) " +
                "VALUES (:noEmp, :name, :email, :phone, :zipcode, :addr, :joinDate, " +
                "'001', '001', 'SYSTEM', 'SYSTEM')";
        Query empQ = entityManager.createNativeQuery(empSql);
        empQ.setParameter("noEmp", noEmp);
        empQ.setParameter("name", name);
        empQ.setParameter("email", email);
        empQ.setParameter("phone", phone);
        empQ.setParameter("zipcode", zipcode);
        empQ.setParameter("addr", fullAddress);
        empQ.setParameter("joinDate", today);
        empQ.executeUpdate();

        // 2) SY_SYSUSER$$ INSERT — rowid 는 IDENTITY 라 컬럼 목록에서 제외
        String userSql = "INSERT INTO [SY_SYSUSER$$] " +
                "(ID_USER, NO_EMP, NO_PASSWORD, CD_AUTHORITY, YN_ADMIN, YN_USE, " +
                "NO_REGIST, DT_REGIST, NO_MODIST, DT_MODIFY) " +
                "VALUES (:idUser, :noEmp, HASHBYTES('SHA2_512', :pwd), 'FC_USER', 'F', 'T', " +
                "'SYSTEM', GETDATE(), 'SYSTEM', GETDATE())";
        Query userQ = entityManager.createNativeQuery(userSql);
        userQ.setParameter("idUser", idUser);
        userQ.setParameter("noEmp", noEmp);
        userQ.setParameter("pwd", password);
        userQ.executeUpdate();

        log.info("[SignUp] idUser={} noEmp={} email={} phone={}", idUser, noEmp, email, mask(phone));

        Map<String, Object> result = new HashMap<>();
        result.put("result", true);
        result.put("message", "회원가입이 완료되었습니다.");
        result.put("noEmp", noEmp);
        return result;
    }

    /** M+6자리 패턴 중 최대값 +1. 없으면 M000001. */
    private String generateNextEmployeeCode() {
        String sql = "SELECT MAX(사원코드) FROM [사원마스터$$] " +
                "WHERE 사원코드 LIKE 'M[0-9][0-9][0-9][0-9][0-9][0-9]'";
        Query q = entityManager.createNativeQuery(sql);
        Object max = q.getSingleResult();
        long next = 1L;
        if (max != null) {
            String s = max.toString().trim();
            if (s.length() == 7 && s.startsWith("M")) {
                try { next = Long.parseLong(s.substring(1)) + 1; } catch (NumberFormatException ignored) {}
            }
        }
        return String.format("M%06d", next);
    }

    private String mask(String phone) {
        if (phone == null || phone.length() < 8) return phone;
        return phone.substring(0, 3) + "****" + phone.substring(phone.length() - 4);
    }
}
