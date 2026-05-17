package com.appdoggaebi.megaliferootback.fc.domain.dto;

import java.util.List;

/**
 * 공지 작성/수정 공통 요청 DTO (multipart의 'metadata' part).
 *
 * - category: '공지사항' / '보도자료' / '영업자료' / '이벤트' (필수)
 * - importance: '중요' / null (선택). 프론트의 미체크는 null로 전송
 * - title: 제목 (필수)
 * - content: 본문 HTML (TipTap 출력, sanitize는 표시 시점)
 * - existingFileIds: 수정 시 유지할 기존 첨부 ID 목록. 여기 없는 기존 첨부는 S3+DB 삭제.
 *                    create 시에는 무시됨.
 *
 * 새 첨부파일은 multipart의 'files' part로 별도 전송. 작성자 정보는 서버가 JWT에서 추출.
 */
public record FcNoticeWriteRequest(
        String category,
        String importance,
        String title,
        String content,
        List<Long> existingFileIds
) {}
