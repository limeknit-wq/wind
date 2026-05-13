package com.appdoggaebi.megaliferootback.fc.inquiry.repository;

import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiry;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.Optional;

public interface FcInquiryRepository
        extends JpaRepository<FcInquiry, Long>, JpaSpecificationExecutor<FcInquiry> {

    Optional<FcInquiry> findByIdAndDeletedYn(Long id, String deletedYn);

    /** 이전글 (admin 전용 — 전체 범위). id 더 작은 것 중 가장 큰 id. */
    Optional<FcInquiry> findFirstByIdLessThanAndDeletedYnOrderByIdDesc(Long id, String deletedYn);

    /** 다음글 (admin 전용 — 전체 범위). id 더 큰 것 중 가장 작은 id. */
    Optional<FcInquiry> findFirstByIdGreaterThanAndDeletedYnOrderByIdAsc(Long id, String deletedYn);

    /** 이전글 (일반 FC — 본인 글 범위). */
    Optional<FcInquiry> findFirstByIdLessThanAndAuthorEmployeeCodeAndDeletedYnOrderByIdDesc(
            Long id, String authorEmployeeCode, String deletedYn);

    /** 다음글 (일반 FC — 본인 글 범위). */
    Optional<FcInquiry> findFirstByIdGreaterThanAndAuthorEmployeeCodeAndDeletedYnOrderByIdAsc(
            Long id, String authorEmployeeCode, String deletedYn);
}
