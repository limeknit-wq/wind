package com.appdoggaebi.megaliferootback.fc.notice.repository;

import com.appdoggaebi.megaliferootback.fc.notice.domain.FcNotice;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.Optional;

public interface FcNoticeRepository
        extends JpaRepository<FcNotice, Long>, JpaSpecificationExecutor<FcNotice> {

    /** 삭제되지 않은 공지 단건 조회 (상세 화면용) */
    Optional<FcNotice> findByIdAndDeletedYn(Long id, String deletedYn);

    /** 이전글 (id 더 작은 것 중 가장 큰 id, 삭제 제외) */
    Optional<FcNotice> findFirstByIdLessThanAndDeletedYnOrderByIdDesc(Long id, String deletedYn);

    /** 다음글 (id 더 큰 것 중 가장 작은 id, 삭제 제외) */
    Optional<FcNotice> findFirstByIdGreaterThanAndDeletedYnOrderByIdAsc(Long id, String deletedYn);
}
