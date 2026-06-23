package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.common.service.UploadProgressStore;
import com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionGMaintenancePaymentOUpload;
import com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionGMaintenancePaymentOUploadRepository;
import com.microsoft.sqlserver.jdbc.ISQLServerBulkData;
import com.microsoft.sqlserver.jdbc.SQLServerBulkCopy;
import com.microsoft.sqlserver.jdbc.SQLServerBulkCopyOptions;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.util.IOUtils;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import javax.sql.DataSource;
import java.io.InputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class CommissionUploadService {

    private final JdbcTemplate jdbcTemplate;
    private final DataSource dataSource;
    private final UploadProgressStore uploadProgressStore;
    private final TestCommissionGMaintenancePaymentOUploadRepository maintenanceUploadRepository;
    private final com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionGMaintenancePaymentOUploadSichaekRepository sichaekUploadRepository;
    private final com.appdoggaebi.megaliferootback.commission.repository.SichaekUploadQdslRepository sichaekUploadQdslRepository;
    private final com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService closingDataCacheService;

    private static final int BATCH_SIZE = 5000;
    private static final DataFormatter DATA_FORMATTER = new DataFormatter();

    private static final String INSERT_SQL =
            "INSERT INTO TEST_수수료계약업로드_수입 " +
            "(적용월, 수금사원, 수수료직급, 계약일자, 보험사, 증권번호, 상품종류, " +
            "보험료, 환산보험료, 환산2차, 환산3차, 효율성적, " +
            "상품명, 납입방법, 납입기간, 계약상태, 상태변경일자, " +
            "종납회차, 지급구분, 분급회차, 수입수수료, 등록자, 시스템일자) " +
            "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)";

    private static final String INSERT_SQL_EXCEPTION =
            "INSERT INTO TEST_Pay_수수료_예외처리2 " +
            "(업적년월, 일련번호, 예외처리구분, 등록사원코드, 엑셀등록여부, " +
            "지사장코드, 수금사원, 지급액, 공제액, 과표여부, 기지급공제여부, 원천세공제여부, " +
            "지급_공제항목, 비고, 해당사원직접반영, 분담금반영여부, 시책여부, " +
            "증권번호, 보험사명, " +
            "본부코드, 지사코드, 지점코드, 센터코드, 팀코드, " +
            "등록일자, 수정일자) " +
            "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)";

    private static final String EXEC_EXCEPTION_SP =
            "EXEC TEST_P_수수료_예외처리_upload2 ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?";

    private static final String EXEC_MAINTENANCE_SP =
            "EXEC TEST_P_수수료기유지금액Upload_MCB ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?";

    static {
        IOUtils.setByteArrayMaxOverride(200_000_000);
    }

    // ═══════════════════════════════════════════════════════════════
    //  1. 계약건별현황 업로드 (batch INSERT)
    // ═══════════════════════════════════════════════════════════════

    public Map<String, Object> uploadExcel(MultipartFile file, String applyMonth,
                                           String uploadType, String registrar,
                                           String uploadId) {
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

            if (uploadId != null) {
                uploadProgressStore.start(uploadId, lastRow);
            }

            // SY_HRCODE에서 보험사명→코드 매핑 로드
            Map<String, String> insurerNameToCode = loadInsurerNameToCodeMap();
            log.info("[CommissionUpload] 보험사 매핑 로드: {}건", insurerNameToCode.size());

            // 신규 모드: 기존 데이터 삭제
            if ("신규".equals(uploadType)) {
                jdbcTemplate.update("DELETE FROM TEST_수수료계약업로드_수입 WHERE 적용월 = ?", applyMonth);
                log.info("[CommissionUpload] 기존 데이터 삭제 완료: applyMonth={}", applyMonth);
            }

            LocalDateTime now = LocalDateTime.now();
            Timestamp ts = Timestamp.valueOf(now);

            // ── Phase 1: 전체 파싱 (메모리에 모든 행 적재) ──
            long parseStart = System.currentTimeMillis();
            List<Object[]> allRows = new ArrayList<>(lastRow);

            for (int i = 1; i <= lastRow; i++) {
                Row row = sheet.getRow(i);
                if (row == null) {
                    skipCount++;
                    continue;
                }

                try {
                    Object[] params = parseRowToParams(row, applyMonth, registrar, ts, insurerNameToCode);
                    allRows.add(params);
                    successCount++;
                } catch (Exception e) {
                    skipCount++;
                    if (errors.size() < 100) {
                        errors.add("행 " + (i + 1) + ": " + e.getMessage());
                    }
                }

                // 진행률 업데이트 (1000건마다)
                if (uploadId != null && i % 1000 == 0) {
                    uploadProgressStore.update(uploadId, i);
                }
            }
            long parseElapsed = System.currentTimeMillis() - parseStart;
            log.info("[CommissionUpload] 파싱 완료: {}건, {}ms", allRows.size(), parseElapsed);

            // ── Phase 2: SQLServerBulkCopy (진짜 bulk 프로토콜) ──
            long insertStart = System.currentTimeMillis();
            bulkInsertContractUpload(allRows, uploadId);
            long insertElapsed = System.currentTimeMillis() - insertStart;
            log.info("[CommissionUpload] BulkCopy INSERT 완료: {}건, {}ms", allRows.size(), insertElapsed);

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[CommissionUpload] 총 완료: 성공={}, 스킵={}, 파싱={}ms, INSERT={}ms, 총={}ms",
                    successCount, skipCount, parseElapsed, insertElapsed, elapsed);

            result.put("result", true);
            result.put("message", String.format("업로드 완료: 성공 %d건, 스킵 %d건 (파싱 %dms + INSERT %dms = 총 %dms)",
                    successCount, skipCount, parseElapsed, insertElapsed, elapsed));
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
        } finally {
            if (uploadId != null) {
                uploadProgressStore.remove(uploadId);
            }
        }

        return result;
    }

    private void executeBatch(List<Object[]> batch) {
        jdbcTemplate.batchUpdate(INSERT_SQL, batch);
    }

    private void executeBatch(String sql, List<Object[]> batch) {
        jdbcTemplate.batchUpdate(sql, batch);
    }

    /**
     * SQLServerBulkCopy를 사용한 진짜 bulk insert.
     * JdbcTemplate.batchUpdate와 달리 TDS bulk insert 프로토콜을 사용하여 수십 배 빠름.
     */
    private void bulkInsertContractUpload(List<Object[]> allRows, String uploadId) throws Exception {
        // 시스템일자(마지막 컬럼)는 BulkCopy에서 제외 → INSERT 후 일괄 UPDATE
        String[] colNames = {
                "적용월", "수금사원", "수수료직급", "계약일자", "보험사", "증권번호", "상품종류",
                "보험료", "환산보험료", "환산2차", "환산3차", "효율성적",
                "상품명", "납입방법", "납입기간", "계약상태", "상태변경일자",
                "종납회차", "지급구분", "분급회차", "수입수수료", "등록자"
        };
        int[] colTypes = {
                java.sql.Types.VARCHAR,    // 적용월
                java.sql.Types.VARCHAR,    // 수금사원
                java.sql.Types.VARCHAR,    // 수수료직급
                java.sql.Types.VARCHAR,    // 계약일자
                java.sql.Types.VARCHAR,    // 보험사
                java.sql.Types.VARCHAR,    // 증권번호
                java.sql.Types.VARCHAR,    // 상품종류
                java.sql.Types.DECIMAL,    // 보험료 (numeric(18,0))
                java.sql.Types.DECIMAL,    // 환산보험료
                java.sql.Types.DECIMAL,    // 환산2차
                java.sql.Types.DECIMAL,    // 환산3차
                java.sql.Types.DECIMAL,    // 효율성적
                java.sql.Types.VARCHAR,    // 상품명
                java.sql.Types.VARCHAR,    // 납입방법
                java.sql.Types.VARCHAR,    // 납입기간
                java.sql.Types.VARCHAR,    // 계약상태
                java.sql.Types.VARCHAR,    // 상태변경일자
                java.sql.Types.INTEGER,    // 종납회차
                java.sql.Types.VARCHAR,    // 지급구분
                java.sql.Types.INTEGER,    // 분급회차
                java.sql.Types.INTEGER,    // 수입수수료
                java.sql.Types.VARCHAR,    // 등록자
        };
        // varchar 컬럼의 최대 길이 (DB 스키마와 일치)
        int[] colPrecision = {
                6,    // 적용월 varchar(6)
                15,   // 수금사원 varchar(15)
                20,   // 수수료직급 varchar(20)
                10,   // 계약일자 varchar(10)
                50,   // 보험사 varchar(50)
                50,   // 증권번호 varchar(50)
                30,   // 상품종류 varchar(30)
                18,   // 보험료 numeric(18,0)
                18,   // 환산보험료 numeric(18,0)
                18,   // 환산2차 numeric(18,0)
                18,   // 환산3차 numeric(18,0)
                18,   // 효율성적 numeric(18,0)
                250,  // 상품명 varchar(250)
                20,   // 납입방법 varchar(20)
                10,   // 납입기간 varchar(10)
                10,   // 계약상태 varchar(10)
                8,    // 상태변경일자 varchar(8)
                10,   // 종납회차 int
                10,   // 지급구분 varchar(10)
                10,   // 분급회차 int
                10,   // 수입수수료 int
                15,   // 등록자 varchar(15)
        };
        final int DATA_COL_COUNT = colNames.length; // 22 (시스템일자 제외)

        try (Connection conn = dataSource.getConnection()) {
            com.microsoft.sqlserver.jdbc.SQLServerConnection sqlConn =
                    conn.unwrap(com.microsoft.sqlserver.jdbc.SQLServerConnection.class);

            SQLServerBulkCopyOptions options = new SQLServerBulkCopyOptions();
            options.setBatchSize(BATCH_SIZE);

            try (SQLServerBulkCopy bulkCopy = new SQLServerBulkCopy(sqlConn)) {
                bulkCopy.setDestinationTableName("TEST_수수료계약업로드_수입");
                bulkCopy.setBulkCopyOptions(options);

                for (int i = 0; i < colNames.length; i++) {
                    bulkCopy.addColumnMapping(i + 1, colNames[i]);
                }

                ISQLServerBulkData bulkData = new ISQLServerBulkData() {
                    private int currentRow = -1;

                    @Override
                    public Set<Integer> getColumnOrdinals() {
                        Set<Integer> ordinals = new LinkedHashSet<>();
                        for (int i = 1; i <= DATA_COL_COUNT; i++) ordinals.add(i);
                        return ordinals;
                    }

                    @Override public String getColumnName(int column) { return colNames[column - 1]; }
                    @Override public int getColumnType(int column) { return colTypes[column - 1]; }

                    @Override
                    public int getPrecision(int column) {
                        return colPrecision[column - 1];
                    }

                    @Override public int getScale(int column) { return 0; }

                    @Override
                    public boolean next() {
                        currentRow++;
                        return currentRow < allRows.size();
                    }

                    @Override
                    public Object[] getRowData() {
                        Object[] raw = allRows.get(currentRow);
                        Object[] result = new Object[DATA_COL_COUNT];
                        for (int i = 0; i < DATA_COL_COUNT; i++) {
                            if (raw[i] == null) {
                                result[i] = null;
                            } else if (raw[i] instanceof Long) {
                                result[i] = BigDecimal.valueOf((Long) raw[i]);
                            } else if (raw[i] instanceof String && colTypes[i] == java.sql.Types.VARCHAR) {
                                // varchar 길이 초과 방지 (한글=2바이트)
                                result[i] = truncVarchar((String) raw[i], colPrecision[i]);
                            } else {
                                result[i] = raw[i];
                            }
                        }
                        return result;
                    }
                };

                bulkCopy.writeToServer(bulkData);
            }

            // 시스템일자 일괄 UPDATE
            try (var stmt = conn.createStatement()) {
                stmt.executeUpdate(
                        "UPDATE TEST_수수료계약업로드_수입 SET 시스템일자 = GETDATE() WHERE 시스템일자 IS NULL");
            }
            log.info("[CommissionUpload] BulkCopy + 시스템일자 UPDATE 완료: {}건", allRows.size());
        }
    }

    // ═══════════════════════════════════════════════════════════════
    //  2. 예외처리 업로드 (SP per row)
    // ═══════════════════════════════════════════════════════════════

    public Map<String, Object> uploadExceptionExcel(MultipartFile file, String applyMonth,
                                                     String uploadType, String exceptionType,
                                                     String registrar) {
        Map<String, Object> result = new LinkedHashMap<>();
        List<String> errors = new ArrayList<>();
        int successCount = 0;
        int skipCount = 0;
        long t0 = System.currentTimeMillis();
        String reg = (registrar != null && !registrar.isBlank()) ? registrar : "M432164";

        try (InputStream is = file.getInputStream();
             Workbook workbook = new XSSFWorkbook(is)) {

            Sheet sheet = workbook.getSheetAt(0);
            int lastRow = sheet.getLastRowNum();

            log.info("[ExceptionUpload] 시작: applyMonth={}, exceptionType={}, rows={}",
                    applyMonth, exceptionType, lastRow);

            if ("신규".equals(uploadType)) {
                jdbcTemplate.update(
                        "DELETE FROM TEST_Pay_수수료_예외처리2 WHERE 업적년월 = ? AND 예외처리구분 = ?",
                        applyMonth, exceptionType);
            }

            // SP와 동일 로직: 등록자의 사업단코드 조회
            String 본부코드 = "";
            try {
                본부코드 = jdbcTemplate.queryForObject(
                        "SELECT ISNULL(사업단,'') FROM 사원마스터V (NOLOCK) WHERE 사원코드 = ?",
                        String.class, reg);
            } catch (Exception e) {
                log.warn("[ExceptionUpload] 등록자 사업단 조회 실패: {}", reg);
            }

            // 보험사명→보험사코드 매핑 로드
            Map<String, String> insurerNameToCode = loadInsurerNameToCodeMap();

            // 사원코드→조직정보 일괄 로드 (사원마스터V 1회 조회)
            Map<String, String[]> empOrgCache = loadEmployeeOrgMap();
            log.info("[ExceptionUpload] 사원 조직정보 캐시 로드: {}명", empOrgCache.size());

            // ── Phase 1: 전체 파싱 ──
            long parseStart = System.currentTimeMillis();
            List<Object[]> allRows = new ArrayList<>(lastRow);

            for (int i = 1; i <= lastRow; i++) {
                Row row = sheet.getRow(i);
                if (row == null) { skipCount++; continue; }

                String empCode = getCellString(row, 0);
                if (empCode == null || empCode.isBlank()) { skipCount++; continue; }
                empCode = empCode.trim();

                try {
                    // 조직정보 캐시 lookup
                    String[] orgInfo = empOrgCache.getOrDefault(empCode, new String[]{"", "", ""});

                    // 보험사코드 매핑
                    String insurerName = s(getCellString(row, 15));
                    String insurerCode = "";
                    if (!insurerName.isEmpty()) {
                        String mapped = insurerNameToCode.get(insurerName);
                        insurerCode = mapped != null ? mapped : "";
                    }

                    String payAmt = s(getCellString(row, 4));
                    String deductAmt = s(getCellString(row, 5));
                    long nPayAmt = payAmt.isEmpty() ? 0 : Math.round(Double.parseDouble(payAmt.replace(",", "")));
                    long nDeductAmt = deductAmt.isEmpty() ? 0 : Math.round(Double.parseDouble(deductAmt.replace(",", "")));

                    allRows.add(new Object[]{
                            applyMonth,                         // 업적년월
                            exceptionType,                      // 예외처리구분
                            reg,                                // 등록사원코드
                            "Y",                                // 엑셀등록여부
                            s(getCellString(row, 2)),           // 지사장코드
                            empCode,                            // 수금사원
                            nPayAmt,                            // 지급액
                            nDeductAmt,                         // 공제액
                            s(getCellString(row, 6)),           // 과표여부
                            s(getCellString(row, 7)),           // 기지급공제여부
                            s(getCellString(row, 8)),           // 원천세공제여부
                            s(getCellString(row, 9)),           // 지급_공제항목
                            s(getCellString(row, 10)),          // 비고
                            s(getCellString(row, 11)),          // 해당사원직접반영
                            s(getCellString(row, 12)),          // 분담금반영여부
                            s(getCellString(row, 13)),          // 시책여부
                            s(getCellString(row, 14)),          // 증권번호
                            insurerCode,                        // 보험사코드
                            insurerName,                        // 보험사명
                            본부코드,                           // 본부코드
                            orgInfo[0],                         // 지사코드
                            orgInfo[1],                         // 지점코드
                            orgInfo[2],                         // 센터코드 (=팀코드)
                            "",                                 // 팀코드
                    });
                    successCount++;
                } catch (Exception e) {
                    skipCount++;
                    if (errors.size() < 100) errors.add("행 " + (i + 1) + ": " + e.getMessage());
                }
            }
            long parseElapsed = System.currentTimeMillis() - parseStart;
            log.info("[ExceptionUpload] 파싱 완료: {}건, {}ms (사원캐시: {}명)", allRows.size(), parseElapsed, empOrgCache.size());

            // ── Phase 2: BulkCopy ──
            long insertStart = System.currentTimeMillis();
            bulkInsertException(allRows);
            long insertElapsed = System.currentTimeMillis() - insertStart;
            log.info("[ExceptionUpload] BulkCopy INSERT 완료: {}건, {}ms", allRows.size(), insertElapsed);

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[ExceptionUpload] 총 완료: 성공={}, 스킵={}, 파싱={}ms, INSERT={}ms, 총={}ms",
                    successCount, skipCount, parseElapsed, insertElapsed, elapsed);
            result.put("result", true);
            result.put("message", String.format("업로드 완료: 성공 %d건, 스킵 %d건 (파싱 %dms + INSERT %dms = 총 %dms)",
                    successCount, skipCount, parseElapsed, insertElapsed, elapsed));
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);

        } catch (Exception e) {
            log.error("[ExceptionUpload] 실패", e);
            result.put("result", false);
            result.put("message", "업로드 실패: " + e.getMessage());
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);
        }
        return result;
    }

    private void bulkInsertException(List<Object[]> allRows) throws Exception {
        String[] colNames = {
                "업적년월", "예외처리구분", "등록사원코드", "엑셀등록여부",
                "지사장코드", "수금사원", "지급액", "공제액",
                "과표여부", "기지급공제여부", "원천세공제여부",
                "지급_공제항목", "비고", "해당사원직접반영", "분담금반영여부", "시책여부",
                "증권번호", "보험사코드", "보험사명",
                "본부코드", "지사코드", "지점코드", "센터코드", "팀코드",
                "등록일자", "수정일자"
        };
        int[] colTypes = {
                java.sql.Types.VARCHAR,   // 업적년월
                java.sql.Types.VARCHAR,   // 예외처리구분
                java.sql.Types.VARCHAR,   // 등록사원코드
                java.sql.Types.CHAR,      // 엑셀등록여부
                java.sql.Types.VARCHAR,   // 지사장코드
                java.sql.Types.VARCHAR,   // 수금사원
                java.sql.Types.DECIMAL,   // 지급액 numeric(18,0)
                java.sql.Types.DECIMAL,   // 공제액 numeric(18,0)
                java.sql.Types.CHAR,      // 과표여부
                java.sql.Types.CHAR,      // 기지급공제여부
                java.sql.Types.CHAR,      // 원천세공제여부
                java.sql.Types.VARCHAR,   // 지급_공제항목
                java.sql.Types.VARCHAR,   // 비고
                java.sql.Types.CHAR,      // 해당사원직접반영
                java.sql.Types.CHAR,      // 분담금반영여부
                java.sql.Types.CHAR,      // 시책여부
                java.sql.Types.VARCHAR,   // 증권번호
                java.sql.Types.VARCHAR,   // 보험사코드
                java.sql.Types.VARCHAR,   // 보험사명
                java.sql.Types.VARCHAR,   // 본부코드
                java.sql.Types.VARCHAR,   // 지사코드
                java.sql.Types.VARCHAR,   // 지점코드
                java.sql.Types.VARCHAR,   // 센터코드
                java.sql.Types.VARCHAR,   // 팀코드
                java.sql.Types.VARCHAR,   // 등록일자 (datetime → 문자열)
                java.sql.Types.VARCHAR,   // 수정일자 (datetime → 문자열)
        };
        int[] colPrecision = {
                10, 20, 20, 1, 20, 20, 18, 18,
                1, 1, 1, 100, 400, 1, 1, 1,
                50, 10, 50, 10, 10, 10, 10, 10,
                23, 23
        };
        final int COL_COUNT = colNames.length;
        String nowStr = new Timestamp(System.currentTimeMillis()).toString();

        try (Connection conn = dataSource.getConnection()) {
            com.microsoft.sqlserver.jdbc.SQLServerConnection sqlConn =
                    conn.unwrap(com.microsoft.sqlserver.jdbc.SQLServerConnection.class);

            SQLServerBulkCopyOptions options = new SQLServerBulkCopyOptions();
            options.setBatchSize(BATCH_SIZE);

            try (SQLServerBulkCopy bulkCopy = new SQLServerBulkCopy(sqlConn)) {
                bulkCopy.setDestinationTableName("TEST_Pay_수수료_예외처리2");
                bulkCopy.setBulkCopyOptions(options);

                for (int i = 0; i < colNames.length; i++) {
                    bulkCopy.addColumnMapping(i + 1, colNames[i]);
                }

                ISQLServerBulkData bulkData = new ISQLServerBulkData() {
                    private int currentRow = -1;

                    @Override public Set<Integer> getColumnOrdinals() {
                        Set<Integer> o = new LinkedHashSet<>();
                        for (int i = 1; i <= COL_COUNT; i++) o.add(i);
                        return o;
                    }
                    @Override public String getColumnName(int c) { return colNames[c - 1]; }
                    @Override public int getColumnType(int c) { return colTypes[c - 1]; }
                    @Override public int getPrecision(int c) { return colPrecision[c - 1]; }
                    @Override public int getScale(int c) { return 0; }

                    @Override public boolean next() { currentRow++; return currentRow < allRows.size(); }

                    @Override
                    public Object[] getRowData() {
                        Object[] raw = allRows.get(currentRow);
                        // raw = 24개 (날짜 제외), result = 26개 (등록일자+수정일자 추가)
                        Object[] result = new Object[COL_COUNT];
                        for (int i = 0; i < raw.length; i++) {
                            if (raw[i] == null) {
                                result[i] = null;
                            } else if (raw[i] instanceof Long) {
                                result[i] = BigDecimal.valueOf((Long) raw[i]);
                            } else if (raw[i] instanceof String && colTypes[i] == java.sql.Types.VARCHAR) {
                                result[i] = truncVarchar((String) raw[i], colPrecision[i]);
                            } else {
                                result[i] = raw[i];
                            }
                        }
                        // 등록일자, 수정일자
                        result[COL_COUNT - 2] = nowStr;
                        result[COL_COUNT - 1] = nowStr;
                        return result;
                    }
                };

                bulkCopy.writeToServer(bulkData);
            }
            log.info("[ExceptionUpload] BulkCopy 완료: {}건", allRows.size());
        }
    }

    // ═══════════════════════════════════════════════════════════════
    //  3. 유지수수료 업로드 (batch INSERT)
    // ═══════════════════════════════════════════════════════════════

    private static final String INSERT_MAINTENANCE_SQL =
            "INSERT INTO TEST_수수료기유지지급액업로드 " +
            "(마감월, 수금사원코드, 보험사코드, 증권번호, 계약일자, 상품명, " +
            " 보험료, 환산보험료, 지급회차, 지급수수료, 사업단장코드, 지사장코드, " +
            " 지점장코드, 팀장코드, 사업단장수수료, 지사장수수료, 지점장수수료, " +
            " 팀장수수료, 계약자명, 상품종류, 계약상태, 구분, 비고, 등록자, 시스템일자) " +
            "VALUES (?,?,?,?,?,?, ?,?,?,?,?,?, ?,?,?,?,?, ?,?,?,?,?,?,?,GETDATE())";

    public Map<String, Object> uploadMaintenanceExcel(MultipartFile file, String applyMonth,
                                                       String uploadType, String registrar,
                                                       String uploadId) {
        Map<String, Object> result = new LinkedHashMap<>();
        List<String> errors = new ArrayList<>();
        int successCount = 0;
        int skipCount = 0;
        String reg = (registrar != null && !registrar.isBlank()) ? registrar : "M432164";
        long t0 = System.currentTimeMillis();

        try (InputStream is = file.getInputStream();
             Workbook workbook = new XSSFWorkbook(is)) {

            Sheet sheet = workbook.getSheetAt(0);
            int lastRow = sheet.getLastRowNum();
            String month6 = applyMonth.length() > 6 ? applyMonth.substring(0, 6) : applyMonth;

            log.info("[MaintenanceUpload] 시작: applyMonth={}, uploadType={}, rows={}", month6, uploadType, lastRow);

            if (uploadId != null) {
                uploadProgressStore.start(uploadId, lastRow);
            }

            // 보험사명→코드 매핑 로드
            Map<String, String> insurerNameToCode = loadInsurerNameToCodeMap();

            if ("신규".equals(uploadType)) {
                jdbcTemplate.update("DELETE FROM TEST_수수료기유지지급액업로드 WHERE 마감월 = ?", month6);
                log.info("[MaintenanceUpload] 기존 데이터 삭제 완료: month={}", month6);
            }

            // ── Phase 1: 전체 파싱 ──
            long parseStart = System.currentTimeMillis();
            List<Object[]> allRows = new ArrayList<>(lastRow);

            for (int i = 1; i <= lastRow; i++) {
                Row row = sheet.getRow(i);
                if (row == null) { skipCount++; continue; }

                String empCode = getCellString(row, 0);
                if (empCode == null || empCode.isBlank()) { skipCount++; continue; }

                try {
                    // 보험사명→코드 변환
                    String rawInsurer = getCellString(row, 2);
                    String insurerCode = rawInsurer;
                    if (rawInsurer != null && !rawInsurer.isBlank() && !rawInsurer.startsWith("ISR")) {
                        String mapped = insurerNameToCode.get(rawInsurer.trim());
                        if (mapped != null) insurerCode = mapped;
                    }

                    Object[] params = new Object[] {
                        month6,                              // 마감월
                        s(empCode),                          // 수금사원코드
                        s(insurerCode),                      // 보험사코드
                        s(getCellString(row, 3)),            // 증권번호
                        s(getCellString(row, 4)),            // 계약일자
                        truncVarchar(getCellString(row, 5), 100), // 상품명 varchar(100)
                        toInt(getCellString(row, 6)),        // 보험료
                        toInt(getCellString(row, 7)),        // 환산보험료
                        toInt(getCellString(row, 8)),        // 지급회차
                        toNum(getCellString(row, 9)),        // 지급수수료
                        s(getCellString(row, 10)),           // 사업단장코드
                        s(getCellString(row, 12)),           // 지사장코드
                        s(getCellString(row, 14)),           // 지점장코드
                        s(getCellString(row, 16)),           // 팀장코드
                        toNum(getCellString(row, 18)),       // 사업단장수수료
                        toNum(getCellString(row, 19)),       // 지사장수수료
                        toNum(getCellString(row, 20)),       // 지점장수수료
                        toNum(getCellString(row, 21)),       // 팀장수수료
                        truncVarchar(getCellString(row, 22), 100), // 계약자명 varchar(100)
                        truncVarchar(getCellString(row, 23), 100), // 상품종류 varchar(100)
                        s(getCellString(row, 25)),           // 계약상태
                        s(getCellString(row, 24)),           // 구분
                        truncVarchar(getCellString(row, 26), 200), // 비고 varchar(200)
                        reg,                                 // 등록자
                    };
                    allRows.add(params);
                    successCount++;
                } catch (Exception e) {
                    skipCount++;
                    if (errors.size() < 100) errors.add("행 " + (i + 1) + ": " + e.getMessage());
                }

                if (uploadId != null && i % 1000 == 0) {
                    uploadProgressStore.update(uploadId, i);
                }
            }
            long parseElapsed = System.currentTimeMillis() - parseStart;
            log.info("[MaintenanceUpload] 파싱 완료: {}건, {}ms", allRows.size(), parseElapsed);

            // ── Phase 2: BulkCopy ──
            long insertStart = System.currentTimeMillis();
            bulkInsertMaintenance(allRows);
            long insertElapsed = System.currentTimeMillis() - insertStart;
            log.info("[MaintenanceUpload] BulkCopy INSERT 완료: {}건, {}ms", allRows.size(), insertElapsed);

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[MaintenanceUpload] 총 완료: 성공={}, 스킵={}, 파싱={}ms, INSERT={}ms, 총={}ms",
                    successCount, skipCount, parseElapsed, insertElapsed, elapsed);
            result.put("result", true);
            result.put("message", String.format("업로드 완료: 성공 %d건, 스킵 %d건 (파싱 %dms + INSERT %dms = 총 %dms)",
                    successCount, skipCount, parseElapsed, insertElapsed, elapsed));
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);

        } catch (Exception e) {
            log.error("[MaintenanceUpload] 실패", e);
            result.put("result", false);
            result.put("message", "업로드 실패: " + e.getMessage());
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);
        } finally {
            if (uploadId != null) {
                uploadProgressStore.remove(uploadId);
            }
        }
        return result;
    }

    private void bulkInsertMaintenance(List<Object[]> allRows) throws Exception {
        String[] colNames = {
                "마감월", "수금사원코드", "보험사코드", "증권번호", "계약일자", "상품명",
                "보험료", "환산보험료", "지급회차", "지급수수료",
                "사업단장코드", "지사장코드", "지점장코드", "팀장코드",
                "사업단장수수료", "지사장수수료", "지점장수수료", "팀장수수료",
                "계약자명", "상품종류", "계약상태", "구분", "비고", "등록자"
        };
        int[] colTypes = {
                java.sql.Types.VARCHAR,   // 마감월
                java.sql.Types.VARCHAR,   // 수금사원코드
                java.sql.Types.VARCHAR,   // 보험사코드
                java.sql.Types.VARCHAR,   // 증권번호
                java.sql.Types.VARCHAR,   // 계약일자
                java.sql.Types.VARCHAR,   // 상품명
                java.sql.Types.INTEGER,   // 보험료
                java.sql.Types.INTEGER,   // 환산보험료
                java.sql.Types.INTEGER,   // 지급회차
                java.sql.Types.DECIMAL,   // 지급수수료 numeric(13,0)
                java.sql.Types.VARCHAR,   // 사업단장코드
                java.sql.Types.VARCHAR,   // 지사장코드
                java.sql.Types.VARCHAR,   // 지점장코드
                java.sql.Types.VARCHAR,   // 팀장코드
                java.sql.Types.DECIMAL,   // 사업단장수수료 numeric(13,0)
                java.sql.Types.DECIMAL,   // 지사장수수료 numeric(13,0)
                java.sql.Types.DECIMAL,   // 지점장수수료 numeric(13,0)
                java.sql.Types.DECIMAL,   // 팀장수수료 numeric(13,0)
                java.sql.Types.VARCHAR,   // 계약자명
                java.sql.Types.VARCHAR,   // 상품종류
                java.sql.Types.VARCHAR,   // 계약상태
                java.sql.Types.VARCHAR,   // 구분
                java.sql.Types.VARCHAR,   // 비고
                java.sql.Types.VARCHAR,   // 등록자
        };
        int[] colPrecision = {
                6, 15, 50, 50, 10, 100,
                10, 10, 10, 18,
                15, 15, 15, 15,
                18, 18, 18, 18,
                100, 100, 50, 20, 200, 15
        };
        final int COL_COUNT = colNames.length;

        try (Connection conn = dataSource.getConnection()) {
            com.microsoft.sqlserver.jdbc.SQLServerConnection sqlConn =
                    conn.unwrap(com.microsoft.sqlserver.jdbc.SQLServerConnection.class);

            SQLServerBulkCopyOptions options = new SQLServerBulkCopyOptions();
            options.setBatchSize(BATCH_SIZE);

            try (SQLServerBulkCopy bulkCopy = new SQLServerBulkCopy(sqlConn)) {
                bulkCopy.setDestinationTableName("TEST_수수료기유지지급액업로드");
                bulkCopy.setBulkCopyOptions(options);

                for (int i = 0; i < colNames.length; i++) {
                    bulkCopy.addColumnMapping(i + 1, colNames[i]);
                }

                ISQLServerBulkData bulkData = new ISQLServerBulkData() {
                    private int currentRow = -1;

                    @Override public Set<Integer> getColumnOrdinals() {
                        Set<Integer> o = new LinkedHashSet<>();
                        for (int i = 1; i <= COL_COUNT; i++) o.add(i);
                        return o;
                    }
                    @Override public String getColumnName(int c) { return colNames[c - 1]; }
                    @Override public int getColumnType(int c) { return colTypes[c - 1]; }
                    @Override public int getPrecision(int c) { return colPrecision[c - 1]; }
                    @Override public int getScale(int c) { return 0; }
                    @Override public boolean next() { currentRow++; return currentRow < allRows.size(); }

                    @Override
                    public Object[] getRowData() {
                        Object[] raw = allRows.get(currentRow);
                        Object[] result = new Object[COL_COUNT];
                        for (int i = 0; i < COL_COUNT; i++) {
                            if (raw[i] == null) {
                                result[i] = null;
                            } else if (raw[i] instanceof BigDecimal) {
                                result[i] = raw[i];
                            } else if (raw[i] instanceof Integer) {
                                result[i] = raw[i];
                            } else if (raw[i] instanceof String && colTypes[i] == java.sql.Types.VARCHAR) {
                                result[i] = truncVarchar((String) raw[i], colPrecision[i]);
                            } else {
                                result[i] = raw[i];
                            }
                        }
                        return result;
                    }
                };

                bulkCopy.writeToServer(bulkData);
            }

            // 시스템일자 일괄 UPDATE
            try (var stmt = conn.createStatement()) {
                stmt.executeUpdate(
                        "UPDATE TEST_수수료기유지지급액업로드 SET 시스템일자 = GETDATE() WHERE 시스템일자 IS NULL");
            }
            log.info("[MaintenanceUpload] BulkCopy + 시스템일자 UPDATE 완료: {}건", allRows.size());
        }
    }

    public Map<String, Object> searchMaintenanceTest(String applyMonth, String employeeCode,
                                                       String insuranceCompanyCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            boolean hasMonth = applyMonth != null && !applyMonth.isBlank();
            boolean hasEmp = employeeCode != null && !employeeCode.isBlank();
            boolean hasInsurer = insuranceCompanyCode != null && !insuranceCompanyCode.isBlank();

            List<TestCommissionGMaintenancePaymentOUpload> entities;
            if (hasMonth && hasEmp && hasInsurer) {
                entities = maintenanceUploadRepository.findByClosingAndCollectionEmployeeCodeAndInsuranceCompanyCode(
                        applyMonth, employeeCode, insuranceCompanyCode);
            } else if (hasMonth && hasEmp) {
                entities = maintenanceUploadRepository.findByClosingAndCollectionEmployeeCode(applyMonth, employeeCode);
            } else if (hasMonth && hasInsurer) {
                entities = maintenanceUploadRepository.findByClosingAndInsuranceCompanyCode(applyMonth, insuranceCompanyCode);
            } else if (hasMonth) {
                entities = maintenanceUploadRepository.findByClosing(applyMonth);
            } else {
                entities = maintenanceUploadRepository.findAll();
            }

            response.put("result", true);
            response.put("content", entities);
            response.put("totalElements", entities.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    public Map<String, Object> bulkDeleteMaintenance() {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            long count = maintenanceUploadRepository.count();
            maintenanceUploadRepository.deleteAllInBatch();
            log.info("[MaintenanceUpload] 전체 삭제 완료: {}건", count);
            response.put("result", true);
            response.put("message", String.format("삭제 완료: %d건", count));
        } catch (Exception e) {
            log.error("[MaintenanceUpload] 전체 삭제 실패", e);
            response.put("result", false);
            response.put("message", "삭제 실패: " + e.getMessage());
        }
        return response;
    }

    // ═══════════════════════════════════════════════════════════════
    //  시책 업로드 (TEST_수수료기유지지급액업로드_시책)
    // ═══════════════════════════════════════════════════════════════

    public Map<String, Object> uploadSichaekExcel(MultipartFile file, String applyMonth,
                                                    String uploadType, String registrar,
                                                    String uploadId) {
        Map<String, Object> result = new LinkedHashMap<>();
        List<String> errors = new ArrayList<>();
        int successCount = 0;
        int skipCount = 0;
        String reg = (registrar != null && !registrar.isBlank()) ? registrar : "M432164";
        long t0 = System.currentTimeMillis();

        try (InputStream is = file.getInputStream();
             Workbook workbook = new XSSFWorkbook(is)) {

            Sheet sheet = workbook.getSheetAt(0);
            int lastRow = sheet.getLastRowNum();
            String month6 = applyMonth.length() > 6 ? applyMonth.substring(0, 6) : applyMonth;

            log.info("[SichaekUpload] 시작: applyMonth={}, uploadType={}, rows={}", month6, uploadType, lastRow);

            if (uploadId != null) {
                uploadProgressStore.start(uploadId, lastRow);
            }

            Map<String, String> insurerNameToCode = loadInsurerNameToCodeMap();

            if ("신규".equals(uploadType)) {
                jdbcTemplate.update("DELETE FROM TEST_수수료기유지지급액업로드_시책 WHERE 마감월 = ?", month6);
                log.info("[SichaekUpload] 기존 데이터 삭제 완료: month={}", month6);
            }

            long parseStart = System.currentTimeMillis();
            List<Object[]> allRows = new ArrayList<>(lastRow);

            for (int i = 1; i <= lastRow; i++) {
                Row row = sheet.getRow(i);
                if (row == null) { skipCount++; continue; }

                String empCode = getCellString(row, 0);
                if (empCode == null || empCode.isBlank()) { skipCount++; continue; }

                try {
                    String rawInsurer = getCellString(row, 2);
                    String insurerCode = rawInsurer;
                    if (rawInsurer != null && !rawInsurer.isBlank() && !rawInsurer.startsWith("ISR")) {
                        String mapped = insurerNameToCode.get(rawInsurer.trim());
                        if (mapped != null) insurerCode = mapped;
                    }

                    Object[] params = new Object[] {
                        month6,
                        s(empCode),
                        s(insurerCode),
                        s(getCellString(row, 3)),
                        s(getCellString(row, 4)),
                        truncVarchar(getCellString(row, 5), 100),
                        toInt(getCellString(row, 6)),
                        toInt(getCellString(row, 7)),
                        toInt(getCellString(row, 8)),
                        toNum(getCellString(row, 9)),
                        s(getCellString(row, 10)),
                        s(getCellString(row, 12)),
                        s(getCellString(row, 14)),
                        s(getCellString(row, 16)),
                        toNum(getCellString(row, 18)),
                        toNum(getCellString(row, 19)),
                        toNum(getCellString(row, 20)),
                        toNum(getCellString(row, 21)),
                        truncVarchar(getCellString(row, 22), 100),
                        truncVarchar(getCellString(row, 23), 100),
                        s(getCellString(row, 25)),
                        s(getCellString(row, 24)),
                        truncVarchar(getCellString(row, 26), 200),
                        reg,
                    };
                    allRows.add(params);
                    successCount++;
                } catch (Exception e) {
                    skipCount++;
                    if (errors.size() < 100) errors.add("행 " + (i + 1) + ": " + e.getMessage());
                }

                if (uploadId != null && i % 1000 == 0) {
                    uploadProgressStore.update(uploadId, i);
                }
            }
            long parseElapsed = System.currentTimeMillis() - parseStart;
            log.info("[SichaekUpload] 파싱 완료: {}건, {}ms", allRows.size(), parseElapsed);

            long insertStart = System.currentTimeMillis();
            bulkInsertSichaek(allRows);
            long insertElapsed = System.currentTimeMillis() - insertStart;
            log.info("[SichaekUpload] BulkCopy INSERT 완료: {}건, {}ms", allRows.size(), insertElapsed);

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[SichaekUpload] 총 완료: 성공={}, 스킵={}, 파싱={}ms, INSERT={}ms, 총={}ms",
                    successCount, skipCount, parseElapsed, insertElapsed, elapsed);
            result.put("result", true);
            result.put("message", String.format("업로드 완료: 성공 %d건, 스킵 %d건 (파싱 %dms + INSERT %dms = 총 %dms)",
                    successCount, skipCount, parseElapsed, insertElapsed, elapsed));
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);

        } catch (Exception e) {
            log.error("[SichaekUpload] 실패", e);
            result.put("result", false);
            result.put("message", "업로드 실패: " + e.getMessage());
            result.put("successCount", successCount);
            result.put("skipCount", skipCount);
            result.put("errors", errors);
        } finally {
            if (uploadId != null) {
                uploadProgressStore.remove(uploadId);
            }
        }
        return result;
    }

    private void bulkInsertSichaek(List<Object[]> allRows) throws Exception {
        String[] colNames = {
                "마감월", "수금사원코드", "보험사코드", "증권번호", "계약일자", "상품명",
                "보험료", "환산보험료", "지급회차", "지급수수료",
                "사업단장코드", "지사장코드", "지점장코드", "팀장코드",
                "사업단장수수료", "지사장수수료", "지점장수수료", "팀장수수료",
                "계약자명", "상품종류", "계약상태", "구분", "비고", "등록자"
        };
        int[] colTypes = {
                java.sql.Types.VARCHAR, java.sql.Types.VARCHAR, java.sql.Types.VARCHAR,
                java.sql.Types.VARCHAR, java.sql.Types.VARCHAR, java.sql.Types.VARCHAR,
                java.sql.Types.INTEGER, java.sql.Types.INTEGER, java.sql.Types.INTEGER,
                java.sql.Types.DECIMAL,
                java.sql.Types.VARCHAR, java.sql.Types.VARCHAR, java.sql.Types.VARCHAR, java.sql.Types.VARCHAR,
                java.sql.Types.DECIMAL, java.sql.Types.DECIMAL, java.sql.Types.DECIMAL, java.sql.Types.DECIMAL,
                java.sql.Types.VARCHAR, java.sql.Types.VARCHAR, java.sql.Types.VARCHAR, java.sql.Types.VARCHAR,
                java.sql.Types.VARCHAR, java.sql.Types.VARCHAR,
        };
        int[] colPrecision = {
                6, 15, 50, 50, 10, 100,
                10, 10, 10, 18,
                15, 15, 15, 15,
                18, 18, 18, 18,
                100, 100, 50, 20, 200, 15
        };
        final int COL_COUNT = colNames.length;

        try (Connection conn = dataSource.getConnection()) {
            com.microsoft.sqlserver.jdbc.SQLServerConnection sqlConn =
                    conn.unwrap(com.microsoft.sqlserver.jdbc.SQLServerConnection.class);

            SQLServerBulkCopyOptions options = new SQLServerBulkCopyOptions();
            options.setBatchSize(BATCH_SIZE);

            try (SQLServerBulkCopy bulkCopy = new SQLServerBulkCopy(sqlConn)) {
                bulkCopy.setDestinationTableName("TEST_수수료기유지지급액업로드_시책");
                bulkCopy.setBulkCopyOptions(options);

                for (int i = 0; i < colNames.length; i++) {
                    bulkCopy.addColumnMapping(i + 1, colNames[i]);
                }

                ISQLServerBulkData bulkData = new ISQLServerBulkData() {
                    private int currentRow = -1;

                    @Override public Set<Integer> getColumnOrdinals() {
                        Set<Integer> o = new LinkedHashSet<>();
                        for (int i = 1; i <= COL_COUNT; i++) o.add(i);
                        return o;
                    }
                    @Override public String getColumnName(int c) { return colNames[c - 1]; }
                    @Override public int getColumnType(int c) { return colTypes[c - 1]; }
                    @Override public int getPrecision(int c) { return colPrecision[c - 1]; }
                    @Override public int getScale(int c) { return 0; }
                    @Override public boolean next() { currentRow++; return currentRow < allRows.size(); }

                    @Override
                    public Object[] getRowData() {
                        Object[] raw = allRows.get(currentRow);
                        Object[] result = new Object[COL_COUNT];
                        for (int i = 0; i < COL_COUNT; i++) {
                            if (raw[i] == null) {
                                result[i] = null;
                            } else if (raw[i] instanceof BigDecimal) {
                                result[i] = raw[i];
                            } else if (raw[i] instanceof Integer) {
                                result[i] = raw[i];
                            } else if (raw[i] instanceof String && colTypes[i] == java.sql.Types.VARCHAR) {
                                result[i] = truncVarchar((String) raw[i], colPrecision[i]);
                            } else {
                                result[i] = raw[i];
                            }
                        }
                        return result;
                    }
                };

                bulkCopy.writeToServer(bulkData);
            }

            try (var stmt = conn.createStatement()) {
                stmt.executeUpdate(
                        "UPDATE TEST_수수료기유지지급액업로드_시책 SET 시스템일자 = GETDATE() WHERE 시스템일자 IS NULL");
            }
            log.info("[SichaekUpload] BulkCopy + 시스템일자 UPDATE 완료: {}건", allRows.size());
        }
    }

    public Map<String, Object> searchSichaekTest(String applyMonth, String employeeCode,
                                                    String insuranceCompanyCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            boolean hasMonth = applyMonth != null && !applyMonth.isBlank();
            boolean hasEmp = employeeCode != null && !employeeCode.isBlank();
            boolean hasInsurer = insuranceCompanyCode != null && !insuranceCompanyCode.isBlank();

            List<com.appdoggaebi.megaliferootback.common.testEntity.TestCommissionGMaintenancePaymentOUploadSichaek> entities;
            if (hasMonth && hasEmp && hasInsurer) {
                entities = sichaekUploadRepository.findByClosingAndCollectionEmployeeCodeAndInsuranceCompanyCode(
                        applyMonth, employeeCode, insuranceCompanyCode);
            } else if (hasMonth && hasEmp) {
                entities = sichaekUploadRepository.findByClosingAndCollectionEmployeeCode(applyMonth, employeeCode);
            } else if (hasMonth && hasInsurer) {
                entities = sichaekUploadRepository.findByClosingAndInsuranceCompanyCode(applyMonth, insuranceCompanyCode);
            } else if (hasMonth) {
                entities = sichaekUploadRepository.findByClosing(applyMonth);
            } else {
                entities = sichaekUploadRepository.findAll();
            }

            response.put("result", true);
            response.put("content", entities);
            response.put("totalElements", entities.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    public Map<String, Object> bulkDeleteSichaek() {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            long count = sichaekUploadRepository.count();
            sichaekUploadRepository.deleteAllInBatch();
            log.info("[SichaekUpload] 전체 삭제 완료: {}건", count);
            response.put("result", true);
            response.put("message", String.format("삭제 완료: %d건", count));
        } catch (Exception e) {
            log.error("[SichaekUpload] 전체 삭제 실패", e);
            response.put("result", false);
            response.put("message", "삭제 실패: " + e.getMessage());
        }
        return response;
    }

    // ═══════════════════════════════════════════════════════════════
    //  조회 메서드
    // ═══════════════════════════════════════════════════════════════

    public Map<String, Object> searchProduction(String applyMonth, String employeeCode,
                                                 String policyNumber, String insuranceType,
                                                 String registrar, int page, int size) {
        return searchTable("수수료계약업로드_수입", applyMonth, employeeCode, policyNumber, insuranceType, registrar, page, size);
    }

    public Map<String, Object> searchTest(String applyMonth, String employeeCode,
                                           String policyNumber, String insuranceType,
                                           String registrar, int page, int size) {
        return searchTable("TEST_수수료계약업로드_수입", applyMonth, employeeCode, policyNumber, insuranceType, registrar, page, size);
    }

    private Map<String, Object> searchTable(String tableName, String applyMonth, String employeeCode,
                                             String policyNumber, String insuranceType,
                                             String registrar, int page, int size) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            String joinClause =
                    " INNER JOIN SY_HRCODE AS C WITH (NOLOCK) ON A.보험사 = C.CD_CODE AND C.CL_CODE = 'IS01' AND C.CD_CODE <> '*'" +
                    " LEFT OUTER JOIN 사원마스터 AS B WITH (NOLOCK) ON A.수금사원 = B.사원코드 COLLATE Korean_Wansung_CI_AS";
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
            int totalCount = jdbcTemplate.queryForObject("SELECT COUNT(*)" + fromClause + where, Integer.class, filterParams.toArray());

            String dataSql = "SELECT A.적용월, A.수금사원, B.사원명, A.수수료직급, A.계약일자, " +
                    "A.보험사 AS 보험사코드, C.NM_CODE AS 보험사명, A.증권번호, A.상품종류, " +
                    "A.보험료, A.환산보험료, A.환산2차, A.환산3차, A.효율성적, " +
                    "A.상품명, A.납입방법, A.납입기간, A.계약상태, A.상태변경일자, " +
                    "A.종납회차, A.지급구분, A.분급회차, A.수입수수료, A.등록자" +
                    fromClause + where +
                    " ORDER BY A.수금사원, A.증권번호 OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
            List<Object> dataParams = new ArrayList<>(filterParams);
            dataParams.add(page * size);
            dataParams.add(size);

            List<Map<String, Object>> rows = jdbcTemplate.queryForList(dataSql, dataParams.toArray());
            List<Map<String, Object>> resultList = new ArrayList<>();
            for (Map<String, Object> r : rows) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("applyMonth", r.get("적용월")); row.put("employeeCode", r.get("수금사원"));
                row.put("employeeName", r.get("사원명")); row.put("commissionPosition", r.get("수수료직급"));
                row.put("contractDate", r.get("계약일자")); row.put("insuranceCompanyCode", r.get("보험사코드"));
                row.put("insuranceCompanyName", r.get("보험사명")); row.put("policyNumber", r.get("증권번호"));
                row.put("productType", r.get("상품종류")); row.put("premium", r.get("보험료"));
                row.put("convertedPremium", r.get("환산보험료")); row.put("convertedPremium2", r.get("환산2차"));
                row.put("convertedPremium3", r.get("환산3차")); row.put("efficiency", r.get("효율성적"));
                row.put("productName", r.get("상품명")); row.put("paymentMethod", r.get("납입방법"));
                row.put("paymentDuration", r.get("납입기간")); row.put("contractStatus", r.get("계약상태"));
                row.put("statusChangeDate", r.get("상태변경일자")); row.put("lastInstallment", r.get("종납회차"));
                row.put("paymentType", r.get("지급구분")); row.put("installment2", r.get("분급회차"));
                row.put("refundCommission", r.get("수입수수료")); row.put("registrar", r.get("등록자"));
                resultList.add(row);
            }

            response.put("result", true); response.put("message", "조회 성공");
            response.put("content", resultList); response.put("totalElements", totalCount);
            response.put("page", page); response.put("size", size);
            response.put("totalPages", (int) Math.ceil((double) totalCount / size));
        } catch (Exception e) {
            log.error("[CommissionUpload] {} 조회 실패", tableName, e);
            response.put("result", false); response.put("message", e.getMessage());
            response.put("content", List.of()); response.put("totalElements", 0);
        }
        return response;
    }

    public Map<String, Object> searchExceptionTest(String applyMonth, String employeeCode,
                                                    String exceptionType, String paymentDeductionItem) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            StringBuilder sql = new StringBuilder(
                    "SELECT 업적년월, 일련번호, 예외처리구분, 등록사원코드, 엑셀등록여부, " +
                    "지사장코드, 수금사원, 지급액, 공제액, 과표여부, 기지급공제여부, 원천세공제여부, " +
                    "지급_공제항목, 비고, 해당사원직접반영, 분담금반영여부, 시책여부, " +
                    "증권번호, 보험사명, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, " +
                    "등록일자, 수정일자 FROM TEST_Pay_수수료_예외처리2 WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if (applyMonth != null && !applyMonth.isBlank()) { sql.append(" AND 업적년월 = ?"); params.add(applyMonth); }
            if (employeeCode != null && !employeeCode.isBlank()) { sql.append(" AND 수금사원 = ?"); params.add(employeeCode); }
            if (exceptionType != null && !exceptionType.isBlank()) { sql.append(" AND 예외처리구분 = ?"); params.add(exceptionType); }
            if (paymentDeductionItem != null && !paymentDeductionItem.isBlank()) { sql.append(" AND 지급_공제항목 = ?"); params.add(paymentDeductionItem); }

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

    // ═══════════════════════════════════════════════════════════════
    //  예외처리 전체 삭제
    // ═══════════════════════════════════════════════════════════════

    public Map<String, Object> bulkDeleteException() {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            int count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM TEST_Pay_수수료_예외처리2", Integer.class);
            jdbcTemplate.execute("TRUNCATE TABLE TEST_Pay_수수료_예외처리2");
            log.info("[ExceptionUpload] 전체 삭제 완료: {}건", count);
            response.put("result", true);
            response.put("message", String.format("삭제 완료: %d건", count));
        } catch (Exception e) {
            log.error("[ExceptionUpload] 전체 삭제 실패", e);
            response.put("result", false);
            response.put("message", "삭제 실패: " + e.getMessage());
        }
        return response;
    }

    // ═══════════════════════════════════════════════════════════════
    //  수수료 계산 SP 실행 + 결과 조회
    // ═══════════════════════════════════════════════════════════════

    /**
     * 수수료 집계 실행.
     * 로컬 개발환경: sp/ 디렉토리의 SQL 파일을 읽어서 inline 실행 (즉시 반영 가능)
     * 배포환경: DB SP를 EXEC 호출 (SQL 파일 없으면 자동 전환)
     */
    private static final Path SP_DIR = Paths.get(
            "module-0-common/src/main/java/com/appdoggaebi/megaliferootback/common/testEntity/sp");

    public Map<String, Object> executeCommissionCalculation(String closingDate,
                                                             String headquartersCode,
                                                             String registrar,
                                                             String mode) {
        Map<String, Object> result = new LinkedHashMap<>();
        long t0 = System.currentTimeMillis();
        try {
            String effectiveDate = closingDate;
            if (effectiveDate.length() == 6) effectiveDate = effectiveDate + "01";
            String yyyymm = effectiveDate.substring(0, 6);
            String effectiveMode = (mode != null && !mode.isBlank()) ? mode : "";
            String reg = registrar != null ? registrar : "";

            log.info("[CommissionCalc] 실행: closingDate={}, hqCode={}, mode={}",
                    effectiveDate, headquartersCode, effectiveMode);

            // 메인 테이블 클리어
            jdbcTemplate.update("DELETE FROM TEST_수수료상세_사원 WHERE 업적년월 = ?", yyyymm);
            jdbcTemplate.update("DELETE FROM TEST_수수료집계_사원 WHERE 업적년월 = ?", yyyymm);

            // 말일자 셋팅 (통합 SP 로직과 동일)
            String finalDate = effectiveDate; // SP 내부에서 말일자로 재설정됨

            long spStart = System.currentTimeMillis();

            // Step 1: 예외집계 (DB SP 호출 — 변경 불필요)
            log.info("[CommissionCalc] Step 1: 예외집계");
            jdbcTemplate.update("EXEC TEST_P_Pay_증권번호별수수료집계 ?, ?, ?, ?",
                    finalDate, "예외집계", headquartersCode, reg);

            if ("기존".equals(effectiveMode)) {
                // ── 기존(차감OV) ──
                log.info("[CommissionCalc] Step 2: 기존 수수료상세");
                executeSpWithFallback("TEST_P_수수료상세_사원_CJLIFE_기존",
                        finalDate, headquartersCode, reg);

                log.info("[CommissionCalc] Step 3: 기유지지급액업로드 (DB SP)");
                jdbcTemplate.update("EXEC TEST_P_수수료상세_기유지지급액업로드_MCB ?, ?, ?",
                        finalDate, headquartersCode, reg);

                log.info("[CommissionCalc] Step 4: 집계 (DB SP)");
                jdbcTemplate.update("EXEC TEST_P_수수료집계_사원_백분율방식 ?, ?, ?",
                        finalDate, headquartersCode, reg);

                // _기존 테이블로 복사
                jdbcTemplate.update("DELETE FROM TEST_수수료상세_사원_기존 WHERE 업적년월 = ?", yyyymm);
                jdbcTemplate.update("INSERT INTO TEST_수수료상세_사원_기존 SELECT * FROM TEST_수수료상세_사원 WHERE 업적년월 = ?", yyyymm);
                jdbcTemplate.update("DELETE FROM TEST_수수료집계_사원_기존 WHERE 업적년월 = ?", yyyymm);
                jdbcTemplate.update("INSERT INTO TEST_수수료집계_사원_기존 SELECT * FROM TEST_수수료집계_사원 WHERE 업적년월 = ?", yyyymm);
                // 기존 집계가 변경한 TEST_미환수마스터 원복 (신규 실행 시 동일 상태 보장)
                jdbcTemplate.update("DELETE FROM TEST_미환수마스터 WHERE 미환수일자 = ? AND 본부코드 = ?",
                        finalDate, headquartersCode);
                // 메인 테이블 클리어 (기존 결과는 _기존에 보관)
                jdbcTemplate.update("DELETE FROM TEST_수수료상세_사원 WHERE 업적년월 = ?", yyyymm);
                jdbcTemplate.update("DELETE FROM TEST_수수료집계_사원 WHERE 업적년월 = ?", yyyymm);
            } else {
                // ── 신규(정률OV) ──
                log.info("[CommissionCalc] Step 2: 신규 수수료상세");
                executeSpWithFallback("TEST_P_수수료상세_사원_CJLIFE",
                        finalDate, headquartersCode, reg);

                log.info("[CommissionCalc] Step 3: 기유지지급액업로드 (DB SP)");
                jdbcTemplate.update("EXEC TEST_P_수수료상세_기유지지급액업로드_MCB ?, ?, ?",
                        finalDate, headquartersCode, reg);

                log.info("[CommissionCalc] Step 4: 집계 (DB SP)");
                jdbcTemplate.update("EXEC TEST_P_수수료집계_사원_백분율방식 ?, ?, ?",
                        finalDate, headquartersCode, reg);
            }

            long spElapsed = System.currentTimeMillis() - spStart;

            int detailCount = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TEST_수수료상세_사원 WHERE 업적년월 = ?", Integer.class, yyyymm);
            int summaryCount = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TEST_수수료집계_사원 WHERE 업적년월 = ?", Integer.class, yyyymm);

            // 기존 모드면 _기존 테이블 건수도 반환
            if ("기존".equals(effectiveMode)) {
                int legacyDetail = jdbcTemplate.queryForObject(
                        "SELECT COUNT(*) FROM TEST_수수료상세_사원_기존 WHERE 업적년월 = ?", Integer.class, yyyymm);
                int legacySummary = jdbcTemplate.queryForObject(
                        "SELECT COUNT(*) FROM TEST_수수료집계_사원_기존 WHERE 업적년월 = ?", Integer.class, yyyymm);
                result.put("legacyDetailCount", legacyDetail);
                result.put("legacySummaryCount", legacySummary);
            }

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[CommissionCalc] 완료: 상세={}건, 집계={}건, SP={}ms",
                    detailCount, summaryCount, spElapsed);

            result.put("result", true);
            result.put("message", String.format("수수료집계 완료: 상세 %d건, 집계 %d건 (SP %dms, 총 %dms)",
                    detailCount, summaryCount, spElapsed, elapsed));
            result.put("detailCount", detailCount);
            result.put("summaryCount", summaryCount);
            result.put("spElapsedMs", spElapsed);
            result.put("totalElapsedMs", elapsed);
        } catch (Exception e) {
            long elapsed = System.currentTimeMillis() - t0;
            log.error("[CommissionCalc] 실패 ({}ms)", elapsed, e);
            result.put("result", false);
            result.put("message", "수수료집계 실패: " + e.getMessage());
            result.put("totalElapsedMs", elapsed);
        }
        return result;
    }

    /**
     * SP 실행: 로컬 SQL 파일이 있으면 inline 실행, 없으면 DB SP를 EXEC 호출.
     * - 로컬 개발: SQL 파일 수정 후 즉시 반영 가능
     * - 배포(JAR): SQL 파일 없으므로 DB SP 자동 호출
     */
    private void executeSpWithFallback(String spName, String closingDate, String headquartersCode, String registrar) {
        Path filePath = SP_DIR.resolve(spName + ".sql");
        long t0 = System.currentTimeMillis();

        if (Files.exists(filePath)) {
            // ── 로컬 SQL 파일 실행 ──
            log.info("[CommissionCalc] 로컬SQL 모드: {}", filePath.toAbsolutePath());
            String rawSql;
            try {
                rawSql = Files.readString(filePath, StandardCharsets.UTF_8);
            } catch (IOException e) {
                throw new RuntimeException("SQL 파일 로드 실패: " + filePath.toAbsolutePath(), e);
            }

            String body = extractSpBody(rawSql);
            String paramDecl = String.format(
                    "DECLARE @마감일자 VARCHAR(8) = '%s', @본부코드 VARCHAR(10) = '%s', @등록자 VARCHAR(15) = '%s';\n",
                    closingDate.replace("'", "''"),
                    headquartersCode.replace("'", "''"),
                    registrar.replace("'", "''"));

            String execSql = paramDecl + body;
            log.info("[CommissionCalc] SQL 길이: {}자", execSql.length());
            jdbcTemplate.execute(execSql);
        } else {
            // ── DB SP 호출 (배포환경) ──
            log.info("[CommissionCalc] DB SP 모드: EXEC {}", spName);
            jdbcTemplate.update("EXEC " + spName + " ?, ?, ?",
                    closingDate, headquartersCode, registrar);
        }

        log.info("[CommissionCalc] {} 실행 완료: {}ms", spName, System.currentTimeMillis() - t0);
    }

    /**
     * CREATE PROCEDURE ... AS BEGIN ... END 에서 본문(BEGIN~END 사이)만 추출.
     * )\nAS\nBEGIN 패턴을 찾아서 BEGIN 이후 ~ 마지막 END 이전을 반환.
     */
    private String extractSpBody(String sql) {
        String upper = sql.toUpperCase();

        // 1) 파라미터 닫는 ')' 이후 AS 찾기
        //    패턴: ) 공백/줄바꿈 AS 공백/줄바꿈 BEGIN
        int parenClose = -1;
        // CREATE PROC 이후의 첫 번째 독립 AS 를 찾기 위해, ')' 다음에 오는 AS를 탐색
        Pattern asPattern = Pattern.compile("\\)\\s*\\bAS\\b\\s*\\bBEGIN\\b", Pattern.CASE_INSENSITIVE);
        Matcher asMatcher = asPattern.matcher(sql);
        int bodyStart;
        if (asMatcher.find()) {
            bodyStart = asMatcher.end(); // BEGIN 바로 다음
        } else {
            // 폴백: 첫 번째 BEGIN 이후
            int beginIdx = upper.indexOf("\nBEGIN");
            if (beginIdx < 0) beginIdx = upper.indexOf("BEGIN");
            bodyStart = beginIdx + (upper.charAt(beginIdx) == '\n' ? 6 : 5);
        }

        // 2) 마지막 END 찾기 (SP 최외곽 END)
        //    줄 시작 또는 줄바꿈 뒤에 오는 마지막 END
        int lastEnd = upper.lastIndexOf("\nEND");
        if (lastEnd < 0) lastEnd = upper.length();

        String body = sql.substring(bodyStart, lastEnd);
        return body;
    }

    /**
     * 비교 조회: TEST_수수료상세_사원(신규) vs TEST_수수료상세_사원_기존(기존) 차이 반환
     * SP가 매번 기존+신규 둘 다 실행하므로, 이 메서드는 조회만 수행
     */
    public Map<String, Object> queryCompareResult(String performanceMonth) {
        Map<String, Object> result = new LinkedHashMap<>();
        try {
            String yyyymm = performanceMonth != null ? performanceMonth.replace("-", "") : null;
            if (yyyymm == null || yyyymm.length() < 6) {
                result.put("result", false);
                result.put("message", "업적년월을 지정해주세요.");
                return result;
            }
            yyyymm = yyyymm.substring(0, 6);

            // 건수 조회
            int newCount = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TEST_수수료상세_사원 WHERE 업적년월 = ?", Integer.class, yyyymm);
            int legacyCount = jdbcTemplate.queryForObject(
                    "SELECT COUNT(*) FROM TEST_수수료상세_사원_기존 WHERE 업적년월 = ?", Integer.class, yyyymm);

            if (newCount == 0 && legacyCount == 0) {
                result.put("result", false);
                result.put("message", "데이터가 없습니다. 먼저 수수료집계를 실행해주세요.");
                return result;
            }

            // FC 금액 합계 비교
            Map<String, Object> newSum = jdbcTemplate.queryForMap(
                    "SELECT ISNULL(SUM(지급액),0) as total, COUNT(DISTINCT 사원코드) as empCnt " +
                    "FROM TEST_수수료상세_사원 WHERE 업적년월 = ? AND 수수료구분 = 'FC'", yyyymm);
            Map<String, Object> legacySum = jdbcTemplate.queryForMap(
                    "SELECT ISNULL(SUM(지급액),0) as total, COUNT(DISTINCT 사원코드) as empCnt " +
                    "FROM TEST_수수료상세_사원_기존 WHERE 업적년월 = ? AND 수수료구분 = 'FC'", yyyymm);

            // OV 금액 합계 비교
            Map<String, Object> newOV = jdbcTemplate.queryForMap(
                    "SELECT ISNULL(SUM(지급액),0) as total, COUNT(*) as cnt " +
                    "FROM TEST_수수료상세_사원 WHERE 업적년월 = ? AND 수수료구분 <> 'FC'", yyyymm);
            Map<String, Object> legacyOV = jdbcTemplate.queryForMap(
                    "SELECT ISNULL(SUM(지급액),0) as total, COUNT(*) as cnt " +
                    "FROM TEST_수수료상세_사원_기존 WHERE 업적년월 = ? AND 수수료구분 <> 'FC'", yyyymm);

            // 사원별 FC합계 차이
            List<Map<String, Object>> diffs = jdbcTemplate.queryForList(
                    "SELECT ISNULL(a.사원코드, b.사원코드) as 사원코드, " +
                    "  ISNULL(a.fc합계,0) as 신규FC, ISNULL(b.fc합계,0) as 기존FC, " +
                    "  ISNULL(a.fc합계,0) - ISNULL(b.fc합계,0) as 차이 " +
                    "FROM (SELECT 사원코드, SUM(지급액) as fc합계 FROM TEST_수수료상세_사원 " +
                    "      WHERE 업적년월 = ? AND 수수료구분 = 'FC' GROUP BY 사원코드) a " +
                    "FULL OUTER JOIN " +
                    "     (SELECT 사원코드, SUM(지급액) as fc합계 FROM TEST_수수료상세_사원_기존 " +
                    "      WHERE 업적년월 = ? AND 수수료구분 = 'FC' GROUP BY 사원코드) b " +
                    "ON a.사원코드 = b.사원코드 " +
                    "WHERE ABS(ISNULL(a.fc합계,0) - ISNULL(b.fc합계,0)) > 1 " +
                    "ORDER BY ABS(ISNULL(a.fc합계,0) - ISNULL(b.fc합계,0)) DESC",
                    yyyymm, yyyymm);

            result.put("result", true);
            result.put("message", String.format("비교 조회 완료 — 신규 %d건 vs 기존 %d건", newCount, legacyCount));
            result.put("newCount", newCount);
            result.put("legacyCount", legacyCount);
            result.put("newFcTotal", newSum.get("total"));
            result.put("newFcEmpCnt", newSum.get("empCnt"));
            result.put("legacyFcTotal", legacySum.get("total"));
            result.put("legacyFcEmpCnt", legacySum.get("empCnt"));
            result.put("newOvTotal", newOV.get("total"));
            result.put("newOvCount", newOV.get("cnt"));
            result.put("legacyOvTotal", legacyOV.get("total"));
            result.put("legacyOvCount", legacyOV.get("cnt"));
            result.put("fcDiffs", diffs);
            result.put("fcDiffCount", diffs.size());

            // 사원별 OV합계 차이
            List<Map<String, Object>> ovDiffs = jdbcTemplate.queryForList(
                    "SELECT ISNULL(a.사원코드, b.사원코드) as 사원코드, " +
                    "  ISNULL(a.ov건수,0) as 신규건수, ISNULL(b.ov건수,0) as 기존건수, " +
                    "  ISNULL(a.ov건수,0) - ISNULL(b.ov건수,0) as 건수차이, " +
                    "  ISNULL(a.ov합계,0) as 신규OV, ISNULL(b.ov합계,0) as 기존OV, " +
                    "  ISNULL(a.ov합계,0) - ISNULL(b.ov합계,0) as 금액차이 " +
                    "FROM (SELECT 사원코드, COUNT(*) as ov건수, SUM(지급액) as ov합계 FROM TEST_수수료상세_사원 " +
                    "      WHERE 업적년월 = ? AND 수수료구분 <> 'FC' GROUP BY 사원코드) a " +
                    "FULL OUTER JOIN " +
                    "     (SELECT 사원코드, COUNT(*) as ov건수, SUM(지급액) as ov합계 FROM TEST_수수료상세_사원_기존 " +
                    "      WHERE 업적년월 = ? AND 수수료구분 <> 'FC' GROUP BY 사원코드) b " +
                    "ON a.사원코드 = b.사원코드 " +
                    "WHERE ABS(ISNULL(a.ov합계,0) - ISNULL(b.ov합계,0)) > 1 " +
                    "ORDER BY ABS(ISNULL(a.ov합계,0) - ISNULL(b.ov합계,0)) DESC",
                    yyyymm, yyyymm);
            result.put("ovDiffs", ovDiffs);
            result.put("ovDiffCount", ovDiffs.size());

            // row 단위 diff는 사원 클릭 시 개별 조회 (queryCompareEmployeeDetail)

            // ── 수수료집계_사원 비교 (집계 테이블) ──
            try {
                int newSumCount = jdbcTemplate.queryForObject(
                        "SELECT COUNT(*) FROM TEST_수수료집계_사원 WHERE 업적년월 = ?", Integer.class, yyyymm);
                int legacySumCount = jdbcTemplate.queryForObject(
                        "SELECT COUNT(*) FROM TEST_수수료집계_사원_기존 WHERE 업적년월 = ?", Integer.class, yyyymm);
                result.put("newSummaryCount", newSumCount);
                result.put("legacySummaryCount", legacySumCount);

                // 사원별 실지급액 차이 (FULL OUTER JOIN)
                List<Map<String, Object>> summaryDiffs = jdbcTemplate.queryForList(
                        "SELECT ISNULL(a.사원코드, b.사원코드) as 사원코드, " +
                        "  ISNULL(a.실지급액,0) as 신규실지급액, ISNULL(b.실지급액,0) as 기존실지급액, " +
                        "  ISNULL(a.실지급액,0) - ISNULL(b.실지급액,0) as 실지급액차이, " +
                        "  ISNULL(a.지급수수료,0) as 신규지급수수료, ISNULL(b.지급수수료,0) as 기존지급수수료, " +
                        "  ISNULL(a.지급수수료,0) - ISNULL(b.지급수수료,0) as 지급수수료차이, " +
                        "  ISNULL(a.환수수수료,0) as 신규환수수수료, ISNULL(b.환수수수료,0) as 기존환수수수료, " +
                        "  ISNULL(a.환수수수료,0) - ISNULL(b.환수수수료,0) as 환수수수료차이, " +
                        "  CASE WHEN a.사원코드 IS NULL THEN '기존만' WHEN b.사원코드 IS NULL THEN '신규만' ELSE '양쪽' END as 존재구분 " +
                        "FROM (SELECT 사원코드, 실지급액, 지급수수료, 환수수수료 FROM TEST_수수료집계_사원 WHERE 업적년월 = ?) a " +
                        "FULL OUTER JOIN " +
                        "     (SELECT 사원코드, 실지급액, 지급수수료, 환수수수료 FROM TEST_수수료집계_사원_기존 WHERE 업적년월 = ?) b " +
                        "ON a.사원코드 = b.사원코드 " +
                        "WHERE ABS(ISNULL(a.실지급액,0) - ISNULL(b.실지급액,0)) > 1 " +
                        "   OR a.사원코드 IS NULL OR b.사원코드 IS NULL " +
                        "ORDER BY ABS(ISNULL(a.실지급액,0) - ISNULL(b.실지급액,0)) DESC",
                        yyyymm, yyyymm);
                result.put("summaryDiffs", summaryDiffs);
                result.put("summaryDiffCount", summaryDiffs.size());
            } catch (Exception ex) {
                log.warn("[QueryCompare] 집계 비교 실패 (테이블 없을 수 있음): {}", ex.getMessage());
                result.put("summaryDiffs", List.of());
                result.put("summaryDiffCount", 0);
            }

            // 사원명 + 조직 enrichment
            enrichDiffsWithEmployeeInfo(diffs, yyyymm);
            enrichDiffsWithEmployeeInfo(ovDiffs, yyyymm);
            @SuppressWarnings("unchecked")
            List<Map<String, Object>> sDiffs = (List<Map<String, Object>>) result.get("summaryDiffs");
            if (sDiffs != null && !sDiffs.isEmpty()) {
                enrichDiffsWithEmployeeInfo(sDiffs, yyyymm);
            }
        } catch (Exception e) {
            log.error("[QueryCompare] 실패", e);
            result.put("result", false);
            result.put("message", "비교 조회 실패: " + e.getMessage());
        }
        return result;
    }

    /**
     * 특정 사원의 수수료상세 row 단위 diff.
     * 수수료집계구분은 SP 실행마다 달라지므로 매칭 키로 사용 불가.
     * 매칭 키: 사원코드 + 증권번호 + 회차 + 수수료구분명 + ROW_NUMBER(지급액순)
     */
    public Map<String, Object> queryCompareEmployeeDetail(String performanceMonth, String employeeCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        String yyyymm = performanceMonth != null ? performanceMonth.replace("-", "") : "";
        if (yyyymm.length() < 6 || employeeCode == null || employeeCode.isBlank()) {
            response.put("result", false);
            response.put("message", "업적년월/사원코드 필수");
            return response;
        }
        yyyymm = yyyymm.substring(0, 6);
        try {
            String filterCond = "(사원코드 = @emp OR 수금사원코드 = @emp)";
            // CTE: ROW_NUMBER로 같은 (사원+증번+회차+구분명) 내 행 순서 부여
            // 수수료구분명 정규화: 기존 SP는 수수료구분='팀장'/수수료구분명='', 신규 SP는 수수료구분='관리자'/수수료구분명='팀장수수료'
            // → 기존의 '팀장'→'팀장수수료', '지점장'→'지점장수수료', '본부장'→'본부장수수료'로 매핑하여 JOIN
            String matchKey = "CASE WHEN 수수료구분 IN (N'팀장',N'지점장',N'본부장') THEN 수수료구분 + N'수수료' ELSE ISNULL(수수료구분명,'') END";
            String sql =
                    "DECLARE @ym VARCHAR(6) = ?, @emp VARCHAR(20) = ?; " +
                    "WITH a AS (" +
                    "  SELECT 사원코드, 수금사원코드, 증권번호, 회차, 수수료구분, 수수료구분명, 수수료집계구분, 지급액, 지급율, 계약일자, 제휴사, ISNULL(정률규정SEQ,0) as 정률규정SEQ," +
                    "    " + matchKey + " as match_key," +
                    "    ROW_NUMBER() OVER (PARTITION BY 사원코드, 증권번호, 회차, " + matchKey + " ORDER BY 지급액) as rn" +
                    "  FROM TEST_수수료상세_사원 WHERE 업적년월 = @ym AND " + filterCond +
                    "), b AS (" +
                    "  SELECT 사원코드, 수금사원코드, 증권번호, 회차, 수수료구분, 수수료구분명, 수수료집계구분, 지급액, 지급율, 계약일자, 제휴사, ISNULL(정률규정SEQ,0) as 정률규정SEQ," +
                    "    " + matchKey + " as match_key," +
                    "    ROW_NUMBER() OVER (PARTITION BY 사원코드, 증권번호, 회차, " + matchKey + " ORDER BY 지급액) as rn" +
                    "  FROM TEST_수수료상세_사원_기존 WHERE 업적년월 = @ym AND " + filterCond +
                    ") " +
                    // 신규 기준 LEFT JOIN
                    "SELECT a.사원코드, a.수금사원코드, a.증권번호, a.회차," +
                    "  a.수수료구분, a.수수료구분명, ISNULL(a.수수료집계구분,'') as 수수료집계구분," +
                    "  a.지급액 as 신규지급액, b.지급액 as 기존지급액," +
                    "  ISNULL(a.지급액,0) - ISNULL(b.지급액,0) as 지급액차이," +
                    "  a.지급율 as 신규지급율, b.지급율 as 기존지급율," +
                    "  ISNULL(a.계약일자,'') as 계약일자, ISNULL(a.제휴사,'') as 보험사코드," +
                    "  a.정률규정SEQ as 정률규정SEQ," +
                    "  CASE WHEN b.rn IS NULL THEN '신규만' ELSE '양쪽' END as 존재구분 " +
                    "FROM a LEFT JOIN b ON a.사원코드=b.사원코드 AND a.증권번호=b.증권번호 AND a.회차=b.회차 AND a.match_key=b.match_key AND a.rn=b.rn " +
                    "WHERE b.rn IS NULL OR ABS(ISNULL(a.지급액,0) - ISNULL(b.지급액,0)) > 1 " +
                    "UNION ALL " +
                    // 기존에만 있는 row
                    "SELECT b.사원코드, b.수금사원코드, b.증권번호, b.회차," +
                    "  b.수수료구분, b.수수료구분명, ISNULL(b.수수료집계구분,'') as 수수료집계구분," +
                    "  NULL as 신규지급액, b.지급액 as 기존지급액," +
                    "  0 - ISNULL(b.지급액,0) as 지급액차이," +
                    "  NULL as 신규지급율, b.지급율 as 기존지급율," +
                    "  ISNULL(b.계약일자,'') as 계약일자, ISNULL(b.제휴사,'') as 보험사코드," +
                    "  0 as 정률규정SEQ," +
                    "  '기존만' as 존재구분 " +
                    "FROM b " +
                    "WHERE NOT EXISTS (SELECT 1 FROM a WHERE a.사원코드=b.사원코드 AND a.증권번호=b.증권번호 AND a.회차=b.회차 AND a.match_key=b.match_key AND a.rn=b.rn) " +
                    "ORDER BY 증권번호, 회차, 수수료구분명";
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql, yyyymm, employeeCode);
            // 사원명/수금사원명 enrichment
            enrichDetailWithNames(rows, yyyymm);
            response.put("result", true);
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("[QueryCompareEmpDetail] 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
        }
        return response;
    }

    /**
     * diff 리스트의 각 행에 사원명/조직 추가.
     * 사원마스터에서 사원명, SY_마감_점포마스터(최신월도)에서 점포명을 조회하여 enrichment.
     */
    private void enrichDiffsWithEmployeeInfo(List<Map<String, Object>> diffs, String yyyymm) {
        if (diffs == null || diffs.isEmpty()) return;
        try {
            Set<String> empCodes = diffs.stream()
                    .map(d -> (String) d.get("사원코드"))
                    .filter(Objects::nonNull)
                    .collect(Collectors.toSet());
            if (empCodes.isEmpty()) return;

            String placeholders = empCodes.stream().map(c -> "?").collect(Collectors.joining(","));
            List<Object> params = new ArrayList<>();
            params.add(yyyymm);
            params.addAll(empCodes);

            // SY_마감_사원마스터 우선, 없으면 사원마스터 폴백
            List<Map<String, Object>> emps = jdbcTemplate.queryForList(
                    "SELECT e.사원코드, e.사원명, ISNULL(s.점포명,'') as 조직 " +
                    "FROM 사원마스터$$ e " +
                    "LEFT JOIN SY_마감_점포마스터 s ON e.직상점포 = s.점포코드 AND s.업적년월 = ? " +
                    "WHERE e.사원코드 IN (" + placeholders + ")",
                    params.toArray());

            Map<String, String[]> empInfo = new HashMap<>();
            for (Map<String, Object> emp : emps) {
                String code = (String) emp.get("사원코드");
                String name = emp.get("사원명") != null ? emp.get("사원명").toString() : "";
                String org = emp.get("조직") != null ? emp.get("조직").toString() : "";
                empInfo.put(code, new String[]{name, org});
            }

            for (Map<String, Object> d : diffs) {
                String code = (String) d.get("사원코드");
                String[] info = empInfo.getOrDefault(code, new String[]{"", ""});
                d.put("사원명", info[0]);
                d.put("조직", info[1]);
            }
        } catch (Exception ex) {
            log.warn("[QueryCompare] 사원명/조직 enrichment 실패: {}", ex.getMessage());
        }
    }

    private void enrichDetailWithNames(List<Map<String, Object>> rows, String yyyymm) {
        if (rows == null || rows.isEmpty()) return;
        try {
            Set<String> allCodes = new HashSet<>();
            for (Map<String, Object> r : rows) {
                if (r.get("사원코드") != null) allCodes.add(r.get("사원코드").toString());
                if (r.get("수금사원코드") != null) allCodes.add(r.get("수금사원코드").toString());
            }
            allCodes.remove("");
            if (allCodes.isEmpty()) return;

            String ph = allCodes.stream().map(c -> "?").collect(Collectors.joining(","));
            List<Map<String, Object>> emps = jdbcTemplate.queryForList(
                    "SELECT 사원코드, 사원명 FROM 사원마스터$$ WHERE 사원코드 IN (" + ph + ")",
                    allCodes.toArray());
            Map<String, String> nameMap = new HashMap<>();
            for (Map<String, Object> e : emps) {
                nameMap.put(e.get("사원코드").toString(), e.get("사원명") != null ? e.get("사원명").toString() : "");
            }

            // 보험사명 조회 (SY_HRCODE: CD_CODE=보험사코드, NM_CODE=보험사명)
            Set<String> insurerCodes = rows.stream()
                    .map(r -> r.get("보험사코드") != null ? r.get("보험사코드").toString() : "")
                    .filter(s -> !s.isEmpty()).collect(Collectors.toSet());
            Map<String, String> insurerMap = new HashMap<>();
            if (!insurerCodes.isEmpty()) {
                String ph2 = insurerCodes.stream().map(c -> "?").collect(Collectors.joining(","));
                List<Map<String, Object>> insurers = jdbcTemplate.queryForList(
                        "SELECT CD_CODE, NM_CODE FROM SY_HRCODE WHERE CD_CODE IN (" + ph2 + ")",
                        insurerCodes.toArray());
                for (Map<String, Object> ins : insurers) {
                    insurerMap.put(ins.get("CD_CODE").toString(), ins.get("NM_CODE") != null ? ins.get("NM_CODE").toString() : "");
                }
            }

            for (Map<String, Object> r : rows) {
                String empCode = r.get("사원코드") != null ? r.get("사원코드").toString() : "";
                String colCode = r.get("수금사원코드") != null ? r.get("수금사원코드").toString() : "";
                String insCode = r.get("보험사코드") != null ? r.get("보험사코드").toString() : "";
                r.put("사원명", nameMap.getOrDefault(empCode, ""));
                r.put("수금사원명", nameMap.getOrDefault(colCode, ""));
                r.put("보험사명", insurerMap.getOrDefault(insCode, ""));
            }
        } catch (Exception ex) {
            log.warn("[enrichDetailWithNames] 실패: {}", ex.getMessage());
        }
    }

    public Map<String, Object> searchCommissionDetailTest(String performanceMonth, String employeeCode, String mode) {
        Map<String, Object> response = new LinkedHashMap<>();
        String tableName = "기존".equals(mode) ? "TEST_수수료상세_사원_기존" : "TEST_수수료상세_사원";
        try {
            StringBuilder sql = new StringBuilder("SELECT * FROM " + tableName + " WHERE 1=1");
            List<Object> params = new ArrayList<>();
            if (performanceMonth != null && !performanceMonth.isBlank()) { sql.append(" AND 업적년월 = ?"); params.add(performanceMonth); }
            if (employeeCode != null && !employeeCode.isBlank()) { sql.append(" AND 사원코드 = ?"); params.add(employeeCode); }
            sql.append(" ORDER BY 사원코드, 수수료명");
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), params.toArray());
            response.put("result", true);
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    /**
     * 수수료상세 피벗 조회: FC행 기준으로 OV(팀장/지점장/본부장)를 한 행으로 합침.
     * 엑셀 출력용 — 증권번호별 1행.
     */
    public Map<String, Object> searchCommissionDetailPivot(String performanceMonth, String mode) {
        Map<String, Object> response = new LinkedHashMap<>();
        String tableName = "기존".equals(mode) ? "TEST_수수료상세_사원_기존" : "TEST_수수료상세_사원";
        try {
            // FC행과 OV행을 ROW_NUMBER로 1:1 매칭 (같은 증번+회차에 여러 건일 때 SUM 방지)
            String sql = "WITH fc_rn AS ("
                + " SELECT *, ROW_NUMBER() OVER (PARTITION BY 수금사원코드, 증권번호, 회차 ORDER BY 수수료집계구분) as rn"
                + " FROM " + tableName
                + " WHERE 업적년월 = ? AND 사원코드 = 수금사원코드"
                + "), ov_rn AS ("
                + " SELECT *, ROW_NUMBER() OVER (PARTITION BY 수금사원코드, 증권번호, 회차, 수수료구분명 ORDER BY 수수료집계구분) as rn"
                + " FROM " + tableName
                + " WHERE 업적년월 = ? AND 사원코드 <> 수금사원코드"
                + ")"
                + " SELECT"
                + " fc.수금사원코드 AS 사원코드, e_fc.사원명,"
                + " h.NM_CODE AS 보험사, fc.증권번호, fc.계약일자, fc.상품명,"
                + " fc.납입보험료 AS 보험료, fc.환산보험료,"
                + " fc.회차 AS 지급회차, fc.지급액 AS 지급수수료,"
                + " NULL AS 사업단장코드, NULL AS 사업단장명,"
                + " ov_hq.사원코드 AS 지사장코드, e_hq.사원명 AS 지사장명,"
                + " ov_pt.사원코드 AS 지점장코드, e_pt.사원명 AS 지점장명,"
                + " ov_tm.사원코드 AS 팀장코드, e_tm.사원명 AS 팀장명,"
                + " NULL AS 사업단장수수료,"
                + " ov_hq.지급액 AS 지사장수수료, ov_pt.지급액 AS 지점장수수료, ov_tm.지급액 AS 팀장수수료,"
                + " fc.계약자 AS 계약자명, fc.상품종류,"
                + " fc.수수료구분명 AS 구분, fc.계약상태 AS 상태, fc.비고,"
                + " s_hq.점포명 AS 본부, s_pt.점포명 AS 지점,"
                + " COALESCE(s_ct.점포명, s_tm.점포명) AS 팀"
                + " FROM fc_rn fc"
                + " LEFT JOIN ov_rn ov_tm ON ov_tm.수금사원코드=fc.수금사원코드 AND ov_tm.증권번호=fc.증권번호 AND ov_tm.회차=fc.회차 AND ov_tm.수수료구분명=N'팀장수수료' AND ov_tm.rn=fc.rn"
                + " LEFT JOIN ov_rn ov_pt ON ov_pt.수금사원코드=fc.수금사원코드 AND ov_pt.증권번호=fc.증권번호 AND ov_pt.회차=fc.회차 AND ov_pt.수수료구분명=N'지점장수수료' AND ov_pt.rn=fc.rn"
                + " LEFT JOIN ov_rn ov_hq ON ov_hq.수금사원코드=fc.수금사원코드 AND ov_hq.증권번호=fc.증권번호 AND ov_hq.회차=fc.회차 AND ov_hq.수수료구분명=N'본부장수수료' AND ov_hq.rn=fc.rn"
                + " LEFT JOIN 사원마스터 e_fc ON fc.수금사원코드=e_fc.사원코드 COLLATE Korean_Wansung_CI_AS"
                + " LEFT JOIN 사원마스터 e_tm ON ov_tm.사원코드=e_tm.사원코드 COLLATE Korean_Wansung_CI_AS"
                + " LEFT JOIN 사원마스터 e_pt ON ov_pt.사원코드=e_pt.사원코드 COLLATE Korean_Wansung_CI_AS"
                + " LEFT JOIN 사원마스터 e_hq ON ov_hq.사원코드=e_hq.사원코드 COLLATE Korean_Wansung_CI_AS"
                + " LEFT JOIN SY_HRCODE h ON fc.제휴사=h.CD_CODE COLLATE Korean_Wansung_CI_AS AND h.CL_CODE='IS01'"
                + " LEFT JOIN 점포마스터 s_hq ON fc.지사코드=s_hq.점포코드 COLLATE Korean_Wansung_CI_AS"
                + " LEFT JOIN 점포마스터 s_pt ON fc.지점코드=s_pt.점포코드 COLLATE Korean_Wansung_CI_AS"
                + " LEFT JOIN 점포마스터 s_ct ON fc.센터코드=s_ct.점포코드 COLLATE Korean_Wansung_CI_AS"
                + " LEFT JOIN 점포마스터 s_tm ON fc.팀코드=s_tm.점포코드 COLLATE Korean_Wansung_CI_AS"
                + " ORDER BY fc.수금사원코드, fc.증권번호, fc.회차, fc.rn";
            List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql, performanceMonth, performanceMonth);
            response.put("result", true);
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    public Map<String, Object> searchCommissionSummaryTest(String performanceMonth,
                                                            String employeeCode,
                                                            String storeCode,
                                                            String activeOnly) {
        return searchCommissionSummaryTest(performanceMonth, employeeCode, storeCode, activeOnly, null);
    }

    public Map<String, Object> searchCommissionSummaryTest(String performanceMonth,
                                                            String employeeCode,
                                                            String storeCode,
                                                            String activeOnly,
                                                            String mode) {
        Map<String, Object> response = new LinkedHashMap<>();
        String tableName = "기존".equals(mode) ? "TEST_수수료집계_사원_기존" : "TEST_수수료집계_사원";
        try {
            StringBuilder sql = new StringBuilder(
                    "SELECT t.*, e.사원명, e.재직구분 FROM " + tableName + " t " +
                    "LEFT JOIN 사원마스터 e ON t.사원코드 = e.사원코드 COLLATE Korean_Wansung_CI_AS WHERE 1=1");
            List<Object> params = new ArrayList<>();
            if (performanceMonth != null && !performanceMonth.isBlank()) { sql.append(" AND t.업적년월 = ?"); params.add(performanceMonth); }
            if (employeeCode != null && !employeeCode.isBlank()) { sql.append(" AND t.사원코드 = ?"); params.add(employeeCode); }
            if (storeCode != null && !storeCode.isBlank()) { sql.append(" AND t.본부코드 = ?"); params.add(storeCode); }
            if ("Y".equals(activeOnly)) { sql.append(" AND (e.재직구분 IS NULL OR e.재직구분 IN ('001','100'))"); }
            sql.append(" ORDER BY t.사원코드");

            List<Map<String, Object>> rows = jdbcTemplate.queryForList(sql.toString(), params.toArray());
            List<Map<String, Object>> resultList = new ArrayList<>();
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
                resultList.add(row);
            }
            response.put("result", true);
            response.put("content", resultList);
            response.put("totalElements", resultList.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }

    public Map<String, Object> clearAllTestTables() {
        Map<String, Object> response = new LinkedHashMap<>();
        String[] tables = {
                "TEST_수수료계약업로드_수입", "TEST_Pay_수수료_예외처리2",
                "TEST_수수료상세_사원", "TEST_수수료상세_사원_기존",
                "TEST_수수료집계_사원", "TEST_수수료집계_사원_기존",
                "TEST_Pay_증권번호별수수료", "TEST_미환수마스터",
                "TEST_수수료기유지지급액업로드", "TEST_수수료적립",
                "TEST_수수료기유지지급액업로드_시책",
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

    public Map<String, Object> clearSingleTestTable(String tableName) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            int count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM [" + tableName + "]", Integer.class);
            jdbcTemplate.execute("TRUNCATE TABLE [" + tableName + "]");
            log.info("[CommissionUpload] 개별 테이블 초기화: {} ({}건)", tableName, count);
            response.put("result", true);
            response.put("message", String.format("%s 초기화 완료: %d건 삭제", tableName, count));
            response.put("deletedCount", count);
        } catch (Exception e) {
            log.error("[CommissionUpload] 개별 테이블 초기화 실패: {}", tableName, e);
            response.put("result", false);
            response.put("message", "초기화 실패: " + e.getMessage());
        }
        return response;
    }


    // ═══════════════════════════════════════════════════════════════
    //  유틸리티
    // ═══════════════════════════════════════════════════════════════

    private static String s(String val) { return val != null ? val : ""; }

    /** MSSQL varchar(maxBytes)에 맞춰 truncate (한글 2바이트 기준) */
    private static String truncVarchar(String val, int maxBytes) {
        if (val == null) return "";
        val = val.trim();
        int bytes = 0;
        for (int i = 0; i < val.length(); i++) {
            bytes += val.charAt(i) > 0x7F ? 2 : 1;
            if (bytes > maxBytes) return val.substring(0, i);
        }
        return val;
    }

    private static String def(String val, String defaultVal) {
        return (val != null && !val.isBlank()) ? val.trim() : defaultVal;
    }

    private static String zeroToEmpty(String val) {
        if (val == null) return "";
        String trimmed = val.trim();
        return "0".equals(trimmed) ? "" : trimmed;
    }

    /** 문자열 → BigDecimal (콤마 제거, null/빈값 → 0) */
    private static BigDecimal toNum(String val) {
        if (val == null || val.isBlank()) return BigDecimal.ZERO;
        try {
            return new BigDecimal(val.replace(",", "").trim());
        } catch (NumberFormatException e) {
            return BigDecimal.ZERO;
        }
    }

    /** 문자열 → BigDecimal (소수점 유지, SP의 NUMERIC(18,3) 대응) */
    private static BigDecimal toNumDecimal(String val) {
        if (val == null || val.isBlank()) return BigDecimal.ZERO;
        try {
            return new BigDecimal(val.replace(",", "").trim());
        } catch (NumberFormatException e) {
            return BigDecimal.ZERO;
        }
    }

    /** 문자열 → int (null/빈값 → 0) */
    private static int toInt(String val) {
        if (val == null || val.isBlank()) return 0;
        try {
            return (int) Math.round(Double.parseDouble(val.replace(",", "").trim()));
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private String mapEmploymentStatus(Object val) {
        if (val == null) return "";
        String v = val.toString();
        if ("001".equals(v) || "100".equals(v)) return "재직";
        if ("002".equals(v) || "300".equals(v)) return "퇴직";
        return v;
    }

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

    /** 사원마스터V 전체를 1회 조회하여 사원코드→[본부, 지점, 센터] 매핑 */
    private Map<String, String[]> loadEmployeeOrgMap() {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                "SELECT 사원코드, ISNULL(본부,'') AS 본부, ISNULL(지점,'') AS 지점, ISNULL(센터,'') AS 센터 FROM 사원마스터V (NOLOCK)");
        Map<String, String[]> map = new HashMap<>(rows.size());
        for (Map<String, Object> r : rows) {
            String code = (String) r.get("사원코드");
            if (code != null) {
                map.put(code.trim(), new String[]{
                        ((String) r.get("본부")).trim(),
                        ((String) r.get("지점")).trim(),
                        ((String) r.get("센터")).trim()
                });
            }
        }
        return map;
    }

    private Object[] parseRowToParams(Row row, String applyMonth,
                                       String registrar, Timestamp ts,
                                       Map<String, String> insurerNameToCode) {
        String rawInsurer = getCellString(row, 4);
        String insurerCode = rawInsurer;
        if (rawInsurer != null && !rawInsurer.startsWith("ISR")) {
            String mapped = insurerNameToCode.get(rawInsurer.trim());
            if (mapped != null) {
                insurerCode = mapped;
            }
        }

        return new Object[]{
                applyMonth,                       // 적용월
                getCellString(row, 0),            // 수금사원
                getCellString(row, 2),            // 수수료직급
                getCellString(row, 3),            // 계약일자
                insurerCode,                      // 보험사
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
                (registrar != null && !registrar.isBlank()) ? registrar : "M432164", // 등록자 (미지정 시 기본값)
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
                    return DATA_FORMATTER.formatCellValue(cell);
                }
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

    // ═══════════════════════════════════════════════════════════════
    //  시책명세서(조직) — GROUP BY 조직별 요약 조회
    // ═══════════════════════════════════════════════════════════════

    public Map<String, Object> searchSichaekOrgSummary(
            String performanceMonth, String performanceMonthTo,
            String storeCode, String employeeCode, boolean activeOnly) {

        Map<String, Object> response = new LinkedHashMap<>();
        long t0 = System.currentTimeMillis();

        try {
            // 조직필터 → 사원코드 Set
            storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
            Set<String> employeeCodes = null;
            if (storeCode != null && !storeCode.isBlank()) {
                employeeCodes = activeOnly
                        ? closingDataCacheService.getOrgEmployeeCodes(storeCode)
                        : closingDataCacheService.getOrgEmployeeCodes(storeCode, true);
            }

            // QueryDSL GROUP BY 조회
            List<Map<String, Object>> rows = sichaekUploadQdslRepository.searchOrgSummary(
                    performanceMonth, performanceMonthTo, employeeCodes, employeeCode);

            // 재직 필터 (조직필터 미사용 + activeOnly인 경우)
            if (activeOnly && employeeCodes == null) {
                rows.removeIf(m -> {
                    String ec = (String) m.get("employeeCode");
                    return !closingDataCacheService.isActive(ec);
                });
            }

            // enrichment: 사원명, 재직 상태
            var empMap = closingDataCacheService.getEmployeeMap();
            for (Map<String, Object> m : rows) {
                String ec = (String) m.get("employeeCode");
                var emp = empMap.get(ec);
                m.put("employeeName", emp != null ? emp.getEmployeeName() : ec);
                m.put("employmentStatus", closingDataCacheService.isActive(ec) ? "재직" : "해촉");
            }

            long elapsed = System.currentTimeMillis() - t0;
            log.info("[SichaekOrgSummary] {}건, {}ms, storeCode={}, activeOnly={}",
                    rows.size(), elapsed, storeCode, activeOnly);

            response.put("result", true);
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("[SichaekOrgSummary] 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }

        return response;
    }

    // ═══════════════════════════════════════════════════════════════
    //  시책명세서(조직) 상세 — 사원별 개별 계약 건 조회
    // ═══════════════════════════════════════════════════════════════

    public Map<String, Object> searchSichaekOrgDetail(String performanceMonth, String employeeCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            var entities = sichaekUploadRepository.findByClosingAndCollectionEmployeeCode(performanceMonth, employeeCode);

            var empMap = closingDataCacheService.getEmployeeMap();
            var emp = empMap.get(employeeCode);
            String employeeName = emp != null ? emp.getEmployeeName() : employeeCode;

            List<Map<String, Object>> rows = new ArrayList<>();
            for (var e : entities) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("closing", e.getClosing());
                m.put("seq", e.getSeq());
                m.put("insuranceCompanyCode", e.getInsuranceCompanyCode());
                m.put("policyNumber", e.getPolicyNumber());
                m.put("contractDate", e.getContractDate());
                m.put("productName", e.getProductName());
                m.put("premium", e.getPremium());
                m.put("convertedPremium", e.getConvertedPremium());
                m.put("paymentInstallment", e.getPaymentInstallment());
                m.put("paidCommission", e.getPaidCommission());
                m.put("businessUnitCodeCommission", e.getBusinessUnitCodeCommission());
                m.put("branchManagerCommission", e.getBranchManagerCommission());
                m.put("subBranchCodeCommission", e.getSubBranchCodeCommission());
                m.put("teamCommission", e.getTeamCommission());
                m.put("contractorName", e.getContractorName());
                m.put("productCategory", e.getProductCategory());
                m.put("contractStatus", e.getContractStatus());
                m.put("category", e.getCategory());
                m.put("remarks", e.getRemarks());
                rows.add(m);
            }

            response.put("result", true);
            response.put("employeeCode", employeeCode);
            response.put("employeeName", employeeName);
            response.put("performanceMonth", performanceMonth);
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("[SichaekOrgDetail] 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }
}
