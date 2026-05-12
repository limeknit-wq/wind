package com.appdoggaebi.megaliferootback.fc.notice.service;

import com.appdoggaebi.megaliferootback.fc.notice.domain.FcNotice;
import jakarta.persistence.criteria.Expression;
import org.springframework.data.jpa.domain.Specification;

/**
 * FcNotice 동적 필터 Specification 빌더.
 *
 * 각 메서드는 null/blank 입력 시 null을 반환해 Specification.and()가 무시하도록 함.
 */
public final class FcNoticeSpecifications {

    private FcNoticeSpecifications() {}

    public static Specification<FcNotice> notDeleted() {
        return (root, query, cb) -> cb.equal(root.get("deletedYn"), "F");
    }

    /**
     * 정렬: 중요(importance='중요') 상단 고정 → 등록일시 내림차순.
     * count 쿼리에는 orderBy 미적용 (성능).
     */
    public static Specification<FcNotice> pinnedImportantThenLatest() {
        return (root, query, cb) -> {
            if (query != null && query.getResultType() != Long.class) {
                Expression<Integer> pinOrder = cb.<Integer>selectCase()
                        .when(cb.equal(root.get("importance"), "중요"), 0)
                        .otherwise(1);
                query.orderBy(cb.asc(pinOrder), cb.desc(root.get("registeredAt")));
            }
            return cb.conjunction();
        };
    }

    /** category가 null/'전체'면 미적용 */
    public static Specification<FcNotice> categoryEquals(String category) {
        if (category == null || category.isBlank() || "전체".equals(category)) {
            return null;
        }
        return (root, query, cb) -> cb.equal(root.get("category"), category);
    }

    /**
     * 검색어 LIKE.
     * - searchField = "제목" → 제목만
     * - searchField = "작성자" → 작성자부서만
     * - 그 외/null/"전체" → 제목 OR 작성자부서
     */
    public static Specification<FcNotice> keywordContains(String searchField, String keyword) {
        if (keyword == null || keyword.isBlank()) {
            return null;
        }
        String like = "%" + keyword + "%";
        return (root, query, cb) -> {
            String field = searchField == null ? "" : searchField;
            return switch (field) {
                case "제목" -> cb.like(root.get("title"), like);
                case "제목+내용" -> cb.or(
                        cb.like(root.get("title"), like),
                        cb.like(root.get("content"), like)
                );
                case "작성자" -> cb.like(root.get("authorDepartment"), like);
                default -> cb.or(
                        cb.like(root.get("title"), like),
                        cb.like(root.get("authorDepartment"), like)
                );
            };
        };
    }
}
