package com.appdoggaebi.megaliferootback.fc.notice.service;

import com.appdoggaebi.megaliferootback.fc.notice.domain.FcNotice;
import com.appdoggaebi.megaliferootback.fc.notice.domain.FcNoticeFile;
import com.appdoggaebi.megaliferootback.fc.notice.dto.FcNoticeDetail;
import com.appdoggaebi.megaliferootback.fc.notice.dto.FcNoticeFileDownloadResponse;
import com.appdoggaebi.megaliferootback.fc.notice.dto.FcNoticeListItem;
import com.appdoggaebi.megaliferootback.fc.notice.dto.FcNoticeWriteRequest;
import com.appdoggaebi.megaliferootback.fc.notice.repository.FcNoticeFileRepository;
import com.appdoggaebi.megaliferootback.fc.notice.repository.FcNoticeRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * FC 공지사항 조회 서비스 (Phase 1: 읽기 전용).
 *
 * 책임:
 * - 목록 조회 (필터 + 검색 + 페이지네이션)
 * - 상세 조회 (조회수 증가, 이전/다음글 포함)
 *
 * Phase 2에서 작성/수정/삭제 메서드 추가 예정.
 */
@Service
@RequiredArgsConstructor
public class FcNoticeService {

    private static final int NEW_THRESHOLD_DAYS = 14;
    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final FcNoticeRepository noticeRepository;
    private final FcNoticeFileRepository fileRepository;
    private final FcNoticeS3Service s3Service;

    /**
     * 공지 목록 조회 (페이지네이션).
     *
     * @param category    프론트 탭 (전체/공지사항/보도자료/영업자료/이벤트)
     * @param searchField 제목/작성자/그 외(전체)
     * @param keyword     검색어 (공백/null이면 미적용)
     */
    @Transactional(readOnly = true)
    public Page<FcNoticeListItem> listNotices(String category, String searchField, String keyword, Pageable pageable) {
        Specification<FcNotice> spec = Specification.where(FcNoticeSpecifications.notDeleted())
                .and(FcNoticeSpecifications.categoryEquals(category))
                .and(FcNoticeSpecifications.keywordContains(searchField, keyword))
                .and(FcNoticeSpecifications.pinnedImportantThenLatest());

        Page<FcNotice> page = noticeRepository.findAll(spec, pageable);
        if (page.isEmpty()) {
            return page.map(n -> null);
        }

        // 첨부 유무 배치 조회 (N+1 회피)
        List<Long> ids = page.getContent().stream().map(FcNotice::getId).toList();
        Set<Long> idsWithFile = fileRepository.findByNoticeIdIn(ids).stream()
                .map(FcNoticeFile::getNoticeId)
                .collect(Collectors.toSet());

        LocalDateTime newCutoff = LocalDateTime.now().minusDays(NEW_THRESHOLD_DAYS);

        return page.map(n -> toListItem(n, idsWithFile.contains(n.getId()), n.getRegisteredAt().isAfter(newCutoff)));
    }

    /**
     * 공지 상세 조회 + 조회수 증가.
     * 삭제됐거나 없는 ID면 404.
     */
    @Transactional
    public FcNoticeDetail getDetail(Long noticeId) {
        FcNotice notice = noticeRepository.findByIdAndDeletedYn(noticeId, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "공지사항을 찾을 수 없습니다"));

        notice.incrementViewCount();
        // 영속 상태 → 트랜잭션 커밋 시점에 자동 UPDATE

        List<FcNoticeFile> files = fileRepository.findByNoticeIdOrderByIdAsc(noticeId);

        var prev = noticeRepository.findFirstByIdLessThanAndDeletedYnOrderByIdDesc(noticeId, "F")
                .map(p -> new FcNoticeDetail.NoticeNav(p.getId(), p.getTitle()))
                .orElse(null);
        var next = noticeRepository.findFirstByIdGreaterThanAndDeletedYnOrderByIdAsc(noticeId, "F")
                .map(n -> new FcNoticeDetail.NoticeNav(n.getId(), n.getTitle()))
                .orElse(null);

        return new FcNoticeDetail(
                notice.getId(),
                mapBadge(notice.getImportance()),
                notice.getImportance(),                            // badgeLabel = 원본 한글값
                notice.getCategory(),
                notice.getTitle(),
                notice.getContent(),
                notice.getAuthorDepartment(),                      // author = 부서명 (현재 별도 작성자명 없음)
                notice.getAuthorDepartment(),                      // department = 부서명
                DATETIME_FMT.format(notice.getRegisteredAt()),     // 상세는 시:분까지
                notice.getViewCount(),
                files.stream().map(f -> new FcNoticeDetail.FileItem(f.getId(), f.getFileName(), f.getFileSize())).toList(),
                prev,
                next
        );
    }

    // ─────────── Phase 2 + 5: 작성/수정/삭제 (multipart 업로드 + S3) ───────────

    /** 신규 공지 작성. 새 파일은 S3 업로드 후 DB 메타 저장. */
    @Transactional
    public Long create(String authorEmployeeCode, FcNoticeWriteRequest req, List<MultipartFile> newFiles) {
        validate(req);
        FcNotice notice = FcNotice.create(
                req.category(),
                normalizeImportance(req.importance()),
                req.title().trim(),
                req.content(),
                authorEmployeeCode,
                resolveDepartment(authorEmployeeCode)
        );
        notice = noticeRepository.save(notice);
        uploadAndSaveFiles(notice.getId(), newFiles);
        return notice.getId();
    }

    /**
     * 공지 수정.
     * - existingFileIds 에 없는 기존 첨부는 S3 + DB에서 삭제
     * - 새 multipart 파일은 S3 업로드 후 DB 메타 저장
     */
    @Transactional
    public void update(Long id, FcNoticeWriteRequest req, List<MultipartFile> newFiles) {
        validate(req);
        FcNotice notice = noticeRepository.findByIdAndDeletedYn(id, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "공지사항을 찾을 수 없습니다"));
        notice.updateBody(
                req.category(),
                normalizeImportance(req.importance()),
                req.title().trim(),
                req.content()
        );

        // 기존 첨부 중 유지할 것 외 모두 삭제
        Set<Long> keepIds = req.existingFileIds() == null ? Collections.emptySet() : new HashSet<>(req.existingFileIds());
        List<FcNoticeFile> existing = fileRepository.findByNoticeIdOrderByIdAsc(id);
        for (FcNoticeFile f : existing) {
            if (!keepIds.contains(f.getId())) {
                s3Service.delete(f.getFilePath());
                fileRepository.delete(f);
            }
        }

        // 새 파일 업로드 + 저장
        uploadAndSaveFiles(id, newFiles);
    }

    /**
     * 공지 소프트 삭제 (삭제여부='T').
     * 첨부 파일은 S3에서도 함께 삭제 (복구 안 함).
     */
    @Transactional
    public void softDelete(Long id) {
        FcNotice notice = noticeRepository.findByIdAndDeletedYn(id, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "공지사항을 찾을 수 없습니다"));
        // 첨부 파일 S3에서 삭제 + DB 행 삭제 (FK 정리 + 스토리지 누수 방지)
        List<FcNoticeFile> files = fileRepository.findByNoticeIdOrderByIdAsc(id);
        for (FcNoticeFile f : files) {
            s3Service.delete(f.getFilePath());
        }
        if (!files.isEmpty()) {
            fileRepository.deleteAll(files);
        }
        notice.markDeleted();
    }

    private static void validate(FcNoticeWriteRequest req) {
        if (req.category() == null || req.category().isBlank() || "전체".equals(req.category())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "분류는 필수입니다");
        }
        if (req.title() == null || req.title().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "제목은 필수입니다");
        }
        if (req.content() == null || req.content().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "내용은 필수입니다");
        }
    }

    /** '중요'만 유효값. 그 외(null/빈값/'점검' 등) 전부 null로 정규화. */
    private static String normalizeImportance(String importance) {
        if (importance == null) return null;
        String t = importance.trim();
        return "중요".equals(t) ? t : null;
    }

    /**
     * 사원코드 → 표시용 부서명 임시 매핑.
     * 정식 구현은 사원마스터 lookup으로 교체 예정 (현재 사원마스터에 한글성명 컬럼 없음 이슈 있음).
     */
    private static String resolveDepartment(String noEmp) {
        if (noEmp == null) return "설계사";
        return switch (noEmp) {
            case "FCADMIN" -> "FC관리팀";
            default -> "설계사";
        };
    }

    // ─────────── Phase 5: 다운로드 ───────────

    /** 단일 첨부 사전서명 URL 발급. noticeId/fileId 정합성 검증 후. */
    @Transactional(readOnly = true)
    public FcNoticeFileDownloadResponse presignFileDownload(Long noticeId, Long fileId) {
        // 공지 존재 확인 (삭제된 공지 첨부는 다운로드 차단)
        noticeRepository.findByIdAndDeletedYn(noticeId, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "공지사항을 찾을 수 없습니다"));
        FcNoticeFile file = fileRepository.findById(fileId)
                .filter(f -> f.getNoticeId().equals(noticeId))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "첨부파일을 찾을 수 없습니다"));
        if (file.getFilePath() == null || file.getFilePath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "파일이 업로드되지 않았습니다");
        }
        String url = s3Service.presignedGetUrl(file.getFilePath(), file.getFileName());
        return new FcNoticeFileDownloadResponse(file.getId(), file.getFileName(), file.getFileSize(), url);
    }

    /** 공지의 모든 첨부를 zip으로 묶기 위해 파일 목록 + 공지 제목 반환. */
    @Transactional(readOnly = true)
    public FcNotice requireNotice(Long noticeId) {
        return noticeRepository.findByIdAndDeletedYn(noticeId, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "공지사항을 찾을 수 없습니다"));
    }

    @Transactional(readOnly = true)
    public List<FcNoticeFile> listFiles(Long noticeId) {
        return fileRepository.findByNoticeIdOrderByIdAsc(noticeId);
    }

    /** S3에서 파일 InputStream 얻기 (zip 스트리밍용). */
    public java.io.InputStream openS3Stream(String key) {
        return s3Service.openStream(key);
    }

    /** 새로 업로드된 multipart 파일을 S3에 올리고 DB에 메타 저장. */
    private void uploadAndSaveFiles(Long noticeId, List<MultipartFile> files) {
        if (files == null || files.isEmpty()) return;
        for (MultipartFile mf : files) {
            if (mf == null || mf.isEmpty()) continue;
            FcNoticeS3Service.UploadResult r = s3Service.upload(mf, noticeId);
            fileRepository.save(FcNoticeFile.create(
                    noticeId, r.originalName(), r.storedName(), r.key(), r.size()
            ));
        }
    }

    // ─────────── 헬퍼 (목록 변환) ───────────

    private FcNoticeListItem toListItem(FcNotice n, boolean hasFile, boolean isNew) {
        return new FcNoticeListItem(
                n.getId(),
                mapBadge(n.getImportance()),
                n.getCategory(),
                n.getTitle(),
                n.getAuthorDepartment(),
                DATE_FMT.format(n.getRegisteredAt()),
                n.getViewCount(),
                hasFile,
                isNew
        );
    }

    /** DB의 한글 중요도 → 프론트 badge 식별자 */
    private static String mapBadge(String importance) {
        if (importance == null) return null;
        return switch (importance) {
            case "중요" -> "urgent";
            case "점검" -> "system";
            default -> null;
        };
    }
}
