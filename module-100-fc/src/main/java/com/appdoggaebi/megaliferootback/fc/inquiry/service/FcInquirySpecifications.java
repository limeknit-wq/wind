package com.appdoggaebi.megaliferootback.fc.inquiry.service;

import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiry;
import org.springframework.data.jpa.domain.Specification;

/**
 * 1:1 문의 동적 필터.
 *
 * 권한 분기:
 * - admin: 전체 조회 가능 → visibleTo(true) = null (필터 미적용)
 * - 일반 FC: 공개글 + 본인 비밀글만 → visibleTo(false, noEmp) = (secretYn='F' OR 작성자=noEmp)
 */
public final class FcInquirySpecifications {

    private FcInquirySpecifications() {}

    public static Specification<FcInquiry> notDeleted() {
        return (root, q, cb) -> cb.equal(root.get("deletedYn"), "F");
    }

    /**
     * 권한 분기:
     * - admin: 전체 (필터 미적용)
     * - 일반 FC: 본인 글만 (작성자=noEmp)
     */
    public static Specification<FcInquiry> visibleTo(boolean isAdmin, String noEmp) {
        if (isAdmin) return null;
        return (root, q, cb) -> cb.equal(root.get("authorEmployeeCode"), noEmp);
    }

    public static Specification<FcInquiry> categoryEquals(String category) {
        if (category == null || category.isBlank() || "전체".equals(category)) return null;
        return (root, q, cb) -> cb.equal(root.get("category"), category);
    }

    public static Specification<FcInquiry> keywordContains(String searchField, String keyword) {
        if (keyword == null || keyword.isBlank()) return null;
        String like = "%" + keyword + "%";
        return (root, q, cb) -> {
            String f = searchField == null ? "" : searchField;
            return switch (f) {
                case "제목" -> cb.like(root.get("title"), like);
                case "제목+내용" -> cb.or(
                        cb.like(root.get("title"), like),
                        cb.like(root.get("content"), like)
                );
                case "작성자" -> cb.like(root.get("authorEmployeeCode"), like);
                default -> cb.or(
                        cb.like(root.get("title"), like),
                        cb.like(root.get("authorEmployeeCode"), like)
                );
            };
        };
    }
}
