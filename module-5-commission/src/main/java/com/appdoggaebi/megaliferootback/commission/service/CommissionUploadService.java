package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionContractUploadSORepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.util.IOUtils;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.InputStream;
import java.sql.PreparedStatement;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
public class CommissionUploadService {

    private final TestCommissionContractUploadSORepository repository;
    private final JdbcTemplate jdbcTemplate;

    private static final int BATCH_SIZE = 5000;
    private static final DataFormatter DATA_FORMATTER = new DataFormatter();

    private static final String INSERT_SQL_EXCEPTION =
            "INSERT INTO TEST_Pay_수수료_예외처리2 " +
            "(업적년월, 일련번호, 예외처리구분, 등록사원코드, 엑셀등록여부, " +
            "지사장코드, 수금사원, 지급액, 공제액, 과표여부, 기지급공제여부, 원천세공제여부, " +
            "지급_공제항목, 비고, 해당사원직접반영, 분담금반영여부, 시책여부, " +
            "증권번호, 보험사명, " +
            "본부코드, 지사코드, 지점코드, 센터코드, 팀코드, " +
            "등록일자, 수정일자) " +
            "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)";

    private static final String INSERT_SQL =
            "INSERT INTO TEST_수수료계약업로드_수입 " +
            "(적용월, 수금사원, 수수료직급, 계약일자, 보험사, 증권번호, 상품종류, " +
            "보험료, 환산보험료, 환산2차, 환산3차, 효율성적, " +
            "상품명, 납입방법, 납입기간, 계약상태, 상태변경일자, " +
            "종납회차, 지급구분, 분급회차, 수입수수료, 등록자, 시스템일자) " +
            "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)";

    static {
        // 16MB xlsx (175K rows) 압축 해제 시 ~124MB 내부 버퍼 필요
        IOUtils.setByteArrayMaxOverride(200_000_000);
    }

    /**
     * 엑셀 파일 업로드 → DB 저장 (JdbcTemplate batchUpdate 사용).
     *
     * @param file       엑셀 파일 (.xlsx)
     * @param applyMonth 적용월 (YYYYMM)
     * @param uploadType "신규" = 기존 삭제 후 INSERT, "추가" = DELETE 없이 INSERT
     * @param registrar  등록자 (사원코드)
     * @return 업로드 결과 (성공 건수, 에러 건수, 에러 목록)
     */
    @Transactional
    public Map<String, Object> uploadExcel(MultipartFile file, String applyMonth,
                                           String uploadType, String registrar) {
        Map<String, Object> result = new LinkedHashMap<>();
        List<String> errors = new ArrayList<>();
        int successCount = 0;
        int skipCount = 0;

        long t0 = System.currentTimeMillis();

        try (InputStream is = file.getInputStream();
             Workbook workbook = new XSSFWorkbook(is)) {

            Sheet sheet = workbook.getSheetAt(0);
            int lastRow = sheet.getLastRowNum();

            log.info("[CommissionUpload] 시작: applyMonth={}, uploadType={}, totalRows={}", applyMonth, uploadType, lastRow);

            // SY_HRCODE에서 보험사명→코드 매핑 로드 (엑셀 보험사명을 코드로 변환)
            Map<String, String> insurerNameToCode = loadInsurerNameToCodeMap();
            log.info("[CommissionUpload] 보험사 매핑 로드: {}건", insurerNameToCode.size());

            // 신규 모드: 기존 데이터 삭제
            if ("신규".equals(uploadType)) {
                jdbcTemplate.update("DELETE FROM TEST_수수료계약업로드_수입 WHERE 적용월 = ?", applyMonth);
                log.info("[CommissionUpload] 기존 데이터 삭제 완료: applyMonth={}", applyMonth);
            }

            LocalDateTime now = LocalDateTime.now();
            Timestamp ts = Timestamp.valueOf(now);

            // Row 0 = 헤더, Row 1~ = 데이터 → 배치 처리
            List<Object[]> batch = new ArrayList<>(BATCH_SIZE);

            for (int i = 1; i <= lastRow; i++) {
                Row row = sheet.getRow(i);
                if (row == null) {
                    skipCount++;
                    continue;
                }

                try {
                    Object[] params = parseRowToParams(row, applyMonth, registrar, ts, insurerNameToCode);
                    batch.add(params);
                    successCount++;

                    if (batch.size() >= BATCH_SIZE) {
                        executeBatch(batch);
                        batch.clear();
                        if (successCount % 10000 == 0) {
                            log.info("[CommissionUpload] 진행: {}건 완료", successCount);
                        }
                    }
                } catch (Exception e) {
                    skipCount++;
                    if (errors.size() < 100) {
                        errors.add("행 " + (i + 1) + ": " + e.getMessage());
                    }
                }
            }

            // 남은 건 flush
            if (!batch.isEmpty()) {
                executeBatch(batch);
            }

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[CommissionUpload] 완료: 성공={}, 스킵={}, 소요={}ms", successCount, skipCount, elapsed);

            result.put("result", true);
            result.put("message", String.format("업로드 완료: 성공 %d건, 스킵 %d건 (%dms)", successCount, skipCount, elapsed));
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);

        } catch (Exception e) {
            log.error("[CommissionUpload] 업로드 실패", e);
            result.put("result", false);
            result.put("message", "업로드 실패: " + e.getMessage());
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);
        }

        return result;
    }

    private void executeBatch(List<Object[]> batch) {
        jdbcTemplate.batchUpdate(INSERT_SQL, batch);
    }

    /**
     * 수수료계약업로드_수입 원본 테이블 조회 (SP: P_수수료계약업로드_수입_조회 동일 로직).
     * - 등록자 필터 (SP 필수 조건)
     * - SY_HRCODE INNER JOIN (보험사코드 유효성 + 보험사명)
     * - 사원마스터 LEFT JOIN (사원명)
     * - 전체 결과 반환 (프론트에서 클라이언트 페이지네이션)
     */
    public Map<String, Object> searchProduction(String applyMonth, String employeeCode,
                                                 String policyNumber, String insuranceType,
                                                 String registrar) {
        return searchTable("수수료계약업로드_수입", applyMonth, employeeCode, policyNumber, insuranceType, registrar);
    }

    /**
     * TEST_수수료계약업로드_수입 테이블 조회.
     */
    public Map<String, Object> searchTest(String applyMonth, String employeeCode,
                                           String policyNumber, String insuranceType,
                                           String registrar) {
        return searchTable("TEST_수수료계약업로드_수입", applyMonth, employeeCode, policyNumber, insuranceType, registrar);
    }

    /**
     * SP P_수수료계약업로드_수입_조회와 동일한 조회 로직.
     * - INNER JOIN SY_HRCODE: 보험사코드 유효성 검증 + 보험사명 조회
     * - LEFT JOIN 사원마스터: 사원명 조회
     * - 등록자 필터: SP 필수 조건
     */
    private Map<String, Object> searchTable(String tableName, String applyMonth, String employeeCode,
                                             String policyNumber, String insuranceType,
                                             String registrar) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            // JOIN 절: SY_HRCODE INNER JOIN (보험사코드 유효성 + 보험사명) + 사원마스터 LEFT JOIN (사원명)
            String joinClause = " INNER JOIN SY_HRCODE AS C WITH (NOLOCK) ON A.보험사 = C.CD_CODE AND C.CL_CODE = 'IS01' AND C.CD_CODE <> '*'" +
                    " LEFT OUTER JOIN 사원마스터 AS B WITH (NOLOCK) ON A.수금사원 = B.사원코드 COLLATE Korean_Wansung_CI_AS";

            // WHERE 절 구성
            StringBuilder where = new StringBuilder(" WHERE 1=1");
            List<Object> filterParams = new ArrayList<>();

            if (applyMonth != null && !applyMonth.isBlank()) {
                where.append(" AND A.적용월 = ?");
                filterParams.add(applyMonth.length() > 6 ? applyMonth.substring(0, 6) : applyMonth);
            }
            if (registrar != null && !registrar.isBlank()) {
                where.append(" AND A.등록자 = ?");
                filterParams.add(registrar);
            }
            if (employeeCode != null && !employeeCode.isBlank()) {
                where.append(" AND A.수금사원 = ?");
                filterParams.add(employeeCode);
            }
            if (policyNumber != null && !policyNumber.isBlank()) {
                where.append(" AND A.증권번호 = ?");
                filterParams.add(policyNumber);
            }
            if ("생보".equals(insuranceType)) {
                where.append(" AND C.STR_RELATION2 LIKE 'ISR1%'");
            } else if ("손보".equals(insuranceType)) {
                where.append(" AND C.STR_RELATION2 LIKE 'ISR2%'");
            }

            String fromClause = " FROM " + tableName + " AS A WITH (NOLOCK)" + joinClause;

            // SELECT 절
            String selectCols = "SELECT A.적용월, A.수금사원, B.사원명, A.수수료직급, A.계약일자, " +
                    "A.보험사 AS 보험사코드, C.NM_CODE AS 보험사명, A.증권번호, A.상품종류, " +
                    "A.보험료, A.환산보험료, A.환산2차, A.환산3차, A.효율성적, " +
                    "A.상품명, A.납입방법, A.납입기간, A.계약상태, A.상태변경일자, " +
                    "A.종납회차, A.지급구분, A.분급회차, A.수입수수료, A.등록자";

            String dataSql = selectCols + fromClause + where + " ORDER BY A.수금사원, A.증권번호";

            List<Map<String, Object>> rows = jdbcTemplate.queryForList(dataSql, filterParams.toArray());

            List<Map<String, Object>> result = new ArrayList<>();
            for (Map<String, Object> r : rows) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("applyMonth", r.get("적용월"));
                row.put("employeeCode", r.get("수금사원"));
                row.put("employeeName", r.get("사원명"));
                row.put("commissionPosition", r.get("수수료직급"));
                row.put("contractDate", r.get("계약일자"));
                row.put("insuranceCompanyCode", r.get("보험사코드"));
                row.put("insuranceCompanyName", r.get("보험사명"));
                row.put("policyNumber", r.get("증권번호"));
                row.put("productType", r.get("상품종류"));
                row.put("premium", r.get("보험료"));
                row.put("convertedPremium", r.get("환산보험료"));
                row.put("convertedPremium2", r.get("환산2차"));
                row.put("convertedPremium3", r.get("환산3차"));
                row.put("efficiency", r.get("효율성적"));
                row.put("productName", r.get("상품명"));
                row.put("paymentMethod", r.get("납입방법"));
                row.put("paymentDuration", r.get("납입기간"));
                row.put("contractStatus", r.get("계약상태"));
                row.put("statusChangeDate", r.get("상태변경일자"));
                row.put("lastInstallment", r.get("종납회차"));
                row.put("paymentType", r.get("지급구분"));
                row.put("installment2", r.get("분급회차"));
                row.put("refundCommission", r.get("수입수수료"));
                row.put("registrar", r.get("등록자"));
                result.add(row);
            }

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", result);
            response.put("totalElements", result.size());
        } catch (Exception e) {
            log.error("[CommissionUpload] {} 조회 실패", tableName, e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    /**
     * 예외처리 엑셀 업로드 → TEST_Pay_수수료_예외처리2 저장 (JdbcTemplate batchUpdate).
     *
     * @param file          엑셀 파일 (.xlsx)
     * @param applyMonth    업적년월 (YYYYMM)
     * @param uploadType    "신규" = 기존 삭제 후 INSERT, "추가" = DELETE 없이 INSERT
     * @param exceptionType 예외처리구분 ("수입" 또는 "지급")
     * @param registrar     등록사원코드
     * @return 업로드 결과 (성공 건수, 에러 건수, 에러 목록)
     */
    @Transactional
    public Map<String, Object> uploadExceptionExcel(MultipartFile file, String applyMonth,
                                                     String uploadType, String exceptionType,
                                                     String registrar) {
        Map<String, Object> result = new LinkedHashMap<>();
        List<String> errors = new ArrayList<>();
        int successCount = 0;
        int skipCount = 0;

        long t0 = System.currentTimeMillis();

        try (InputStream is = file.getInputStream();
             Workbook workbook = new XSSFWorkbook(is)) {

            Sheet sheet = workbook.getSheetAt(0);
            int lastRow = sheet.getLastRowNum();

            log.info("[ExceptionUpload] 시작: applyMonth={}, uploadType={}, exceptionType={}, totalRows={}",
                    applyMonth, uploadType, exceptionType, lastRow);

            // 신규 모드: 해당 업적년월+예외처리구분 기존 데이터 삭제
            if ("신규".equals(uploadType)) {
                jdbcTemplate.update(
                        "DELETE FROM TEST_Pay_수수료_예외처리2 WHERE 업적년월 = ? AND 예외처리구분 = ?",
                        applyMonth, exceptionType);
                log.info("[ExceptionUpload] 기존 데이터 삭제 완료: applyMonth={}, exceptionType={}", applyMonth, exceptionType);
            }

            LocalDateTime now = LocalDateTime.now();
            Timestamp ts = Timestamp.valueOf(now);

            // Row 0 = 헤더, Row 1~ = 데이터
            List<Object[]> batch = new ArrayList<>(BATCH_SIZE);

            for (int i = 1; i <= lastRow; i++) {
                Row row = sheet.getRow(i);
                if (row == null) {
                    skipCount++;
                    continue;
                }

                try {
                    Object[] params = parseExceptionRowToParams(row, applyMonth, exceptionType, registrar, ts);
                    batch.add(params);
                    successCount++;

                    if (batch.size() >= BATCH_SIZE) {
                        executeExceptionBatch(batch);
                        batch.clear();
                        if (successCount % 10000 == 0) {
                            log.info("[ExceptionUpload] 진행: {}건 완료", successCount);
                        }
                    }
                } catch (Exception e) {
                    skipCount++;
                    if (errors.size() < 100) {
                        errors.add("행 " + (i + 1) + ": " + e.getMessage());
                    }
                }
            }

            // 남은 건 flush
            if (!batch.isEmpty()) {
                executeExceptionBatch(batch);
            }

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[ExceptionUpload] 완료: 성공={}, 스킵={}, 소요={}ms", successCount, skipCount, elapsed);

            result.put("result", true);
            result.put("message", String.format("업로드 완료: 성공 %d건, 스킵 %d건 (%dms)", successCount, skipCount, elapsed));
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);

        } catch (Exception e) {
            log.error("[ExceptionUpload] 업로드 실패", e);
            result.put("result", false);
            result.put("message", "업로드 실패: " + e.getMessage());
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);
        }

        return result;
    }

    private void executeExceptionBatch(List<Object[]> batch) {
        jdbcTemplate.batchUpdate(INSERT_SQL_EXCEPTION, batch);
    }

    /**
     * TEST_Pay_수수료_예외처리2 테이블 조회 (JdbcTemplate).
     */
    public Map<String, Object> searchExceptionTest(String applyMonth, String employeeCode,
                                                    String exceptionType, String paymentDeductionItem) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            StringBuilder sql = new StringBuilder(
                    "SELECT 업적년월, 일련번호, 예외처리구분, 등록사원코드, 엑셀등록여부, " +
                    "지사장코드, 수금사원, 지급액, 공제액, 과표여부, 기지급공제여부, 원천세공제여부, " +
                    "지급_공제항목, 비고, 해당사원직접반영, 분담금반영여부, 시책여부, " +
                    "증권번호, 보험사명, " +
                    "본부코드, 지사코드, 지점코드, 센터코드, 팀코드, " +
                    "등록일자, 수정일자 " +
                    "FROM TEST_Pay_수수료_예외처리2 WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if (applyMonth != null && !applyMonth.isBlank()) {
                sql.append(" AND 업적년월 = ?");
                params.add(applyMonth);
            }
            if (employeeCode != null && !employeeCode.isBlank()) {
                sql.append(" AND 수금사원 = ?");
                params.add(employeeCode);
            }
            if (exceptionType != null && !exceptionType.isBlank()) {
                sql.append(" AND 예외처리구분 = ?");
                params.add(exceptionType);
            }
            if (paymentDeductionItem != null && !paymentDeductionItem.isBlank()) {
                sql.append(" AND 지급_공제항목 = ?");
                params.add(paymentDeductionItem);
            }

            List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), params.toArray());

            List<Map<String, Object>> resultList = new ArrayList<>();
            for (Map<String, Object> r : rows) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("performanceMonth", r.get("업적년월"));
                row.put("serialNumber", r.get("일련번호"));
                row.put("exceptionType", r.get("예외처리구분"));
                row.put("registerEmployeeCode", r.get("등록사원코드"));
                row.put("excelRegistrationYn", r.get("엑셀등록여부"));
                row.put("branchManagerCode", r.get("지사장코드"));
                row.put("collectionEmployee", r.get("수금사원"));
                row.put("paymentAmount", r.get("지급액"));
                row.put("deductionAmount", r.get("공제액"));
                row.put("taxBaseYn", r.get("과표여부"));
                row.put("previousPaymentDeductionYn", r.get("기지급공제여부"));
                row.put("withholdingTaxDeductionYn", r.get("원천세공제여부"));
                row.put("paymentDeductionItem", r.get("지급_공제항목"));
                row.put("remarks", r.get("비고"));
                row.put("directReflection", r.get("해당사원직접반영"));
                row.put("contributionReflectionYn", r.get("분담금반영여부"));
                row.put("policyYn", r.get("시책여부"));
                row.put("policyNumber", r.get("증권번호"));
                row.put("insuranceCompanyName", r.get("보험사명"));
                row.put("headquartersCode", r.get("본부코드"));
                row.put("branchCode", r.get("지사코드"));
                row.put("subBranchCode", r.get("지점코드"));
                row.put("centerCode", r.get("센터코드"));
                row.put("teamCode", r.get("팀코드"));
                row.put("registerDate", r.get("등록일자"));
                row.put("modifyDate", r.get("수정일자"));
                resultList.add(row);
            }

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", resultList);
            response.put("totalElements", resultList.size());
        } catch (Exception e) {
            log.error("[ExceptionUpload] TEST 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    /**
     * 수수료집계 실행 (P_지급수수료계산_통합 SP 호출).
     * SP가 운영 테이블(수수료상세_사원, 수수료집계_사원)에 기록한 뒤,
     * 해당 월도+본부코드 결과를 TEST 테이블로 복사한다.
     *
     * @param closingDate      마감일자 (YYYYMM 또는 YYYYMMDD — SP가 말일자로 보정)
     * @param headquartersCode 본부코드 (사업단, 예: 0000000010=메가라이프)
     * @param registrar        등록사원코드
     * @return 결과 (상세 건수, 집계 건수, 소요 시간)
     */
    public Map<String, Object> executeCommissionCalculation(String closingDate,
                                                             String headquartersCode,
                                                             String registrar) {
        Map<String, Object> result = new LinkedHashMap<>();
        long t0 = System.currentTimeMillis();

        try {
            // 마감일자 보정: YYYYMM → YYYYMM01 (SP 내부에서 말일자로 재보정)
            String effectiveDate = closingDate;
            if (effectiveDate.length() == 6) {
                effectiveDate = effectiveDate + "01";
            }
            String yyyymm = effectiveDate.substring(0, 6);

            log.info("[CommissionCalc] SP 호출 시작: closingDate={}, hqCode={}, registrar={}",
                    effectiveDate, headquartersCode, registrar);

            // 1. TEST 테이블 해당 월도 기존 데이터 삭제
            jdbcTemplate.update("DELETE FROM TEST_수수료상세_사원 WHERE 업적년월 = ?", yyyymm);
            jdbcTemplate.update("DELETE FROM TEST_수수료집계_사원 WHERE 업적년월 = ?", yyyymm);

            // 2. TEST SP 호출 (검증 없음, COLLATE 수정, TEST 테이블에 직접 기록)
            long spStart = System.currentTimeMillis();
            jdbcTemplate.update("EXEC TEST_P_지급수수료계산_통합 ?, ?, ?, ''",
                    effectiveDate, headquartersCode, registrar);
            long spElapsed = System.currentTimeMillis() - spStart;
            log.info("[CommissionCalc] TEST SP 완료: {}ms", spElapsed);

            // 3. TEST 테이블 결과 건수 확인
            int detailCount = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TEST_수수료상세_사원 WHERE 업적년월 = ?",
                    Integer.class, yyyymm);
            int summaryCount = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TEST_수수료집계_사원 WHERE 업적년월 = ?",
                    Integer.class, yyyymm);

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[CommissionCalc] 완료: 상세={}건, 집계={}건, SP={}ms, 총={}ms",
                    detailCount, summaryCount, spElapsed, elapsed);

            result.put("result", true);
            result.put("message", String.format("수수료집계 완료: 상세 %d건, 집계 %d건 (SP %dms, 총 %dms)",
                    detailCount, summaryCount, spElapsed, elapsed));
            result.put("detailCount", detailCount);
            result.put("summaryCount", summaryCount);
            result.put("spElapsedMs", spElapsed);
            result.put("totalElapsedMs", elapsed);

        } catch (Exception e) {
            long elapsed = System.currentTimeMillis() - t0;
            log.error("[CommissionCalc] SP 실행 실패 ({}ms)", elapsed, e);
            result.put("result", false);
            result.put("message", "수수료집계 실패: " + e.getMessage());
            result.put("totalElapsedMs", elapsed);
        }

        return result;
    }

    /**
     * TEST_수수료상세_사원 조회.
     */
    public Map<String, Object> searchCommissionDetailTest(String performanceMonth,
                                                           String employeeCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            StringBuilder sql = new StringBuilder(
                    "SELECT TOP 5000 * FROM TEST_수수료상세_사원 WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if (performanceMonth != null && !performanceMonth.isBlank()) {
                sql.append(" AND 업적년월 = ?");
                params.add(performanceMonth);
            }
            if (employeeCode != null && !employeeCode.isBlank()) {
                sql.append(" AND 사원코드 = ?");
                params.add(employeeCode);
            }
            sql.append(" ORDER BY 사원코드, 수수료명");

            List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), params.toArray());
            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("[CommissionCalc] 상세 TEST 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    /**
     * TEST_수수료집계_사원 조회 (camelCase 매핑 + 사원명 enrichment).
     */
    public Map<String, Object> searchCommissionSummaryTest(String performanceMonth,
                                                            String employeeCode,
                                                            String storeCode,
                                                            String activeOnly) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            StringBuilder sql = new StringBuilder(
                    "SELECT t.*, e.사원명, e.재직구분 " +
                    "FROM TEST_수수료집계_사원 t " +
                    "LEFT JOIN 사원마스터 e ON t.사원코드 = e.사원코드 COLLATE Korean_Wansung_CI_AS " +
                    "WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if (performanceMonth != null && !performanceMonth.isBlank()) {
                sql.append(" AND t.업적년월 = ?");
                params.add(performanceMonth);
            }
            if (employeeCode != null && !employeeCode.isBlank()) {
                sql.append(" AND t.사원코드 = ?");
                params.add(employeeCode);
            }
            if (storeCode != null && !storeCode.isBlank()) {
                sql.append(" AND t.본부코드 = ?");
                params.add(storeCode);
            }
            if ("Y".equals(activeOnly)) {
                sql.append(" AND (e.재직구분 IS NULL OR e.재직구분 IN ('001','100'))");
            }
            sql.append(" ORDER BY t.사원코드");

            List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), params.toArray());

            List<Map<String, Object>> result = new ArrayList<>();
            for (Map<String, Object> r : rows) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("performanceMonth", r.get("업적년월"));
                row.put("employeeCode", r.get("사원코드"));
                row.put("employeeName", r.get("사원명"));
                row.put("employmentStatus", mapEmploymentStatus(r.get("재직구분")));
                row.put("headquartersCode", r.get("본부코드"));
                row.put("branchCode", r.get("지사코드"));
                row.put("subBranchCode", r.get("지점코드"));
                row.put("centerCode", r.get("센터코드"));
                row.put("teamCode", r.get("팀코드"));
                row.put("paymentType", r.get("지급구분"));
                row.put("newContractCount", r.get("신계약건수"));
                row.put("newContractPremium", r.get("신계약보험료"));
                row.put("maintenanceContractCount", r.get("유지계약건수"));
                row.put("maintenanceContractPremium", r.get("유지계약보험료"));
                row.put("cancellationCount", r.get("해약건수"));
                row.put("paidCommission", r.get("지급수수료"));
                row.put("refundCommission", r.get("환수수수료"));
                row.put("preTaxPayment", r.get("세전지급액"));
                row.put("incomeTax", r.get("소득세"));
                row.put("residentTax", r.get("주민세"));
                row.put("afterTaxPayment", r.get("세후지급액"));
                row.put("otherPaymentAfterTax", r.get("기타지급세후"));
                row.put("otherDeductionAfterTax", r.get("기타공제세후"));
                row.put("holdPayment", r.get("지급보류액"));
                row.put("heldPayment", r.get("보류지급액"));
                row.put("actualPayment", r.get("실지급액"));
                row.put("previousMonthUnrecoveredBalance", r.get("전월미환수잔액"));
                row.put("currentMonthRefundAmount", r.get("당월환수금액"));
                row.put("currentMonthUnrecoveredBalance", r.get("당월미환수잔액"));
                result.add(row);
            }

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", result);
            response.put("totalElements", result.size());
        } catch (Exception e) {
            log.error("[CommissionCalc] 집계 TEST 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    /**
     * 수수료 파이프라인 TEST 테이블 전체 초기화 (TRUNCATE).
     */
    @Transactional
    public Map<String, Object> clearAllTestTables() {
        Map<String, Object> response = new LinkedHashMap<>();
        String[] tables = {
                "TEST_수수료계약업로드_수입",
                "TEST_Pay_수수료_예외처리2",
                "TEST_수수료상세_사원",
                "TEST_수수료집계_사원",
                "TEST_Pay_증권번호별수수료",
                "TEST_미환수마스터",
                "TEST_수수료기유지지급액업로드",
                "TEST_수수료적립",
        };
        try {
            Map<String, Integer> counts = new LinkedHashMap<>();
            for (String table : tables) {
                int count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM " + table, Integer.class);
                counts.put(table, count);
                jdbcTemplate.execute("TRUNCATE TABLE " + table);
            }
            response.put("result", true);
            response.put("message", "TEST 테이블 초기화 완료");
            response.put("deletedCounts", counts);
        } catch (Exception e) {
            log.error("[CommissionUpload] TEST 테이블 초기화 실패", e);
            response.put("result", false);
            response.put("message", "초기화 실패: " + e.getMessage());
        }
        return response;
    }

    private String mapEmploymentStatus(Object val) {
        if (val == null) return "";
        String s = val.toString();
        if ("001".equals(s) || "100".equals(s)) return "재직";
        if ("002".equals(s) || "300".equals(s)) return "퇴직";
        return s;
    }

    /**
     * Excel Row → Object[] (INSERT_SQL_EXCEPTION 순서에 매핑).
     * Col A(0)=수금사원코드, B(1)=수금사원명(무시), C(2)=사업단장코드, D(3)=사업단장명(무시),
     * E(4)=지급액, F(5)=공제액, G(6)=과표여부, H(7)=기지급/공제여부, I(8)=원천세공제여부,
     * J(9)=지급공제항목, K(10)=비고, L(11)=해당사원직접반영, M(12)=분담금반영여부,
     * N(13)=시책여부, O(14)=증권번호, P(15)=보험사명
     */
    private Object[] parseExceptionRowToParams(Row row, String applyMonth,
                                                String exceptionType, String registrar,
                                                Timestamp ts) {
        return new Object[]{
                applyMonth,                       // 업적년월
                0L,                               // 일련번호 (기본 0)
                exceptionType,                    // 예외처리구분
                registrar,                        // 등록사원코드
                "Y",                              // 엑셀등록여부
                getCellString(row, 2),            // 지사장코드 (Col C)
                getCellString(row, 0),            // 수금사원 (Col A)
                getCellLong(row, 4),              // 지급액 (Col E)
                getCellLong(row, 5),              // 공제액 (Col F)
                getCellString(row, 6),            // 과표여부 (Col G)
                getCellString(row, 7),            // 기지급공제여부 (Col H)
                getCellString(row, 8),            // 원천세공제여부 (Col I)
                getCellString(row, 9),            // 지급_공제항목 (Col J)
                getCellString(row, 10),           // 비고 (Col K)
                getCellString(row, 11),           // 해당사원직접반영 (Col L)
                getCellString(row, 12),           // 분담금반영여부 (Col M)
                getCellString(row, 13),           // 시책여부 (Col N)
                getCellString(row, 14),           // 증권번호 (Col O)
                getCellString(row, 15),           // 보험사명 (Col P)
                null,                             // 본부코드 (빈값)
                null,                             // 지사코드 (빈값)
                null,                             // 지점코드 (빈값)
                null,                             // 센터코드 (빈값)
                null,                             // 팀코드 (빈값)
                ts,                               // 등록일자
                ts,                               // 수정일자
        };
    }

    /**
     * SY_HRCODE에서 보험사명→코드 매핑 로드.
     * 엑셀에 "메리츠화재" → "ISR205" 변환용.
     */
    private Map<String, String> loadInsurerNameToCodeMap() {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT CD_CODE, NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS01' AND CD_CODE <> '*' AND CD_CODE LIKE 'ISR%'");
        Map<String, String> map = new HashMap<>();
        for (Map<String, Object> r : rows) {
            String code = (String) r.get("CD_CODE");
            String name = (String) r.get("NM_CODE");
            if (name != null && code != null) {
                map.put(name.trim(), code.trim());
            }
        }
        return map;
    }

    /**
     * Excel Row → Object[] 파라미터 배열 (INSERT_SQL 순서에 매핑).
     * Col 0~20 = DB 대응 (Col 1=사원명은 무시), Col 21~24 = 무시
     * 보험사: 엑셀 값이 한글 이름이면 SY_HRCODE 매핑으로 코드 변환
     */
    private Object[] parseRowToParams(Row row, String applyMonth,
                                       String registrar, Timestamp ts,
                                       Map<String, String> insurerNameToCode) {
        String rawInsurer = getCellString(row, 4);
        // 이미 코드(ISR로 시작)면 그대로, 한글 이름이면 코드로 변환
        String insurerCode = rawInsurer;
        if (rawInsurer != null && !rawInsurer.startsWith("ISR")) {
            String mapped = insurerNameToCode.get(rawInsurer.trim());
            if (mapped != null) {
                insurerCode = mapped;
            }
        }

        return new Object[]{
                applyMonth,                       // 적용월
                getCellString(row, 0),            // 수금사원 (사원코드)
                getCellString(row, 2),            // 수수료직급
                getCellString(row, 3),            // 계약일자
                insurerCode,                      // 보험사 (코드로 변환)
                getCellString(row, 5),            // 증권번호
                getCellString(row, 6),            // 상품종류
                getCellLong(row, 7),              // 보험료
                getCellLong(row, 8),              // 환산보험료
                getCellLong(row, 9),              // 환산2차
                getCellLong(row, 10),             // 환산3차
                getCellLong(row, 11),             // 효율성적
                getCellString(row, 12),           // 상품명
                getCellString(row, 13),           // 납입방법
                getCellString(row, 14),           // 납입기간
                getCellString(row, 15),           // 계약상태
                getCellString(row, 16),           // 상태변경일자
                getCellInteger(row, 17),          // 종납회차
                getCellString(row, 18),           // 지급구분
                getCellInteger(row, 19),          // 분급회차
                getCellInteger(row, 20),          // 수입수수료
                registrar,                        // 등록자
                ts,                               // 시스템일자
        };
    }

    private String getCellString(Row row, int col) {
        Cell cell = row.getCell(col);
        if (cell == null) return null;

        switch (cell.getCellType()) {
            case STRING:
                String val = cell.getStringCellValue();
                return (val != null && !val.isBlank()) ? val.trim() : null;
            case NUMERIC:
                if (DateUtil.isCellDateFormatted(cell)) {
                    // 날짜 → 문자열 (yyyyMMdd)
                    return DATA_FORMATTER.formatCellValue(cell);
                }
                // 숫자 → 정수 문자열 (소수점 제거)
                double d = cell.getNumericCellValue();
                if (d == Math.floor(d) && !Double.isInfinite(d)) {
                    return String.valueOf((long) d);
                }
                return String.valueOf(d);
            case BOOLEAN:
                return String.valueOf(cell.getBooleanCellValue());
            case FORMULA:
                try {
                    return cell.getStringCellValue();
                } catch (Exception e) {
                    try {
                        double fv = cell.getNumericCellValue();
                        if (fv == Math.floor(fv) && !Double.isInfinite(fv)) {
                            return String.valueOf((long) fv);
                        }
                        return String.valueOf(fv);
                    } catch (Exception e2) {
                        return DATA_FORMATTER.formatCellValue(cell);
                    }
                }
            default:
                return null;
        }
    }

    private Long getCellLong(Row row, int col) {
        Cell cell = row.getCell(col);
        if (cell == null) return null;

        switch (cell.getCellType()) {
            case NUMERIC:
                return (long) cell.getNumericCellValue();
            case STRING:
                String s = cell.getStringCellValue();
                if (s == null || s.isBlank()) return null;
                try {
                    return Long.parseLong(s.trim().replace(",", ""));
                } catch (NumberFormatException e) {
                    return null;
                }
            case FORMULA:
                try {
                    return (long) cell.getNumericCellValue();
                } catch (Exception e) {
                    return null;
                }
            default:
                return null;
        }
    }

    private Integer getCellInteger(Row row, int col) {
        Long val = getCellLong(row, col);
        return val != null ? val.intValue() : null;
    }
}
