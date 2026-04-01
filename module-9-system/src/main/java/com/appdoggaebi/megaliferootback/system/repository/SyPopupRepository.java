package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyPOPUP;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SyPopupRepository extends JpaRepository<SyPOPUP, Long> {

    List<SyPOPUP> findByUseynOrderByNoSortAsc(String useyn);

    List<SyPOPUP> findByTitleContaining(String title);

    List<SyPOPUP> findAllByOrderByNseqnoDesc();
}
