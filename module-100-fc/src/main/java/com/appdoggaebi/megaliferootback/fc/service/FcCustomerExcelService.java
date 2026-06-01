package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerExcelUploadResult;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.VerticalAlignment;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 고객 엑셀 다운로드(필터·양식)·업로드 서비스.
 *
 * 정책:
 * - 다운로드: 현재 필터/검색/정렬 그대로 적용 (A1)
 * - 업로드: 실패 행 skip + 결과 리포트 (B2). 휴대전화 중복 허용 (C2). 최대 1000행 (D).
 * - 컬럼 13개 (상담예정일시 제거 — 웹에서만 입력)
 * - 순서: 이름/휴대전화/생년월일/DB유형/성별/진행상태/직업/이메일/지역/기본주소/상세주소/태그/메모
 * - 필수 4: 이름·휴대전화·생년월일·DB유형
 * - DB유형은 표시명만 (환급금/지문적성/...), 매칭 안되면 '기타db' 폴백
 * - 기본주소 있으면 업로드 시 자동 geocode (실패 시 lat/lng=null로 등록)
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcCustomerExcelService {

    /** 컬럼 순서 — 이 인덱스 그대로 parseRow/buildWorkbook 양쪽에서 사용. */
    static final List<String> COLUMNS = List.of(
            "이름", "휴대전화", "생년월일", "DB유형", "성별", "진행상태",
            "직업", "이메일", "지역", "기본주소", "상세주소",
            "태그", "메모"
    );

    /** 필수 컬럼 인덱스: 이름(0), 휴대전화(1), 생년월일(2), DB유형(3). */
    private static final Set<Integer> REQUIRED_INDICES = Set.of(0, 1, 2, 3);

    /** 컬럼별 표시 너비 (글자 수 기준). */
    private static final int[] COLUMN_WIDTHS = {
            12,  // 이름
            16,  // 휴대전화
            13,  // 생년월일
            14,  // DB유형
            10,  // 성별 (선택)
            12,  // 진행상태 (선택)
            14,  // 직업 (선택)
            26,  // 이메일 (선택)
            18,  // 지역 (선택)
            36,  // 기본주소 (선택)
            22,  // 상세주소 (선택)
            22,  // 태그 (선택)
            32,  // 메모 (선택)
    };

    /** 양식 다운로드용 예시 5건. (컬럼 순서: 이름/휴대전화/생년월일/DB유형/성별/진행상태/직업/이메일/지역/기본주소/상세주소/태그/메모) */
    private static final String[][] SAMPLE_ROWS = {
            {"김민수", "010-1234-5678", "1985-03-15", "환급금", "남성", "진행",
             "회사원", "kim@example.com", "서울 강남구", "서울 강남구 테헤란로 152", "301호",
             "가망,VIP", "첫 상담 완료"},
            {"이지영", "010-2345-6789", "1992-07-22", "지문적성", "여성", "대기",
             "주부", "lee@example.com", "경기 성남시", "경기 성남시 분당구 판교로 256", "백현동 101호",
             "신규,재방문", "자녀 보험 문의"},
            {"박상훈", "010-3456-7890", "1978-11-08", "메가케어", "남성", "계약",
             "자영업", "", "부산 해운대구", "부산 해운대구 센텀중앙로 55", "",
             "VIP", "종신보험 검토중"},
            {"정수진", "010-4567-8901", "1995-04-30", "차금차금", "", "",
             "디자이너", "jung@example.com", "인천 남동구", "", "",
             "", ""},
            {"최태원", "010-5678-9012", "1988-09-12", "다큐상조", "남성", "진행",
             "공무원", "", "대전 유성구", "대전 유성구 대학로 99", "궁동",
             "가족계약,장기", "부모님 상조 가입 안내"},
    };

    private static final int MAX_ROWS = 1000;
    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    /** DB유형 표시명 ↔ 코드. 표시명에서 "DB" 접미 제거 (사용자 친화). */
    private static final Map<String, String> DB_TYPE_LABEL_TO_CODE = Map.of(
            "환급금", "환급금db",
            "지문적성", "지문적성db",
            "메가케어", "메가케어db",
            "차금차금", "차금차금db",
            "다큐상조", "다큐상조db",
            "기타", "기타db"
    );
    private static final Map<String, String> DB_TYPE_CODE_TO_LABEL = DB_TYPE_LABEL_TO_CODE.entrySet().stream()
            .collect(Collectors.toMap(Map.Entry::getValue, Map.Entry::getKey));
    /** 매칭 실패 시 폴백 코드. */
    private static final String DB_TYPE_FALLBACK_CODE = "기타db";

    private static final Set<String> ALLOWED_STATUSES = Set.of("대기", "진행", "계약", "취소");
    private static final Set<String> ALLOWED_GENDERS = Set.of("남성", "여성");

    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerService customerService;

    @Transactional(readOnly = true)
    public byte[] downloadFiltered(String managerCode,
                                   String progressStatus, String dbTypeCode,
                                   String keyword, String tag, String sort) {
        Page<FcCustomer> page = customerRepository.search(
                managerCode, progressStatus, dbTypeCode, keyword, tag, null,
                null, null, sort, null,
                PageRequest.of(0, 5000));
        return buildWorkbook(page.getContent(), false);
    }

    public byte[] downloadTemplate() {
        return buildWorkbook(List.of(), true);
    }

    /** 업로드 파싱 + 일괄 등록 + 결과 리포트. */
    @Transactional
    public FcCustomerExcelUploadResult upload(String managerCode, MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "파일을 선택해주세요");
        }
        String name = file.getOriginalFilename();
        if (name == null || !(name.endsWith(".xlsx") || name.endsWith(".xls"))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "xlsx 또는 xls 파일만 가능합니다");
        }

        List<FcCustomerExcelUploadResult.RowError> errors = new ArrayList<>();
        int successCount = 0;
        int rowNumberInFile;

        try (InputStream is = file.getInputStream();
             Workbook wb = new XSSFWorkbook(is)) {

            Sheet sheet = wb.getSheetAt(0);
            DataFormatter fmt = new DataFormatter();
            int lastRow = sheet.getLastRowNum();
            if (lastRow > MAX_ROWS) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "한 번에 업로드 가능한 최대 행 수는 " + MAX_ROWS + "행입니다");
            }

            for (int r = 1; r <= lastRow; r++) {
                Row row = sheet.getRow(r);
                if (row == null || isRowEmpty(row, fmt)) continue;
                rowNumberInFile = r + 1;

                // 양식 샘플 행을 그대로 두고 업로드한 경우 → silent skip
                if (isUntouchedSampleRow(row, fmt)) continue;

                try {
                    FcCustomerWriteRequest req = parseRow(row, fmt);
                    customerService.create(managerCode, req);
                    successCount++;
                } catch (ResponseStatusException e) {
                    errors.add(new FcCustomerExcelUploadResult.RowError(rowNumberInFile, e.getReason()));
                } catch (Exception e) {
                    log.warn("excel upload row {} parse error: {}", rowNumberInFile, e.getMessage());
                    errors.add(new FcCustomerExcelUploadResult.RowError(rowNumberInFile,
                            "행 파싱 오류: " + e.getMessage()));
                }
            }
        } catch (ResponseStatusException e) {
            throw e;
        } catch (IOException e) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "엑셀 파일 읽기 실패: " + e.getMessage());
        }

        return new FcCustomerExcelUploadResult(successCount, errors.size(), errors);
    }

    // ─────────── 파싱 ───────────

    private static boolean isRowEmpty(Row row, DataFormatter fmt) {
        for (int c = 0; c < COLUMNS.size(); c++) {
            String v = fmt.formatCellValue(row.getCell(c)).trim();
            if (!v.isEmpty()) return false;
        }
        return true;
    }

    /** 양식 샘플 그대로 업로드 감지 (이름+휴대전화+생년월일 일치). */
    private static boolean isUntouchedSampleRow(Row row, DataFormatter fmt) {
        String name = readString(row, fmt, 0);
        String phone = readString(row, fmt, 1);
        String birth = readString(row, fmt, 2);
        for (String[] sample : SAMPLE_ROWS) {
            if (sample[0].equals(name) && sample[1].equals(phone) && sample[2].equals(birth)) {
                return true;
            }
        }
        return false;
    }

    private FcCustomerWriteRequest parseRow(Row row, DataFormatter fmt) {
        String name = readString(row, fmt, 0);
        String phone = readString(row, fmt, 1);
        LocalDate birthDate = parseBirthDate(row, 2, fmt);
        String dbTypeLabel = readString(row, fmt, 3);
        String dbTypeCode = resolveDbTypeCode(dbTypeLabel);
        String gender = normalizeGender(readString(row, fmt, 4));
        String progressStatus = normalizeStatus(readString(row, fmt, 5));
        String occupation = nullIfBlank(readString(row, fmt, 6));
        String email = nullIfBlank(readString(row, fmt, 7));
        String region = nullIfBlank(readString(row, fmt, 8));
        String addressMain = nullIfBlank(readString(row, fmt, 9));
        String addressDetail = nullIfBlank(readString(row, fmt, 10));
        List<String> tags = parseTags(readString(row, fmt, 11));
        String memo = nullIfBlank(readString(row, fmt, 12));

        return new FcCustomerWriteRequest(
                name, phone, birthDate, gender, occupation, email,
                region, addressMain, addressDetail,
                dbTypeCode, progressStatus,
                null,  // 상담예정일시 — 엑셀 양식에서 제거됨 (웹에서만 입력)
                tags, memo,
                null, null,  // lat/lng — 엑셀 업로드는 서비스가 자체 geocode
                null, null, null  // calendarType / birthHour / birthMinute — 엑셀 미지원
        );
    }

    private static String readString(Row row, DataFormatter fmt, int col) {
        Cell c = row.getCell(col);
        if (c == null) return "";
        return fmt.formatCellValue(c).trim();
    }

    private static String nullIfBlank(String s) {
        return (s == null || s.isBlank()) ? null : s;
    }

    private static LocalDate parseBirthDate(Row row, int col, DataFormatter fmt) {
        Cell c = row.getCell(col);
        if (c == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "생년월일이 비어있습니다");
        }
        if (c.getCellType() == CellType.NUMERIC && DateUtil.isCellDateFormatted(c)) {
            return c.getLocalDateTimeCellValue().toLocalDate();
        }
        String s = fmt.formatCellValue(c).trim();
        if (s.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "생년월일이 비어있습니다");
        }
        try { return LocalDate.parse(s); } catch (DateTimeParseException ignored) {}
        if (s.length() == 8 && s.chars().allMatch(Character::isDigit)) {
            try {
                return LocalDate.of(
                        Integer.parseInt(s.substring(0, 4)),
                        Integer.parseInt(s.substring(4, 6)),
                        Integer.parseInt(s.substring(6, 8)));
            } catch (Exception ignored) {}
        }
        throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                "생년월일 형식 오류 (YYYY-MM-DD 또는 YYYYMMDD): " + s);
    }

    private static String normalizeGender(String s) {
        if (s == null || s.isBlank()) return null;
        if (!ALLOWED_GENDERS.contains(s)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "성별 값 오류 (남성/여성/빈값)");
        }
        return s;
    }

    private static String normalizeStatus(String s) {
        if (s == null || s.isBlank()) return null;
        if (!ALLOWED_STATUSES.contains(s)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "진행상태 값 오류 (대기/진행/계약/취소/빈값)");
        }
        return s;
    }

    /** DB유형 표시명 → 코드. 비어있어도 OK(기타db). 매칭 안되어도 OK(기타db). */
    private static String resolveDbTypeCode(String label) {
        if (label == null || label.isBlank()) return DB_TYPE_FALLBACK_CODE;
        String code = DB_TYPE_LABEL_TO_CODE.get(label.trim());
        return code != null ? code : DB_TYPE_FALLBACK_CODE;
    }

    /** ',' 우선 + ';' '/' 허용, 최대 3개. */
    private static List<String> parseTags(String s) {
        if (s == null || s.isBlank()) return List.of();
        return Arrays.stream(s.split("[,;/]"))
                .map(String::trim)
                .filter(t -> !t.isEmpty())
                .distinct()
                .limit(3)
                .toList();
    }

    // ─────────── 워크북 빌드 ───────────

    private byte[] buildWorkbook(List<FcCustomer> data, boolean includeSamples) {
        try (Workbook wb = new XSSFWorkbook(); ByteArrayOutputStream bos = new ByteArrayOutputStream()) {
            // 헤더 스타일 (필수=진한 파랑, 선택=연회색) + 테두리
            CellStyle requiredStyle = makeHeaderStyle(wb, IndexedColors.DARK_BLUE.getIndex(),
                    IndexedColors.WHITE.getIndex(), true);
            CellStyle optionalStyle = makeHeaderStyle(wb, IndexedColors.GREY_25_PERCENT.getIndex(),
                    IndexedColors.BLACK.getIndex(), false);

            // 샘플 행용 스타일 — 연노랑 + 이탤릭 회색 + 테두리
            CellStyle sampleStyle = wb.createCellStyle();
            Font sampleFont = wb.createFont();
            sampleFont.setItalic(true);
            sampleFont.setColor(IndexedColors.GREY_50_PERCENT.getIndex());
            sampleStyle.setFont(sampleFont);
            sampleStyle.setFillForegroundColor(IndexedColors.LIGHT_YELLOW.getIndex());
            sampleStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            applyBorders(sampleStyle);

            // 일반 데이터 행 스타일 — 테두리만
            CellStyle dataStyle = wb.createCellStyle();
            applyBorders(dataStyle);

            Sheet sheet = wb.createSheet("고객");
            applySheetSetup(sheet, requiredStyle, optionalStyle);

            int r = 1;
            if (includeSamples) {
                for (String[] row : SAMPLE_ROWS) {
                    Row r2 = sheet.createRow(r++);
                    r2.setHeightInPoints(20f);
                    for (int c = 0; c < row.length && c < COLUMNS.size(); c++) {
                        Cell cell = r2.createCell(c);
                        cell.setCellValue(row[c]);
                        cell.setCellStyle(sampleStyle);
                    }
                }
            }

            for (FcCustomer cu : data) {
                Row row = sheet.createRow(r++);
                row.setHeightInPoints(20f);
                writeCell(row, 0, cu.getName(), dataStyle);
                writeCell(row, 1, cu.getPhone(), dataStyle);
                writeCell(row, 2, cu.getBirthDate() == null ? "" : DATE_FMT.format(cu.getBirthDate()), dataStyle);
                writeCell(row, 3, DB_TYPE_CODE_TO_LABEL.getOrDefault(cu.getDbTypeCode(), cu.getDbTypeCode()), dataStyle);
                writeCell(row, 4, cu.getGender() == null ? "" : cu.getGender(), dataStyle);
                writeCell(row, 5, cu.getProgressStatus(), dataStyle);
                writeCell(row, 6, cu.getOccupation(), dataStyle);
                writeCell(row, 7, cu.getEmail(), dataStyle);
                writeCell(row, 8, cu.getRegion(), dataStyle);
                writeCell(row, 9, cu.getAddressMain(), dataStyle);
                writeCell(row, 10, cu.getAddressDetail(), dataStyle);
                writeCell(row, 11, joinTags(cu), dataStyle);
                writeCell(row, 12, cu.getMemo(), dataStyle);
            }
            if (!data.isEmpty()) {
                sheet.setAutoFilter(new CellRangeAddress(0, 0, 0, COLUMNS.size() - 1));
            }

            wb.write(bos);
            return bos.toByteArray();
        } catch (IOException e) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "엑셀 생성 실패: " + e.getMessage());
        }
    }

    private static void applySheetSetup(Sheet sheet, CellStyle requiredStyle, CellStyle optionalStyle) {
        sheet.setDefaultRowHeightInPoints(18f);

        Row header = sheet.createRow(0);
        header.setHeightInPoints(24f);
        for (int c = 0; c < COLUMNS.size(); c++) {
            Cell cell = header.createCell(c);
            boolean required = REQUIRED_INDICES.contains(c);
            String label = required ? "★ " + COLUMNS.get(c) : COLUMNS.get(c) + "(선택)";
            cell.setCellValue(label);
            cell.setCellStyle(required ? requiredStyle : optionalStyle);
        }

        for (int c = 0; c < COLUMNS.size(); c++) {
            sheet.setColumnWidth(c, COLUMN_WIDTHS[c] * 256);
        }
        sheet.createFreezePane(0, 1);
    }

    private static CellStyle makeHeaderStyle(Workbook wb, short bgColor, short fontColor, boolean bold) {
        CellStyle style = wb.createCellStyle();
        Font font = wb.createFont();
        font.setBold(bold);
        font.setColor(fontColor);
        style.setFont(font);
        style.setFillForegroundColor(bgColor);
        style.setFillPattern(FillPatternType.SOLID_FOREGROUND);
        style.setAlignment(HorizontalAlignment.CENTER);
        style.setVerticalAlignment(VerticalAlignment.CENTER);
        applyBorders(style);
        return style;
    }

    /** 모든 셀에 얇은 검정 테두리 4면. */
    private static void applyBorders(CellStyle style) {
        style.setBorderTop(BorderStyle.THIN);
        style.setBorderBottom(BorderStyle.THIN);
        style.setBorderLeft(BorderStyle.THIN);
        style.setBorderRight(BorderStyle.THIN);
        style.setTopBorderColor(IndexedColors.GREY_50_PERCENT.getIndex());
        style.setBottomBorderColor(IndexedColors.GREY_50_PERCENT.getIndex());
        style.setLeftBorderColor(IndexedColors.GREY_50_PERCENT.getIndex());
        style.setRightBorderColor(IndexedColors.GREY_50_PERCENT.getIndex());
    }

    private static void writeCell(Row row, int col, String value, CellStyle style) {
        Cell c = row.createCell(col);
        c.setCellValue(value == null ? "" : value);
        c.setCellStyle(style);
    }

    private static String joinTags(FcCustomer cu) {
        StringBuilder sb = new StringBuilder();
        if (cu.getTag1() != null) sb.append(cu.getTag1());
        if (cu.getTag2() != null) {
            if (sb.length() > 0) sb.append(',');
            sb.append(cu.getTag2());
        }
        if (cu.getTag3() != null) {
            if (sb.length() > 0) sb.append(',');
            sb.append(cu.getTag3());
        }
        return sb.toString();
    }
}
