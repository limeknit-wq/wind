package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyHRCODE;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SyHRCODERepository extends JpaRepository<SyHRCODE, SyHRCODE.Id> {

    List<SyHRCODE> findByClCodeIgnoreCaseAndCdCodeNot(String clCode, String cdCode);

    List<SyHRCODE> findByClCodeStartingWithOrderByClCodeAscCdCodeAsc(String prefix);

    List<SyHRCODE> findByClCodeStartingWithAndCdCodeOrderByClCodeAsc(String prefix, String cdCode);

    java.util.Optional<SyHRCODE> findByClCodeIgnoreCaseAndCdCode(String clCode, String cdCode);
}
