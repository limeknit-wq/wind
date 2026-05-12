package com.appdoggaebi.megaliferootback.fc.inquiry.repository;

import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiryReply;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface FcInquiryReplyRepository extends JpaRepository<FcInquiryReply, Long> {

    /** 한 문의의 살아있는 답변 (1:1) */
    Optional<FcInquiryReply> findByInquiryIdAndDeletedYn(Long inquiryId, String deletedYn);

    /** 여러 문의의 답변 일괄 조회 (목록에서 답변 유무/카운트 표시용) */
    List<FcInquiryReply> findByInquiryIdInAndDeletedYn(Collection<Long> inquiryIds, String deletedYn);
}
