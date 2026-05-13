package com.appdoggaebi.megaliferootback.fc.inquiry.service;

import com.appdoggaebi.megaliferootback.fc.common.FcS3CommonService;
import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiry;
import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiryImage;
import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiryReply;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryDetail;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryFileDownloadResponse;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryListItem;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryReplyWriteRequest;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryWriteRequest;
import com.appdoggaebi.megaliferootback.fc.inquiry.repository.FcInquiryImageRepository;
import com.appdoggaebi.megaliferootback.fc.inquiry.repository.FcInquiryReplyRepository;
import com.appdoggaebi.megaliferootback.fc.inquiry.repository.FcInquiryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 1:1 문의 서비스.
 *
 * 권한 규칙:
 * - 일반 FC: 공개글 전체 + 본인 비밀글 조회. 본인 글 작성/수정/삭제만 가능
 * - FC 관리자: 전체 조회. 답변 작성/수정/삭제 권한 (작성/수정/삭제는 본인 글 한정 — 일관성 유지)
 */
@Service
@RequiredArgsConstructor
public class FcInquiryService {

    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final FcInquiryRepository inquiryRepository;
    private final FcInquiryReplyRepository replyRepository;
    private final FcInquiryImageRepository imageRepository;
    private final FcS3CommonService s3Service;

    // ── 조회 ──

    @Transactional(readOnly = true)
    public Page<FcInquiryListItem> list(String category, String searchField, String keyword,
                                        boolean isAdmin, String noEmp, Pageable pageable) {
        Specification<FcInquiry> spec = Specification.where(FcInquirySpecifications.notDeleted())
                .and(FcInquirySpecifications.visibleTo(isAdmin, noEmp))
                .and(FcInquirySpecifications.categoryEquals(category))
                .and(FcInquirySpecifications.keywordContains(searchField, keyword));

        Page<FcInquiry> page = inquiryRepository.findAll(spec, pageable);
        if (page.isEmpty()) return page.map(x -> null);

        List<Long> ids = page.getContent().stream().map(FcInquiry::getId).toList();
        Map<Long, FcInquiryReply> replyMap = replyRepository
                .findByInquiryIdInAndDeletedYn(ids, "F")
                .stream()
                .collect(Collectors.toMap(FcInquiryReply::getInquiryId, r -> r));

        return page.map(x -> toListItem(x, replyMap.get(x.getId()) != null, noEmp));
    }

    @Transactional
    public FcInquiryDetail getDetail(Long id, boolean isAdmin, String noEmp) {
        FcInquiry x = inquiryRepository.findByIdAndDeletedYn(id, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다"));

        // 권한: admin or 작성자 본인만 조회 가능. 그 외엔 404로 통일(존재 자체를 노출 안 함)
        if (!isAdmin && !x.getAuthorEmployeeCode().equals(noEmp)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다");
        }

        x.incrementViewCount();

        FcInquiryReply reply = replyRepository.findByInquiryIdAndDeletedYn(id, "F").orElse(null);
        List<FcInquiryImage> images = imageRepository.findByInquiryIdOrderByIdAsc(id);

        // 이전/다음글: admin은 전체 범위, 일반 FC는 본인 글 범위로 제한
        FcInquiryDetail.InquiryNav prev = (isAdmin
                ? inquiryRepository.findFirstByIdLessThanAndDeletedYnOrderByIdDesc(id, "F")
                : inquiryRepository.findFirstByIdLessThanAndAuthorEmployeeCodeAndDeletedYnOrderByIdDesc(id, noEmp, "F"))
                .map(p -> new FcInquiryDetail.InquiryNav(p.getId(), p.getTitle()))
                .orElse(null);
        FcInquiryDetail.InquiryNav next = (isAdmin
                ? inquiryRepository.findFirstByIdGreaterThanAndDeletedYnOrderByIdAsc(id, "F")
                : inquiryRepository.findFirstByIdGreaterThanAndAuthorEmployeeCodeAndDeletedYnOrderByIdAsc(id, noEmp, "F"))
                .map(n -> new FcInquiryDetail.InquiryNav(n.getId(), n.getTitle()))
                .orElse(null);

        return toDetail(x, reply, images, noEmp, prev, next);
    }

    // ── 작성/수정/삭제 (본인만) ──

    /** 신규 문의 작성. 새 이미지가 있으면 S3 업로드 후 메타 저장. */
    @Transactional
    public Long create(String noEmp, FcInquiryWriteRequest req, List<MultipartFile> newImages) {
        validate(req);
        FcInquiry x = FcInquiry.create(req.category(), req.title().trim(), req.content(), noEmp);
        x = inquiryRepository.save(x);
        uploadAndSaveImages(x.getId(), newImages);
        return x.getId();
    }

    /**
     * 문의 수정.
     * - existingImageIds 에 없는 기존 이미지는 S3 + DB 삭제
     * - 새 multipart 이미지는 S3 업로드 후 추가
     */
    @Transactional
    public void update(Long id, String noEmp, FcInquiryWriteRequest req, List<MultipartFile> newImages) {
        validate(req);
        FcInquiry x = inquiryRepository.findByIdAndDeletedYn(id, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다"));
        if (!x.getAuthorEmployeeCode().equals(noEmp)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "본인이 작성한 문의만 수정할 수 있습니다");
        }
        x.updateBody(req.category(), req.title().trim(), req.content());

        // 이미지: 유지/삭제
        Set<Long> keepIds = req.existingImageIds() == null ? Collections.emptySet() : new HashSet<>(req.existingImageIds());
        List<FcInquiryImage> existing = imageRepository.findByInquiryIdOrderByIdAsc(id);
        for (FcInquiryImage img : existing) {
            if (!keepIds.contains(img.getId())) {
                s3Service.delete(img.getFilePath());
                imageRepository.delete(img);
            }
        }
        uploadAndSaveImages(id, newImages);
    }

    @Transactional
    public void softDelete(Long id, String noEmp) {
        FcInquiry x = inquiryRepository.findByIdAndDeletedYn(id, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다"));
        if (!x.getAuthorEmployeeCode().equals(noEmp)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "본인이 작성한 문의만 삭제할 수 있습니다");
        }
        // 이미지도 S3 + DB에서 정리
        List<FcInquiryImage> images = imageRepository.findByInquiryIdOrderByIdAsc(id);
        for (FcInquiryImage img : images) s3Service.delete(img.getFilePath());
        if (!images.isEmpty()) imageRepository.deleteAll(images);
        // 답변도 함께 소프트 삭제
        replyRepository.findByInquiryIdAndDeletedYn(id, "F").ifPresent(FcInquiryReply::markDeleted);
        x.markDeleted();
    }

    // ── 다운로드 (공지와 동일 패턴) ──

    /** 단일 첨부 사전서명 URL (attachment 강제). 권한 체크는 detail/list 보장. */
    @Transactional(readOnly = true)
    public FcInquiryFileDownloadResponse presignFileDownload(Long inquiryId, Long fileId, boolean isAdmin, String noEmp) {
        FcInquiry x = inquiryRepository.findByIdAndDeletedYn(inquiryId, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다"));
        if (!isAdmin && !x.getAuthorEmployeeCode().equals(noEmp)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다");
        }
        FcInquiryImage img = imageRepository.findById(fileId)
                .filter(f -> f.getInquiryId().equals(inquiryId))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "첨부파일을 찾을 수 없습니다"));
        if (img.getFilePath() == null || img.getFilePath().isBlank()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "파일이 업로드되지 않았습니다");
        }
        String url = s3Service.presignedGetUrl(img.getFilePath(), img.getFileName());
        return new FcInquiryFileDownloadResponse(img.getId(), img.getFileName(), img.getFileSize(), url);
    }

    @Transactional(readOnly = true)
    public FcInquiry requireInquiryForUser(Long inquiryId, boolean isAdmin, String noEmp) {
        FcInquiry x = inquiryRepository.findByIdAndDeletedYn(inquiryId, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다"));
        if (!isAdmin && !x.getAuthorEmployeeCode().equals(noEmp)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다");
        }
        return x;
    }

    @Transactional(readOnly = true)
    public List<FcInquiryImage> listImages(Long inquiryId) {
        return imageRepository.findByInquiryIdOrderByIdAsc(inquiryId);
    }

    public java.io.InputStream openS3Stream(String key) {
        return s3Service.openStream(key);
    }

    private void uploadAndSaveImages(Long inquiryId, List<MultipartFile> images) {
        if (images == null || images.isEmpty()) return;
        String prefix = "fc/inquiry/" + inquiryId + "/";
        for (MultipartFile mf : images) {
            if (mf == null || mf.isEmpty()) continue;
            FcS3CommonService.UploadResult r = s3Service.upload(mf, prefix);
            imageRepository.save(FcInquiryImage.create(
                    inquiryId, r.originalName(), r.storedName(), r.key(), r.size()
            ));
        }
    }

    // ── 답변 (admin만, 권한 체크는 Controller에서) ──

    @Transactional
    public void createReply(Long inquiryId, String replierNoEmp, FcInquiryReplyWriteRequest req) {
        validateReply(req);
        inquiryRepository.findByIdAndDeletedYn(inquiryId, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "문의를 찾을 수 없습니다"));
        replyRepository.findByInquiryIdAndDeletedYn(inquiryId, "F").ifPresent(r -> {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "이미 답변이 있습니다");
        });
        replyRepository.save(FcInquiryReply.create(inquiryId, req.content(), replierNoEmp));
    }

    @Transactional
    public void updateReply(Long inquiryId, FcInquiryReplyWriteRequest req) {
        validateReply(req);
        FcInquiryReply r = replyRepository.findByInquiryIdAndDeletedYn(inquiryId, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "답변이 없습니다"));
        r.updateContent(req.content());
    }

    @Transactional
    public void deleteReply(Long inquiryId) {
        FcInquiryReply r = replyRepository.findByInquiryIdAndDeletedYn(inquiryId, "F")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "답변이 없습니다"));
        r.markDeleted();
    }

    // ── 헬퍼 ──

    private FcInquiryListItem toListItem(FcInquiry x, boolean hasReply, String currentNoEmp) {
        return new FcInquiryListItem(
                x.getId(), x.getCategory(), x.getTitle(),
                x.getAuthorEmployeeCode(),
                DATE_FMT.format(x.getRegisteredAt()),
                hasReply ? "답변완료" : "답변대기",
                x.getAuthorEmployeeCode().equals(currentNoEmp),
                hasReply ? 1 : 0
        );
    }

    private FcInquiryDetail toDetail(FcInquiry x, FcInquiryReply reply, List<FcInquiryImage> images,
                                     String currentNoEmp,
                                     FcInquiryDetail.InquiryNav prev, FcInquiryDetail.InquiryNav next) {
        // 상세 화면은 시:분까지 노출 (목록은 yyyy-MM-dd로 유지)
        FcInquiryDetail.Reply replyDto = reply == null ? null : new FcInquiryDetail.Reply(
                reply.getId(), reply.getContent(),
                reply.getReplierEmployeeCode(),
                DATETIME_FMT.format(reply.getRegisteredAt())
        );
        List<FcInquiryDetail.ImageItem> imageItems = images.stream()
                .map(img -> new FcInquiryDetail.ImageItem(
                        img.getId(),
                        img.getFileName(),
                        img.getFileSize(),
                        img.getFilePath() != null ? s3Service.presignedInlineUrl(img.getFilePath()) : null
                ))
                .toList();
        return new FcInquiryDetail(
                x.getId(), x.getCategory(), x.getTitle(), x.getContent(),
                x.getAuthorEmployeeCode(),
                DATETIME_FMT.format(x.getRegisteredAt()),
                x.getViewCount(),
                x.getAuthorEmployeeCode().equals(currentNoEmp),
                imageItems,
                replyDto,
                prev,
                next
        );
    }

    private static void validate(FcInquiryWriteRequest req) {
        if (req.category() == null || req.category().isBlank() || "전체".equals(req.category()))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "유형은 필수입니다");
        if (req.title() == null || req.title().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "제목은 필수입니다");
        if (req.content() == null || req.content().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "내용은 필수입니다");
    }

    private static void validateReply(FcInquiryReplyWriteRequest req) {
        if (req.content() == null || req.content().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "답변 내용은 필수입니다");
    }
}
