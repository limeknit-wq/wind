package com.appdoggaebi.megaliferootback.common.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CommonCodeRepository extends JpaRepository<CommonCode, CommonCode.Id> {

    List<CommonCode> findByRepresentativeCode(String representativeCode);
}
