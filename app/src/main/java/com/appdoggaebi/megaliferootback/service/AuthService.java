package com.appdoggaebi.megaliferootback.service;

import com.appdoggaebi.megaliferootback.config.JwtUtil;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AuthService {

    @PersistenceContext
    private final EntityManager entityManager;
    private final JwtUtil jwtUtil;

    /**
     * 로그인 인증 - MSSQL HASHBYTES로 비밀번호 비교
     */
    public Map<String, Object> login(String idUser, String password) {
        // 1. 사용자 조회 + 비밀번호 검증 (SHA2_256)
        Object[] user = findUserWithPassword(idUser, password, "SHA2_256");

        // SHA2_256 실패시 SHA1 시도
        if (user == null) {
            user = findUserWithPassword(idUser, password, "SHA1");
        }

        // SHA1도 실패시 임시비밀번호 확인
        if (user == null) {
            user = findUserWithTempPassword(idUser, password);
        }

        if (user == null) {
            return null;
        }

        String noEmp = user[1] != null ? user[1].toString().trim() : "";
        String ynAdmin = user[2] != null ? user[2].toString().trim() : "N";
        String cdAuthority = user[4] != null ? user[4].toString().trim() : "";

        // 2. 사원마스터에서 이름 조회
        String nmKorname = getEmployeeName(noEmp);

        // 3. JWT 토큰 생성
        String token = jwtUtil.generateToken(idUser, noEmp, nmKorname, cdAuthority, ynAdmin);

        Map<String, Object> result = new HashMap<>();
        result.put("token", token);
        result.put("idUser", idUser);
        result.put("noEmp", noEmp);
        result.put("name", nmKorname);
        result.put("authority", cdAuthority);
        result.put("admin", "Y".equals(ynAdmin));
        return result;
    }

    private Object[] findUserWithPassword(String idUser, String password, String algorithm) {
        try {
            String sql = "SELECT ID_USER, NO_EMP, YN_ADMIN, YN_USE, CD_AUTHORITY " +
                    "FROM [SY_SYSUSER$$] " +
                    "WHERE ID_USER = :idUser AND YN_USE = 'Y' " +
                    "AND NO_PASSWORD = HASHBYTES(:algo, :pwd)";
            Query query = entityManager.createNativeQuery(sql);
            query.setParameter("idUser", idUser);
            query.setParameter("algo", algorithm);
            query.setParameter("pwd", password);

            @SuppressWarnings("unchecked")
            List<Object[]> results = query.getResultList();
            return results.isEmpty() ? null : results.get(0);
        } catch (Exception e) {
            log.warn("Password check with {} failed: {}", algorithm, e.getMessage());
            return null;
        }
    }

    private Object[] findUserWithTempPassword(String idUser, String password) {
        try {
            String sql = "SELECT ID_USER, NO_EMP, YN_ADMIN, YN_USE, CD_AUTHORITY " +
                    "FROM [SY_SYSUSER$$] " +
                    "WHERE ID_USER = :idUser AND YN_USE = 'Y' " +
                    "AND YN_IMSI = 'Y' AND IMSI_PWD = :pwd";
            Query query = entityManager.createNativeQuery(sql);
            query.setParameter("idUser", idUser);
            query.setParameter("pwd", password);

            @SuppressWarnings("unchecked")
            List<Object[]> results = query.getResultList();
            return results.isEmpty() ? null : results.get(0);
        } catch (Exception e) {
            log.warn("Temp password check failed: {}", e.getMessage());
            return null;
        }
    }

    private String getEmployeeName(String noEmp) {
        try {
            String sql = "SELECT 한글성명 FROM [사원마스터$$] WHERE 사원코드 = :noEmp";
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
