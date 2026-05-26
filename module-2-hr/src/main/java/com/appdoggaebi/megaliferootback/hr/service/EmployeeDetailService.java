package com.appdoggaebi.megaliferootback.hr.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

/**
 * 사원정보(관리자) 하단 서브탭 데이터 조회 서비스.
 * SP 로직을 참고하되 F_ORG_TopDown 등 미존재 함수 대신 테이블 직접 쿼리.
 * 모든 메서드는 사원코드 기준으로 해당 테이블을 SELECT.
 *
 * SY_HRCODE 컬럼명: CL_CODE(분류코드), CD_CODE(코드), NM_CODE(한글명),
 *                    YN_USE(사용여부), NO_SORT(정렬순서)
 */
@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EmployeeDetailService {

    private final JdbcTemplate jdbcTemplate;

    /**
     * 보험사위촉이력 — 사원_사용인코드 + SY_HRCODE(보험사명) JOIN.
     * SP: P_SawonRegPgm_07_사용인코드조회 간소화 버전.
     */
    public List<Map<String, Object>> getEntrustHistory(String employeeCode) {
        String sql = """
            SELECT a.보험사코드, h.NM_CODE AS 보험사명,
                   a.사용인코드 AS FP코드,
                   a.위촉일자, a.해촉일자,
                   CASE WHEN a.해촉일자 IS NOT NULL AND a.해촉일자 <> '' AND a.해촉일자 <= CONVERT(varchar(8), GETDATE(), 112) THEN N'해촉'
                        ELSE N'위촉' END AS 위촉상태,
                   a.비고,
                   a.대표코드여부, a.일련번호
            FROM 사원_사용인코드 a
            LEFT JOIN SY_HRCODE h ON h.CL_CODE='IS01' AND h.CD_CODE=a.보험사코드 AND h.YN_USE='T'
            WHERE a.사원코드 = ?
            ORDER BY h.NO_SORT, a.일련번호
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 경력사항 — 사원점포변경이력 (조직 이동 이력).
     * SP: P_SawonRegPgm_사원관리요소 참고.
     */
    public List<Map<String, Object>> getCareerHistory(String employeeCode) {
        String sql = """
            SELECT 시작년월, 종료년월, 변경일자, 변경구분, 변경사유,
                   회사코드, 채널, 본부, 사업단, 지사, 지점, 팀,
                   직상점포코드, 직급코드, 직책코드,
                   일련번호
            FROM 사원점포변경이력
            WHERE 사원코드 = ?
            ORDER BY 시작년월 DESC, 일련번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 자격사항 — 사원_분급이력.
     * SP: P_사원_분급이력조회 @구분='s' 간소화.
     */
    public List<Map<String, Object>> getQualificationHistory(String employeeCode) {
        String sql = """
            SELECT 일련번호, 구분, 시작년월, 종료년월, 비고,
                   등록사원코드, 등록일자
            FROM 사원_분급이력
            WHERE 사원코드 = ?
            ORDER BY 시작년월 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 가족사항 — 사원_가족관계.
     * SP: P_사원가족 (write-only) — SELECT 직접 구현.
     */
    public List<Map<String, Object>> getFamily(String employeeCode) {
        String sql = """
            SELECT 가족관계, 가족명, 생년월일, 성별, 동거여부, 학력, 직업
            FROM 사원_가족관계
            WHERE 사원코드 = ?
            ORDER BY 가족관계
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * FP정보 — 사원_사용인코드에서 FP코드(사용인코드) 관련 정보.
     * SP: insaorg:SawonRegPgm_07_s3 참고.
     */
    public List<Map<String, Object>> getFpInfo(String employeeCode) {
        String sql = """
            SELECT a.보험사코드, h.NM_CODE AS 보험사명,
                   a.사용인코드 AS FP코드,
                   a.위촉일자, a.해촉일자,
                   a.대표코드여부,
                   a.정산점포코드,
                   a.시작일자, a.종료일자,
                   a.비고
            FROM 사원_사용인코드 a
            LEFT JOIN SY_HRCODE h ON h.CL_CODE='IS01' AND h.CD_CODE=a.보험사코드 AND h.YN_USE='T'
            WHERE a.사원코드 = ?
            ORDER BY h.NO_SORT, a.보험사코드
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 계좌정보 — 사원_계좌정보 + SY_HRCODE(은행명) JOIN.
     * SP: P_사원_최종계좌조회 참고 (종료일자='99991231' 조건은 현재 유효 계좌).
     */
    public List<Map<String, Object>> getAccountInfo(String employeeCode) {
        String sql = """
            SELECT a.일련번호, a.계좌구분, a.관계,
                   a.시작일자, a.종료일자,
                   a.은행코드, h.NM_CODE AS 은행명,
                   a.계좌번호, a.예금주, a.비고
            FROM 사원_계좌정보 a
            LEFT JOIN SY_HRCODE h ON h.CL_CODE='IS46' AND h.CD_CODE=a.은행코드
            WHERE a.사원코드 = ?
            ORDER BY a.종료일자 DESC, a.일련번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 상벌사항 — 사원_상벌.
     * SP: P_사원_경력상벌사항 @구분='S'.
     */
    public List<Map<String, Object>> getRewardPunishment(String employeeCode) {
        String sql = """
            SELECT 일련번호, 사고명, 사고시작일, 사고종료일,
                   제재사항, 제재일자, 비고
            FROM 사원_상벌
            WHERE 사원코드 = ?
            ORDER BY 제재일자 DESC, 일련번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 직책이력 — 사원점포변경이력 (직책/직급 변경 중심).
     * SP: P_사원_직책변경이력 (write-only) — SELECT 직접 구현.
     */
    public List<Map<String, Object>> getPositionHistory(String employeeCode) {
        String sql = """
            SELECT 시작년월, 종료년월, 변경일자, 변경구분,
                   직급코드, 직책코드, 직책위임월,
                   변경사유, 멘토사원코드, MP사원코드, EP사원코드,
                   일련번호
            FROM 사원점포변경이력
            WHERE 사원코드 = ?
            ORDER BY 시작년월 DESC, 일련번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 생보협회보수교육 — 사원_교육관리 (교육구분으로 생보/손보 구분).
     * SP: P_사원_교육관리_조회 간소화.
     */
    public List<Map<String, Object>> getLifeInsuranceEducation(String employeeCode) {
        String sql = """
            SELECT 일련번호, 교육구분, 교육년월, 신청일자,
                   입과일, 수료일, 수료여부,
                   교육취소, 취소사유
            FROM 사원_교육관리
            WHERE 사원코드 = ? AND (교육구분 LIKE N'%생보%' OR 교육구분 IN ('001','01','1'))
            ORDER BY 교육년월 DESC, 일련번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 손보협회보수교육 — 사원_교육관리 (손보 관련 코드 필터).
     */
    public List<Map<String, Object>> getNonLifeInsuranceEducation(String employeeCode) {
        String sql = """
            SELECT 일련번호, 교육구분, 교육년월, 신청일자,
                   입과일, 수료일, 수료여부,
                   교육취소, 취소사유
            FROM 사원_교육관리
            WHERE 사원코드 = ? AND (교육구분 LIKE N'%손보%' OR 교육구분 IN ('002','02','2'))
            ORDER BY 교육년월 DESC, 일련번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 제재이력 — 사원_제재이력관리.
     * SP: P_FP제재이력_조회 간소화.
     */
    public List<Map<String, Object>> getSanctionHistory(String employeeCode) {
        String sql = """
            SELECT 일련번호, 접수일자, 제재기관구분, 제재기관코드,
                   위반기간시작일, 위반기간종료일, 위반세부,
                   구분, 제재양정항목, 정지시작일, 정지종료일,
                   영윤위제재양정항목, 세부사항, 비고,
                   증권번호, 제재확정일, 조치일자,
                   귀속영윤위월, 최종여부
            FROM 사원_제재이력관리
            WHERE 사원코드 = ?
            ORDER BY 접수일자 DESC, 일련번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 불완전판매관리 — 리스크_불완전판매.
     * SP: P_ContractImperfectSalesRowData_불완전판매_조회 간소화.
     */
    public List<Map<String, Object>> getImperfectSales(String employeeCode) {
        String sql = """
            SELECT a.접수번호, a.처리일자, a.불판사유코드,
                   a.관련사원코드, a.증권번호, a.보험사코드,
                   h.NM_CODE AS 보험사명,
                   a.비매칭확정, a.비고
            FROM 리스크_불완전판매 a
            LEFT JOIN SY_HRCODE h ON h.CL_CODE='IS01' AND h.CD_CODE=a.보험사코드 AND h.YN_USE='T'
            WHERE a.관련사원코드 = ?
            ORDER BY a.처리일자 DESC, a.접수번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * VOC/민원 — 리스크_보험사VOC민원.
     * SP: P_VOCHistoryPgm_VOC보험사민원_조회 간소화.
     */
    public List<Map<String, Object>> getVocComplaints(String employeeCode) {
        String sql = """
            SELECT a.접수번호, a.접수일, a.민원구분,
                   a.민원유형_대분류, a.민원유형_소분류, a.민원유형_상세사유,
                   a.민원인, a.요청내용,
                   a.관련사원코드, a.처리결과, a.종결일자,
                   a.증권번호, a.보험사코드,
                   h.NM_CODE AS 보험사명
            FROM 리스크_보험사VOC민원 a
            LEFT JOIN SY_HRCODE h ON h.CL_CODE='IS01' AND h.CD_CODE=a.보험사코드 AND h.YN_USE='T'
            WHERE a.관련사원코드 = ?
            ORDER BY a.접수일 DESC, a.접수번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }

    /**
     * 첨부파일 — 사원_파일업로드 (SP의 select mode는 이 테이블을 조회).
     * SP: P_사원_첨부파일 @MOD='s'.
     */
    public List<Map<String, Object>> getAttachments(String employeeCode) {
        String sql = """
            SELECT 일련번호, 파일명, 파일경로, 파일사이즈, 구분, 비고
            FROM 사원_파일업로드
            WHERE 사원코드 = ?
            ORDER BY 일련번호 DESC
            """;
        return jdbcTemplate.queryForList(sql, employeeCode);
    }
}
