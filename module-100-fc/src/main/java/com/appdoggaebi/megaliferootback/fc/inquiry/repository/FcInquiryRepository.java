package com.appdoggaebi.megaliferootback.fc.inquiry.repository;

import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiry;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.Optional;

public interface FcInquiryRepository
        extends JpaRepository<FcInquiry, Long>, JpaSpecificationExecutor<FcInquiry> {

    Optional<FcInquiry> findByIdAndDeletedYn(Long id, String deletedYn);
}
