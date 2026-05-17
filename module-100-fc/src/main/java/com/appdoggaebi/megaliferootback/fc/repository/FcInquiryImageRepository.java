package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcInquiryImage;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface FcInquiryImageRepository extends JpaRepository<FcInquiryImage, Long> {

    List<FcInquiryImage> findByInquiryIdOrderByIdAsc(Long inquiryId);
}
