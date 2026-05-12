package com.appdoggaebi.megaliferootback.fc.inquiry.repository;

import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiryImage;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface FcInquiryImageRepository extends JpaRepository<FcInquiryImage, Long> {

    List<FcInquiryImage> findByInquiryIdOrderByIdAsc(Long inquiryId);
}
