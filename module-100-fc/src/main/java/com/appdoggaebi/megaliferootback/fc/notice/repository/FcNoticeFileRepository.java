package com.appdoggaebi.megaliferootback.fc.notice.repository;

import com.appdoggaebi.megaliferootback.fc.notice.domain.FcNoticeFile;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;

public interface FcNoticeFileRepository extends JpaRepository<FcNoticeFile, Long> {

    /** 단일 공지의 첨부 목록 (등록일시 오래된 순) */
    List<FcNoticeFile> findByNoticeIdOrderByIdAsc(Long noticeId);

    /** 여러 공지의 첨부 일괄 조회 (목록 화면에서 첨부 유무 표시용) */
    List<FcNoticeFile> findByNoticeIdIn(Collection<Long> noticeIds);
}
