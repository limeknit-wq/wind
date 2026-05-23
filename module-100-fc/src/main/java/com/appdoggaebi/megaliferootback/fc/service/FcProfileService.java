package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.FcProfileUpdateRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcProfileResponse;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;

/**
 * 본인 프로필 조회/수정 서비스.
 *
 * 사원마스터$$ 직접 native query 사용 (한글 컬럼). entity 의존 회피.
 * 사원구분/재직구분 코드→한글 매핑은 EmployeeService 의 매핑과 동일.
 */
@Service
public class FcProfileService {

    @PersistenceContext
    private final EntityManager entityManager;

    private static final Map<String, String> EMPLOYEE_TYPE_MAP = Map.of(
            "001", "영업사원", "002", "내근");
    private static final Map<String, String> EMPLOYMENT_TYPE_MAP = Map.of(
            "001", "위촉", "002", "해촉", "003", "후보자",
            "100", "재직", "101", "퇴직", "102", "후보자");

    public FcProfileService(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    public FcProfileResponse getProfile(String employeeCode) {
        String sql = "SELECT e.사원코드, e.사원명, e.이메일, e.휴대폰, e.실제생일, " +
                "e.입사일자, e.사원구분, e.재직구분, e.현주소우편번호, e.현주소1, " +
                "h.NM_CODE AS 직책명 " +
                "FROM [사원마스터$$] e " +
                "LEFT JOIN SY_HRCODE h ON h.CL_CODE = 'IS10' AND h.CD_CODE = e.직책코드 " +
                "WHERE e.사원코드 = :noEmp";
        Query q = entityManager.createNativeQuery(sql);
        q.setParameter("noEmp", employeeCode);

        @SuppressWarnings("unchecked")
        List<Object[]> rows = q.getResultList();
        if (rows.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "사원 정보를 찾을 수 없습니다.");
        }
        Object[] r = rows.get(0);
        return new FcProfileResponse(
                str(r[0]),
                str(r[1]),
                str(r[2]),
                str(r[3]),
                str(r[4]),
                fallbackDash(str(r[10])),
                str(r[5]),
                fallbackDash(EMPLOYEE_TYPE_MAP.get(str(r[6]))),
                fallbackDash(EMPLOYMENT_TYPE_MAP.get(str(r[7]))),
                str(r[8]),
                str(r[9])
        );
    }

    @Transactional
    public FcProfileResponse updateProfile(String employeeCode, FcProfileUpdateRequest req) {
        if (req.name() == null || req.name().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "이름은 필수입니다.");
        }
        if (req.email() == null || req.email().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "이메일은 필수입니다.");
        }
        if (req.phone() == null || req.phone().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "전화번호는 필수입니다.");
        }
        // birthDate 는 비울 수 있음. 값이 있을 땐 8자리 숫자만 허용
        String birth = req.birthDate();
        if (birth != null && !birth.isBlank() && !birth.matches("\\d{8}")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "생년월일은 YYYYMMDD 8자리여야 합니다.");
        }

        String sql = "UPDATE [사원마스터$$] SET " +
                "사원명 = :name, 이메일 = :email, 휴대폰 = :phone, 실제생일 = :birth, " +
                "수정사원코드 = :noEmp " +
                "WHERE 사원코드 = :noEmp";
        Query q = entityManager.createNativeQuery(sql);
        q.setParameter("name", req.name().trim());
        q.setParameter("email", req.email().trim());
        q.setParameter("phone", req.phone().replaceAll("\\D", ""));
        q.setParameter("birth", birth == null || birth.isBlank() ? null : birth);
        q.setParameter("noEmp", employeeCode);
        int updated = q.executeUpdate();
        if (updated == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "사원 정보를 찾을 수 없습니다.");
        }
        return getProfile(employeeCode);
    }

    private static String str(Object o) {
        return o == null ? "" : o.toString().trim();
    }

    private static String fallbackDash(String s) {
        return (s == null || s.isBlank()) ? "-" : s;
    }
}
